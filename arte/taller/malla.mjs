// De forma a malla: "surface nets" sobre un octree, con sombra de contacto por vértice.
import fs from 'node:fs';
import { hex, clamp, mez, paso } from './formas.mjs';
const { abs, sqrt } = Math;

function mallar(f, cel, lim) {
  const L = Math.max(1, Math.ceil(Math.log2(Math.max(lim[3] - lim[0], lim[4] - lim[1], lim[5] - lim[2]) / cel))), N = 1 << L, M = N + 2;
  const [ox, oy, oz] = lim, C = [], val = new Map(), at = (i, j, k) => {
    const q = i + M * (j + M * k); let v = val.get(q);
    if (v === undefined) { v = f(ox + i * cel, oy + j * cel, oz + k * cel); val.set(q, v); } return v;
  };
  (function baja(i, j, k, n) {
    const h = n * cel / 2, d = f(ox + i * cel + h, oy + j * cel + h, oz + k * cel + h);
    if (abs(d) > h * 2.3 + cel * .5) return;
    if (n === 1) { C.push([i, j, k]); return; }
    const m = n / 2; for (let q = 0; q < 8; q++) baja(i + (q & 1) * m, j + (q >> 1 & 1) * m, k + (q >> 2) * m, m);
  })(0, 0, 0, N);
  const id = new Map(), pos = [], tri = [], key = (i, j, k) => i + M * (j + M * k), v = new Float64Array(8);
  const E = [[0, 1], [2, 3], [4, 5], [6, 7], [0, 2], [1, 3], [4, 6], [5, 7], [0, 4], [1, 5], [2, 6], [3, 7]], act = [];
  for (const c of C) {
    const [i, j, k] = c; let m = 0;
    for (let q = 0; q < 8; q++) { v[q] = at(i + (q & 1), j + (q >> 1 & 1), k + (q >> 2)); if (v[q] < 0) m |= 1 << q; }
    if (m === 0 || m === 255) continue;
    let x = 0, y = 0, z = 0, n = 0;
    for (const [a, b] of E) if ((v[a] < 0) !== (v[b] < 0)) { const t = v[a] / (v[a] - v[b]); x += mez(a & 1, b & 1, t); y += mez(a >> 1 & 1, b >> 1 & 1, t); z += mez(a >> 2, b >> 2, t); n++; }
    let p = [ox + (i + x / n) * cel, oy + (j + y / n) * cel, oz + (k + z / n) * cel];
    id.set(key(i, j, k), pos.length); pos.push(p); act.push(c);
  }
  const e = cel * .3;
  const nrm = pos.map(p => {
    let g = [0, 1, 0];
    for (let s = 0; s < 3; s++) {
      const d = f(...p); g = [f(p[0] + e, p[1], p[2]) - f(p[0] - e, p[1], p[2]), f(p[0], p[1] + e, p[2]) - f(p[0], p[1] - e, p[2]), f(p[0], p[1], p[2] + e) - f(p[0], p[1], p[2] - e)];
      const l = Math.hypot(...g) || 1; g = g.map(q => q / l); if (s < 2) { const w = clamp(d, -cel * .6, cel * .6); for (let a = 0; a < 3; a++) p[a] -= g[a] * w; }
    } return g;
  });
  const quad = (a, b, c, d, s) => { if (a === undefined || b === undefined || c === undefined || d === undefined) return; const A = pos[a], Cc = pos[c], B = pos[b], D = pos[d]; const d1 = Math.hypot(A[0] - Cc[0], A[1] - Cc[1], A[2] - Cc[2]), d2 = Math.hypot(B[0] - D[0], B[1] - D[1], B[2] - D[2]); const t = d1 < d2 ? [[a, b, c], [a, c, d]] : [[a, b, d], [b, c, d]]; for (const q of t) tri.push(s ? [q[0], q[2], q[1]] : q); };
  const g = (i, j, k) => id.get(key(i, j, k));
  for (const [i, j, k] of act) {
    const a = at(i, j, k) < 0;
    if (a !== at(i + 1, j, k) < 0) quad(g(i, j, k), g(i, j - 1, k), g(i, j - 1, k - 1), g(i, j, k - 1), !a);
    if (a !== at(i, j + 1, k) < 0) quad(g(i, j, k), g(i, j, k - 1), g(i - 1, j, k - 1), g(i - 1, j, k), !a);
    if (a !== at(i, j, k + 1) < 0) quad(g(i, j, k), g(i - 1, j, k), g(i - 1, j - 1, k), g(i, j - 1, k), !a);
  }
  return { pos, nrm, tri };
}

