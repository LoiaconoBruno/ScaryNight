// Quita los triángulos que no se notan: en una tapa plana sobran casi todos, en una nariz casi ninguno.
// node aligerar.mjs [--fino 0.004] nombre…   (sin nombres, todos los modelos del juego)
//
// Cada punto recuerda los planos, los colores y las sombras de los triángulos que ha ido absorbiendo
// (cuádricas de Garland y Heckbert, con atributos a la manera de Hoppe). Un punto solo desaparece
// dentro de un vecino si el error, medido en metros, no llega a «fino».
import fs from 'node:fs'; import path from 'node:path'; import { fileURLToPath } from 'node:url';

const COLOR = .035, NORMAL = .009, A = 6, Q = 11 + A * 4; // 10 del plano, el área y, por atributo, un gradiente y su resto

export function aligera(g, { fino = .004, largo = .3 } = {}) {
  const N = g.pos.length, P = Float64Array.from(g.pos.flat()), S = new Float64Array(N * A);
  for (let i = 0; i < N; i++) for (let k = 0; k < 3; k++) { S[i * A + k] = g.nrm[i][k] * NORMAL; S[i * A + 3 + k] = g.col[i][k] * COLOR; }
  let T = Int32Array.from(g.idx); const C = new Float64Array(N * Q), borde = new Uint8Array(N);
  const plano = (v, nx, ny, nz, d, w) => { const o = v * Q; C[o] += w * nx * nx; C[o + 1] += w * nx * ny; C[o + 2] += w * nx * nz; C[o + 3] += w * ny * ny; C[o + 4] += w * ny * nz; C[o + 5] += w * nz * nz; C[o + 6] += w * nx * d; C[o + 7] += w * ny * d; C[o + 8] += w * nz * d; C[o + 9] += w * d * d; };
  const lados = new Map();
  for (let t = 0; t < T.length; t += 3) {
    const [a, b, c] = [T[t], T[t + 1], T[t + 2]], ax = P[a * 3], ay = P[a * 3 + 1], az = P[a * 3 + 2];
    const e1 = [P[b * 3] - ax, P[b * 3 + 1] - ay, P[b * 3 + 2] - az], e2 = [P[c * 3] - ax, P[c * 3 + 1] - ay, P[c * 3 + 2] - az];
    let nx = e1[1] * e2[2] - e1[2] * e2[1], ny = e1[2] * e2[0] - e1[0] * e2[2], nz = e1[0] * e2[1] - e1[1] * e2[0]; const l = Math.hypot(nx, ny, nz);
    for (const [p, q, r] of [[a, b, c], [b, c, a], [c, a, b]]) { const k = p < q ? p * N + q : q * N + p, h = lados.get(k); lados.set(k, h ? { n: h.n + 1 } : { n: 1, p, q, nx: nx / l, ny: ny / l, nz: nz / l }); }
    if (l < 1e-14) continue;
    nx /= l; ny /= l; nz /= l; const w = l * .5, d = -(nx * ax + ny * ay + nz * az);
    for (const v of [a, b, c]) { plano(v, nx, ny, nz, d, w); C[v * Q + 10] += w; }
    // Gradiente de cada atributo dentro del triángulo.
    const d11 = e1[0] ** 2 + e1[1] ** 2 + e1[2] ** 2, d12 = e1[0] * e2[0] + e1[1] * e2[1] + e1[2] * e2[2], d22 = e2[0] ** 2 + e2[1] ** 2 + e2[2] ** 2, D = d11 * d22 - d12 * d12;
    if (D < 1e-22) continue;
    for (let k = 0; k < A; k++) {
      const s0 = S[a * A + k], s1 = S[b * A + k] - s0, s2 = S[c * A + k] - s0, u = (s1 * d22 - s2 * d12) / D, v = (s2 * d11 - s1 * d12) / D;
      const gx = e1[0] * u + e2[0] * v, gy = e1[1] * u + e2[1] * v, gz = e1[2] * u + e2[2] * v, r = s0 - gx * ax - gy * ay - gz * az;
      for (const q of [a, b, c]) { plano(q, gx, gy, gz, r, w); const o = q * Q + 11 + k * 4; C[o] += w * gx; C[o + 1] += w * gy; C[o + 2] += w * gz; C[o + 3] += w * r; }
    }
  }
  for (const h of lados.values()) if (h.n === 1) { // un borde se sujeta con un plano que lo recorre
    const { p, q } = h, x = P[q * 3] - P[p * 3], y = P[q * 3 + 1] - P[p * 3 + 1], z = P[q * 3 + 2] - P[p * 3 + 2]; let nx = y * h.nz - z * h.ny, ny = z * h.nx - x * h.nz, nz = x * h.ny - y * h.nx; const l = Math.hypot(nx, ny, nz);
    borde[p] = borde[q] = 1; if (!(l > 1e-12)) continue; nx /= l; ny /= l; nz /= l; const d = -(nx * P[p * 3] + ny * P[p * 3 + 1] + nz * P[p * 3 + 2]), w = (x * x + y * y + z * z) * 2; plano(p, nx, ny, nz, d, w); plano(q, nx, ny, nz, d, w);
  }
  // Una pupila se cuida más que una pared: el error permitido depende de lo grande que sea cada pieza suelta.
  const jefe = Int32Array.from({ length: N }, (_, i) => i), busca = v => { while (jefe[v] !== v) v = jefe[v] = jefe[jefe[v]]; return v; }, cajas = new Map(), tope = new Float64Array(N);
  for (let t = 0; t < T.length; t += 3) { jefe[busca(T[t + 1])] = busca(T[t]); jefe[busca(T[t + 2])] = busca(T[t]); }
  for (let i = 0; i < N; i++) { const j = busca(i), b = cajas.get(j) ?? cajas.set(j, [9, 9, 9, -9, -9, -9]).get(j); for (let k = 0; k < 3; k++) { b[k] = Math.min(b[k], P[i * 3 + k]); b[k + 3] = Math.max(b[k + 3], P[i * 3 + k]); } }
  for (let i = 0; i < N; i++) { const b = cajas.get(jefe[i] === i ? i : busca(i)); tope[i] = Math.min(fino, .011 * Math.hypot(b[3] - b[0], b[4] - b[1], b[5] - b[2])) ** 2; }
  const error = (u, v) => {
    const o = u * Q, x = P[v * 3], y = P[v * 3 + 1], z = P[v * 3 + 2], w = C[o + 10]; if (!(w > 0)) return 0;
    let e = C[o] * x * x + 2 * C[o + 1] * x * y + 2 * C[o + 2] * x * z + C[o + 3] * y * y + 2 * C[o + 4] * y * z + C[o + 5] * z * z + 2 * (C[o + 6] * x + C[o + 7] * y + C[o + 8] * z) + C[o + 9];
    for (let k = 0; k < A; k++) { const s = S[v * A + k], q = o + 11 + k * 4; e += s * s * w - 2 * s * (C[q] * x + C[q + 1] * y + C[q + 2] * z + C[q + 3]); }
    return Math.abs(e) / w;
  };
  // Donde se dobla la mano hacen falta todos los puntos: en reposo es recta, y parecerían de sobra.
  const dobla = Uint8Array.from({ length: N }, (_, i) => +!!g.peso?.[i]?.some(([h, w]) => /^(mano|dedos|puntas|pulgar)/.test(h) && w > .06 && w < .94));
  const alfa = g.alfa, marca = new Int32Array(N).fill(-1), cerrojo = new Uint8Array(N), va = new Int32Array(N);
  for (const parte of [1 / 64, 1 / 16, 1 / 4, 1]) for (let vuelta = 0; vuelta < 14; vuelta++) {
    // Qué triángulos toca cada punto.
    const de = new Int32Array(N + 1), M = T.length / 3; for (const v of T) de[v + 1]++; for (let i = 0; i < N; i++) de[i + 1] += de[i];
    const lista = new Int32Array(T.length), pon = de.slice(0, N); for (let t = 0; t < M; t++) for (let k = 0; k < 3; k++) lista[pon[T[t * 3 + k]]++] = t;
    const candidatos = []; let vivos = 0;
    for (let u = 0; u < N; u++) {
      if (de[u] === de[u + 1]) continue; vivos++; if (dobla[u]) continue; let mejor = Infinity, cual = -1;
      for (let i = de[u]; i < de[u + 1]; i++) for (let k = 0; k < 3; k++) {
        const v = T[lista[i] * 3 + k]; if (v === u || (borde[u] && !borde[v]) || (alfa && alfa[u] !== alfa[v])) continue;
        const l2 = (P[u * 3] - P[v * 3]) ** 2 + (P[u * 3 + 1] - P[v * 3 + 1]) ** 2 + (P[u * 3 + 2] - P[v * 3 + 2]) ** 2; if (l2 > largo * largo) continue;
        const e = error(u, v) + l2 * 1e-6; if (e < mejor) { mejor = e; cual = v; }
      }
      if (mejor <= tope[u] * parte) candidatos.push([mejor, u, cual]);
    }
    candidatos.sort((a, b) => a[0] - b[0]); cerrojo.fill(0); for (let i = 0; i < N; i++) va[i] = i; let hechos = 0;
    for (const [, u, v] of candidatos) {
      if (cerrojo[u] || cerrojo[v]) continue;
      // Los vecinos comunes tienen que ser justo los de los triángulos que desaparecen.
      let comunes = 0, suyos = 0, vale = true; const sello = u * 2; for (let i = de[v]; i < de[v + 1]; i++) for (let k = 0; k < 3; k++) marca[T[lista[i] * 3 + k]] = sello;
      for (let i = de[u]; i < de[u + 1] && vale; i++) {
        const t = lista[i] * 3, a = T[t], b = T[t + 1], c = T[t + 2]; for (const q of [a, b, c]) if (q !== u && q !== v && marca[q] === sello) { comunes++; marca[q] = sello + 1; }
        if (a === v || b === v || c === v) { suyos++; continue; }
        const [p, q] = a === u ? [b, c] : b === u ? [c, a] : [a, b], px = P[p * 3], py = P[p * 3 + 1], pz = P[p * 3 + 2], ex = P[q * 3] - px, ey = P[q * 3 + 1] - py, ez = P[q * 3 + 2] - pz;
        const n = w => { const x = P[w * 3] - px, y = P[w * 3 + 1] - py, z = P[w * 3 + 2] - pz; return [ey * z - ez * y, ez * x - ex * z, ex * y - ey * x, x * x + y * y + z * z]; }, n0 = n(u), n1 = n(v), l0 = Math.hypot(n0[0], n0[1], n0[2]), l1 = Math.hypot(n1[0], n1[1], n1[2]);
        if (n0[0] * n1[0] + n0[1] * n1[1] + n0[2] * n1[2] < .35 * l0 * l1 || l1 < .04 * Math.max(ex * ex + ey * ey + ez * ez, n1[3])) vale = false;
      }
      if (!vale || comunes !== suyos) continue;
      va[u] = v; hechos++; for (let k = 0; k < Q; k++) C[v * Q + k] += C[u * Q + k]; if (borde[u]) borde[v] = 1;
      for (const w of [u, v]) for (let i = de[w]; i < de[w + 1]; i++) for (let k = 0; k < 3; k++) cerrojo[T[lista[i] * 3 + k]] = 1;
    }
    const sigue = []; for (let t = 0; t < T.length; t += 3) { const a = va[T[t]], b = va[T[t + 1]], c = va[T[t + 2]]; if (a !== b && b !== c && c !== a) sigue.push(a, b, c); }
    T = Int32Array.from(sigue); if (hechos < vivos * .012) break;
  }
  const nuevo = new Int32Array(N).fill(-1), r = { ...g, pos: [], nrm: [], col: [], alfa: alfa ? [] : undefined, idx: [], peso: [] };
  for (const v of T) { if (nuevo[v] < 0) { nuevo[v] = r.pos.length; r.pos.push(g.pos[v]); r.nrm.push(g.nrm[v]); r.col.push(g.col[v]); if (alfa) r.alfa.push(alfa[v]); if (g.peso?.length) r.peso.push(g.peso[v]); } r.idx.push(nuevo[v]); }
  return r;
}