export function construye(partes, o = {}) {
  const { lim = [-2, -.25, -2, 2, 3.75, 2], suelo = true, detalle = 1, sombra = [.30, .20, .44], alto = 1.8 } = o;
  const op = partes.filter(p => (p.mat.a ?? 1) >= .99), grupos = new Map();
  let nt = 0, nv = 0;
  // caja envolvente de cada pieza: evita calcular las que están lejos
  const mallas = partes.map(p => { const m = mallar(p.f, p.cel * (p.cel > .0155 ? detalle : 1 + (detalle - 1) * .6), lim), c = [9, 9, 9, -9, -9, -9]; for (const q of m.pos) for (let i = 0; i < 3; i++) { if (q[i] < c[i]) c[i] = q[i]; if (q[i] > c[i + 3]) c[i + 3] = q[i]; } m.caja = c; p.caja = c; return m; });
  const lejos = (c, x, y, z) => { const a = Math.max(c[0] - x, x - c[3], 0), b = Math.max(c[1] - y, y - c[4], 0), d = Math.max(c[2] - z, z - c[5], 0); return sqrt(a * a + b * b + d * d); };
  partes.forEach((p, ip) => {
    const m = mallas[ip], eps = -p.cel * .8, cerca = op.filter(q => q !== p && q.suelto === p.suelto && q.caja[0] < p.caja[3] && q.caja[3] > p.caja[0] && q.caja[1] < p.caja[4] && q.caja[4] > p.caja[1] && q.caja[2] < p.caja[5] && q.caja[5] > p.caja[2]);
    // quita lo que queda escondido dentro de otra pieza
    const hund = m.pos.map(q => { for (const g of cerca) if (lejos(g.caja, ...q) === 0 && g.f(q[0], q[1], q[2]) < eps) return 1; return 0; });
    const tri = m.tri.filter(t => !(hund[t[0]] && hund[t[1]] && hund[t[2]])), usa = new Map(), k = JSON.stringify(p.mat);
    if (!grupos.has(k)) grupos.set(k, { mat: p.mat, pos: [], nrm: [], col: [], idx: [], peso: [] });
    const G = grupos.get(k), vecinas = op.filter(q => q.caja[0] < p.caja[3] + .3 && q.caja[3] > p.caja[0] - .3 && q.caja[1] < p.caja[4] + .3 && q.caja[4] > p.caja[1] - .3 && q.caja[2] < p.caja[5] + .3 && q.caja[5] > p.caja[2] - .3);
    for (const t of tri) for (const a of t) {
      let n = usa.get(a);
      if (n === undefined) {
        n = G.pos.length; usa.set(a, n); const q = m.pos[a], w = m.nrm[a]; let oc = 0, pe = 1, s = 0;
        for (const h of [.012, .03, .06, .11, .19, .3]) { // oclusión: cuánto espacio libre hay delante
          const x = q[0] + w[0] * h, y = q[1] + w[1] * h, z = q[2] + w[2] * h; let d = suelo ? Math.min(h, y + .002) : h;
          for (const g of vecinas) if (lejos(g.caja, x, y, z) < d) { const v = g.f(x, y, z); if (v < d) d = v; } oc += pe * clamp((h - d) / h); s += pe; pe *= .82;
        }
        const ao = clamp(1 - oc / s * 1.05), lz = 1 - (1 - ao) * (p.mat.ao ?? .7), gr = mez(.86, 1.04, paso(0, alto, q[1]));
        const c = hex(typeof p.col === 'function' ? p.col(...q, w) : p.col).map((v, i) => clamp(v * mez(sombra[i], 1, lz) * (p.mat.e ? 1 : gr)));
        G.pos.push(q); G.nrm.push(w); G.col.push(c); nv++;
        if (o.huesos) G.peso.push(typeof p.h === 'string' ? [[p.h, 1]] : (p.h ?? o.reparte)(...q));
      } G.idx.push(n);
    }
    nt += tri.length;
  });
  return { grupos: [...grupos.values()].filter(g => g.idx.length), nt, nv, huesos: o.huesos, separado: o.separado };
}

const lin = v => (v <= .04045 ? v / 12.92 : ((v + .055) / 1.055) ** 2.4);
// Todo lo opaco en una sola pieza, para que el juego lo dibuje de una vez. La rugosidad
// viaja en el cuarto canal del color; un cero quiere decir que esa parte brilla sola.
export function fundir(grupos) {
  const uno = { mat: { todo: 1 }, pos: [], nrm: [], col: [], alfa: [], idx: [], peso: [] }, resto = [];
  for (const g of grupos) {
    if ((g.mat.a ?? 1) < .99) { resto.push(g); continue; }
    const de = uno.pos.length, alfa = (g.mat.e ?? 0) >= .5 ? 0 : Math.max(.06, g.mat.r ?? .62);
    for (const k of ['pos', 'nrm', 'col', 'peso']) for (const v of g[k]) uno[k].push(v);
    for (let i = 0; i < g.pos.length; i++) uno.alfa.push(g.alfa?.[i] ?? alfa);
    for (const i of g.idx) uno.idx.push(i + de);
  }
  return uno.pos.length ? [uno, ...resto] : resto;
}
// srgb: los colores van tal cual, para que el juego no pierda matices en los tonos oscuros
export function glb(M, ruta, srgb = false) {
  const bufs = [], vistas = [], acc = [], prim = [], mats = []; let off = 0;
  const mete = (arr, tipo, comp, n, extra = {}) => { const b = Buffer.from(arr.buffer, arr.byteOffset, arr.byteLength), pad = (4 - b.length % 4) % 4; vistas.push({ buffer: 0, byteOffset: off, byteLength: b.length }); bufs.push(b, Buffer.alloc(pad)); off += b.length + pad; acc.push({ bufferView: vistas.length - 1, componentType: comp, count: n, type: tipo, ...extra }); return acc.length - 1; };
  if (M.huesos !== undefined && !Object.keys(M.huesos ?? {}).length) throw Error('huesos vacíos: ¿una pieza del personaje se llama igual que la ayuda que los crea?');
  const nombres = M.huesos ? Object.keys(M.huesos) : [];
  const pesos = (g, n) => { if (!nombres.length) return {}; const J = new Uint8Array(n * 4), W = new Float32Array(n * 4); g.peso.forEach((p, i) => p.forEach(([h, w], k) => { const j = nombres.indexOf(h); if (j < 0) throw Error('no existe el hueso ' + h); J[i * 4 + k] = j; W[i * 4 + k] = w; })); return { JOINTS_0: mete(J, 'VEC4', 5121, n), WEIGHTS_0: mete(W, 'VEC4', 5126, n) }; };
  for (const g of srgb && !M.separado ? fundir(M.grupos) : M.grupos) {
    const n = g.pos.length, mn = [9, 9, 9], mx = [-9, -9, -9]; g.pos.forEach(p => p.forEach((v, i) => { mn[i] = Math.min(mn[i], v); mx[i] = Math.max(mx[i], v); }));
    const { r = .62, m = 0, e = 0, a = 1 } = g.mat, c = new Uint16Array(n * 4); g.col.forEach((v, i) => { for (let q = 0; q < 3; q++) c[i * 4 + q] = Math.round((srgb ? v[q] : lin(v[q])) * 65535); c[i * 4 + 3] = Math.round((g.alfa?.[i] ?? 1) * 65535); });
    prim.push({ attributes: { POSITION: mete(Float32Array.from(g.pos.flat()), 'VEC3', 5126, n, { min: mn.map(Math.fround), max: mx.map(Math.fround) }), NORMAL: mete(Float32Array.from(g.nrm.flat()), 'VEC3', 5126, n), COLOR_0: mete(c, 'VEC4', 5123, n, { normalized: true }), ...pesos(g, n) }, indices: n < 65536 ? mete(Uint16Array.from(g.idx), 'SCALAR', 5123, g.idx.length) : mete(Uint32Array.from(g.idx), 'SCALAR', 5125, g.idx.length), material: mats.length });
    mats.push({ name: g.mat.todo ? 'todo' : `r${r}_m${m}_e${e}_a${a}`, pbrMetallicRoughness: { baseColorFactor: [1, 1, 1, a], roughnessFactor: r, metallicFactor: m }, ...(a < 1 ? { alphaMode: 'BLEND' } : {}), ...(srgb && e >= .5 ? { extensions: { KHR_materials_unlit: {} } } : {}) });
  }
  // huesos sin giro en reposo: basta con su posición respecto al padre
  const nodos = [{ name: 'figura', mesh: 0, ...(nombres.length ? { skin: 0 } : {}) }], raiz = [0]; let pieles;
  if (nombres.length) {
    const sitio = h => M.huesos[h][1], inv = new Float32Array(nombres.length * 16);
    nombres.forEach((h, i) => { const [pa] = M.huesos[h], a = sitio(h), b = pa ? sitio(pa) : [0, 0, 0], hijos = nombres.flatMap((q, k) => (M.huesos[q][0] === h ? [k + 1] : [])); nodos.push({ name: h, translation: a.map((v, k) => v - b[k]), ...(hijos.length ? { children: hijos } : {}) }); if (!pa) raiz.push(i + 1); inv.set([1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, -a[0], -a[1], -a[2], 1], i * 16); });
    pieles = [{ inverseBindMatrices: mete(inv, 'MAT4', 5126, nombres.length), joints: nombres.map((_, i) => i + 1) }];
  }
  const bin = Buffer.concat(bufs), js = JSON.stringify({ asset: { version: '2.0', generator: 'taller Malasombra' }, scene: 0, scenes: [{ nodes: raiz }], nodes: nodos, ...(pieles ? { skins: pieles } : {}), ...(mats.some(m => m.extensions) ? { extensionsUsed: ['KHR_materials_unlit'] } : {}), meshes: [{ primitives: prim }], materials: mats, accessors: acc, bufferViews: vistas, buffers: [{ byteLength: bin.length }] });
  const J = Buffer.from(js + ' '.repeat((4 - Buffer.byteLength(js) % 4) % 4)), H = Buffer.alloc(20), B = Buffer.alloc(8);
  H.write('glTF', 0); H.writeUInt32LE(2, 4); H.writeUInt32LE(28 + J.length + bin.length, 8); H.writeUInt32LE(J.length, 12); H.write('JSON', 16); B.writeUInt32LE(bin.length, 0); B.write('BIN\0', 4);
  fs.writeFileSync(ruta, Buffer.concat([H, J, B, bin]));
}
// Vuelve a abrir un modelo ya guardado para el juego.
export function leer(ruta) {
  const b = fs.readFileSync(ruta), n = b.readUInt32LE(12), j = JSON.parse(b.subarray(20, 20 + n)), bin = b.subarray(28 + n);
  const lee = k => { const a = j.accessors[k], v = j.bufferViews[a.bufferView], T = { 5126: Float32Array, 5123: Uint16Array, 5121: Uint8Array, 5125: Uint32Array }[a.componentType], c = { SCALAR: 1, VEC3: 3, VEC4: 4, MAT4: 16 }[a.type]; return { x: new T(bin.buffer.slice(bin.byteOffset + v.byteOffset, bin.byteOffset + v.byteOffset + v.byteLength)), c, n: a.count }; };
  const filas = k => { const { x, c, n } = lee(k), r = []; for (let i = 0; i < n; i++) r.push(Array.from(x.subarray(i * c, i * c + c))); return r; };
  const nombres = j.skins ? j.skins[0].joints.map(q => j.nodes[q].name) : []; let huesos;
  if (j.skins) { const inv = filas(j.skins[0].inverseBindMatrices); huesos = {}; nombres.forEach((h, i) => { const pa = j.nodes.findIndex(q => q.children?.includes(j.skins[0].joints[i])); huesos[h] = [pa > 0 ? j.nodes[pa].name : null, [-inv[i][12], -inv[i][13], -inv[i][14]]]; }); }
  let separado = false;
  const grupos = j.meshes[0].primitives.map(p => {
    const nombre = j.materials[p.material].name, m = /^r([\d.]+)_m([\d.]+)_e([\d.]+)_a([\d.]+)$/.exec(nombre), J = nombres.length ? filas(p.attributes.JOINTS_0) : null, W = J ? filas(p.attributes.WEIGHTS_0) : null, C = filas(p.attributes.COLOR_0).map(c => c.map(v => v / 65535));
    if (m && +m[4] >= .99) separado = true;
    return { mat: m ? { r: +m[1], m: +m[2], e: +m[3], a: +m[4] } : { todo: 1 }, pos: filas(p.attributes.POSITION), nrm: filas(p.attributes.NORMAL), col: C.map(c => c.slice(0, 3)), alfa: C.map(c => c[3]), idx: Array.from(lee(p.indices).x), peso: J ? J.map((q, i) => q.map((h, k) => [nombres[h], W[i][k]]).filter(([, w]) => w > 0)) : [] };
  });
  return { grupos, huesos, separado };
}
// Versión compacta para la página: posiciones de 16 bits, normales y colores de 8
export function web(M, nombre, ruta) {
  let R = 0; M.grupos.forEach(g => g.pos.forEach(p => p.forEach(v => { R = Math.max(R, abs(v)); }))); const b64 = a => Buffer.from(a.buffer, a.byteOffset, a.byteLength).toString('base64');
  const gs = M.grupos.map(g => ({ mat: g.mat, p: b64(Int16Array.from(g.pos.flat().map(v => Math.round(v / R * 32767)))), n: b64(Int8Array.from(g.nrm.flat().map(v => Math.round(v * 127)))), c: b64(Uint8Array.from(g.col.flat().map(v => Math.round(v * 255)))), i: b64(g.pos.length < 65536 ? Uint16Array.from(g.idx) : Uint32Array.from(g.idx)), g: g.pos.length >= 65536 }));
  fs.writeFileSync(ruta, JSON.stringify({ nombre, R, grupos: gs }));
}
// Formato directo para el estudio de fotos (sin importador)
export function cruda(M, ruta) {
  const bufs = [], gs = []; let off = 0; const mete = a => { const b = Buffer.from(a.buffer, a.byteOffset, a.byteLength), r = [off, b.length]; bufs.push(b); off += b.length; return r; };
  for (const g of M.grupos) { const c = new Float32Array(g.pos.length * 4); g.col.forEach((v, i) => { for (let q = 0; q < 3; q++) c[i * 4 + q] = lin(v[q]); c[i * 4 + 3] = 1; }); const x = Int32Array.from(g.idx); for (let i = 0; i < x.length; i += 3) { const t = x[i + 1]; x[i + 1] = x[i + 2]; x[i + 2] = t; } gs.push({ mat: g.mat, p: mete(Float32Array.from(g.pos.flat())), n: mete(Float32Array.from(g.nrm.flat())), c: mete(c), i: mete(x) }); }
  const j = Buffer.from(JSON.stringify(gs)), h = Buffer.alloc(4); h.writeUInt32LE(j.length); fs.writeFileSync(ruta, Buffer.concat([h, j, ...bufs]));
}