// Lo que se lleva en la mano se ve de muy cerca, y las caras también.
const CARA = .0026;
export const FINO = {
  mano: .0005, mano_linterna: .0005, mano_caja: .0005, linterna: .0007, pizza: .0014, pizza_cerrada: .0014, recibo: .001, telefono: .0014, llave: .0014, marco: .002, esqueleto: .003, fantasmita: .003,
  porcion: .0014, murcielago_vuela: .0016, seto: .011, fuente: .006,
  beto: CARA, vane: CARA, pura: CARA, ramirez: CARA, abelardo: CARA, trasto: CARA, remedios: CARA, evaristo: CARA, colmillo: CARA, paquito: CARA, condesa: CARA, sapo: CARA, pato: CARA, brazo_suelto: CARA,
};

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  const { leer, glb } = await import('./malla.mjs'), dir = path.join(path.dirname(fileURLToPath(import.meta.url)), '../../juego/modelos'), a = process.argv.slice(2);
  let fino = 0; const n = []; for (let i = 0; i < a.length; i++) a[i] === '--fino' ? fino = +a[++i] : n.push(a[i]);
  for (const x of n.length ? n : fs.readdirSync(dir).filter(f => f.endsWith('.glb')).map(f => f.slice(0, -4))) {
    const ruta = path.join(dir, x + '.glb'), t = Date.now(), M = leer(ruta), antes = M.grupos.reduce((s, g) => s + g.idx.length / 3, 0), peso = fs.statSync(ruta).size;
    M.grupos = M.grupos.map(g => aligera(g, { fino: fino || FINO[x] || .004 })); glb(M, ruta, true);
    console.log(`${x}: ${antes} → ${M.grupos.reduce((s, g) => s + g.idx.length / 3, 0)} triángulos, ${peso / 1024 | 0} → ${fs.statSync(ruta).size / 1024 | 0} KB, ${((Date.now() - t) / 1000).toFixed(1)} s`);
  }
}
