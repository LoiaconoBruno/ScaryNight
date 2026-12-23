// Formas 3D descritas con funciones de distancia: f(x,y,z) < 0 dentro, > 0 fuera.
// Y es hacia arriba y los personajes miran hacia +Z. Unidades: metros.
const { sin, cos, abs, max, min, sqrt, PI } = Math;
export const G = PI / 180;
export const clamp = (v, a = 0, b = 1) => (v < a ? a : v > b ? b : v);
export const mez = (a, b, t) => a + (b - a) * t;
export const paso = (a, b, v) => { const t = clamp((v - a) / (b - a)); return t * t * (3 - 2 * t); };

/* ---------- colores ---------- */
export const hex = h => (Array.isArray(h) ? h : [1, 3, 5].map(i => parseInt(h.slice(i, i + 2), 16) / 255));
export const mezc = (a, b, t) => { a = hex(a); b = hex(b); return a.map((v, i) => mez(v, b[i], t)); };

/* ---------- formas básicas ---------- */
export const esf = r => (x, y, z) => sqrt(x * x + y * y + z * z) - r;
export const elip = (a, b, c) => {
  const ia = 1 / a, ib = 1 / b, ic = 1 / c, m = min(a, b, c);
  return (x, y, z) => {
    const px = x * ia, py = y * ib, pz = z * ic, k0 = sqrt(px * px + py * py + pz * pz);
    if (k0 < 1e-5) return -m;
    const qx = px * ia, qy = py * ib, qz = pz * ic;
    return k0 * (k0 - 1) / sqrt(qx * qx + qy * qy + qz * qz);
  };
};
export const caja = (a, b, c, r = .02) => {
  const A = a - r, B = b - r, C = c - r;
  return (x, y, z) => {
    const qx = abs(x) - A, qy = abs(y) - B, qz = abs(z) - C;
    const ox = max(qx, 0), oy = max(qy, 0), oz = max(qz, 0);
    return sqrt(ox * ox + oy * oy + oz * oz) + min(max(qx, qy, qz), 0) - r;
  };
};
export const cil = (h, R, r = .01) => (x, y, z) => {
  const dx = sqrt(x * x + z * z) - R + r, dy = abs(y) - h + r, ox = max(dx, 0), oy = max(dy, 0);
  return min(max(dx, dy), 0) + sqrt(ox * ox + oy * oy) - r;
};
export const tronco = (h, r1, r2, r = .01) => { // r1 abajo, r2 arriba
  const R1 = max(r1 - r, 1e-4), R2 = max(r2 - r, 1e-4), H = h - r, kx = R2 - R1, ky = 2 * H, kk = kx * kx + ky * ky;
  return (x, y, z) => {
    const q = sqrt(x * x + z * z), ax = q - min(q, y < 0 ? R1 : R2), ay = abs(y) - H;
    const t = clamp(((R2 - q) * kx + (H - y) * ky) / kk), bx = q - R2 + kx * t, by = y - H + ky * t;
    return (bx < 0 && ay < 0 ? -1 : 1) * sqrt(min(ax * ax + ay * ay, bx * bx + by * by)) - r;
  };
};
export const toro = (R, r) => (x, y, z) => { const q = sqrt(x * x + z * z) - R; return sqrt(q * q + y * y) - r; };
export const cap = (a, b, r1, r2 = r1) => { // cápsula con dos radios
  const bx = b[0] - a[0], by = b[1] - a[1], bz = b[2] - a[2], l2 = bx * bx + by * by + bz * bz + 1e-12;
  const rr = r1 - r2, a2 = l2 - rr * rr, il2 = 1 / l2, srr = Math.sign(rr) * rr * rr;
  return (x, y, z) => {
    const px = x - a[0], py = y - a[1], pz = z - a[2], Y = px * bx + py * by + pz * bz, Z = Y - l2;
    const vx = px * l2 - bx * Y, vy = py * l2 - by * Y, vz = pz * l2 - bz * Y;
    const x2 = vx * vx + vy * vy + vz * vz, y2 = Y * Y * l2, z2 = Z * Z * l2, k = srr * x2;
    if (Math.sign(Z) * a2 * z2 > k) return sqrt(x2 + z2) * il2 - r2;
    if (Math.sign(Y) * a2 * y2 < k) return sqrt(x2 + y2) * il2 - r1;
    return (sqrt(x2 * a2 * il2) + Y * rr) * il2 - r1;
  };
};

/* ---------- curvas y perfiles ---------- */
const cr = (p0, p1, p2, p3, t) => .5 * (2 * p1 + (p2 - p0) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t + (3 * p1 - p0 - 3 * p2 + p3) * t * t * t);
export function curva(pts, n = 6, cerrada = false) {
  const m = pts.length, g = i => (cerrada ? pts[(i + m) % m] : pts[clamp(i, 0, m - 1)]), out = [];
  for (let i = 0; i < (cerrada ? m : m - 1); i++) for (let s = 0; s < n; s++)
    out.push(pts[0].map((_, d) => cr(g(i - 1)[d], g(i)[d], g(i + 1)[d], g(i + 2)[d], s / n)));
  if (!cerrada) out.push([...pts[m - 1]]);
  return out;
}
export function poli(pts) { // distancia con signo a un polígono 2D
  const n = pts.length, X = Float64Array.from(pts, p => p[0]), Y = Float64Array.from(pts, p => p[1]);
  const x0 = min(...X), x1 = max(...X), y0 = min(...Y), y1 = max(...Y);
  return (px, py) => {
    const fx = max(x0 - px, px - x1, 0), fy = max(y0 - py, py - y1, 0); if (fx + fy > .2) return sqrt(fx * fx + fy * fy);
    let d = 1e9, s = 1;
    for (let i = 0, j = n - 1; i < n; j = i++) {
      const ex = X[j] - X[i], ey = Y[j] - Y[i], wx = px - X[i], wy = py - Y[i];
      let t = (wx * ex + wy * ey) / (ex * ex + ey * ey + 1e-14); t = t < 0 ? 0 : t > 1 ? 1 : t;
      const bx = wx - ex * t, by = wy - ey * t, dd = bx * bx + by * by;
      if (dd < d) d = dd;
      const c1 = py >= Y[i], c2 = py < Y[j], c3 = ex * wy > ey * wx;
      if ((c1 && c2 && c3) || (!c1 && !c2 && !c3)) s = -s;
    }
    return s * sqrt(d);
  };
}
// Perfil [radio, altura] girado alrededor del eje Y
export function torno(pts, n = 6) {
  const c = n > 1 ? curva(pts, n) : pts, p = poli([...c, [-1.5, c.at(-1)[1]], [-1.5, c[0][1]]]);
  return (x, y, z) => p(sqrt(x * x + z * z), y);
}
// Silueta 2D (x,y) con grosor en Z
export function placa(pts, g, r = .008, n = 0) {
  const p = poli(n ? curva(pts, n, true) : pts);
  return (x, y, z) => { const dx = p(x, y) + r, dy = abs(z) - g + r, ox = max(dx, 0), oy = max(dy, 0); return min(max(dx, dy), 0) + sqrt(ox * ox + oy * oy) - r; };
}
export function tubo(pts, r, n = 6) { // tubo por una curva 3D, con radio variable
  const R = Array.isArray(r) ? r : pts.map(() => r), c = curva(pts.map((p, i) => [...p, R[i]]), n), g = [];
  for (let i = 0; i < c.length - 1; i += 5) {
    const f = [], b = [9, 9, 9, -9, -9, -9];
    for (let k = i; k < min(i + 5, c.length - 1); k++) { f.push(cap(c[k], c[k + 1], max(c[k][3], .001), max(c[k + 1][3], .001))); for (const q of [c[k], c[k + 1]]) for (let d = 0; d < 3; d++) { b[d] = min(b[d], q[d] - q[3]); b[d + 3] = max(b[d + 3], q[d] + q[3]); } }
    g.push({ f, b });
  }
  return (x, y, z) => {
    let d = 1e9;
    for (const { f, b } of g) {
      const dx = max(b[0] - x, x - b[3], 0), dy = max(b[1] - y, y - b[4], 0), dz = max(b[2] - z, z - b[5], 0), q = dx * dx + dy * dy + dz * dz;
      if (q > 0 && (d <= 0 || q >= d * d)) continue;
      if (q > .03) { d = sqrt(q); continue; }
      for (const h of f) { const v = h(x, y, z); if (v < d) d = v; }
    }
    return d;
  };
}

/* ---------- combinaciones ---------- */
export const u = (...f) => { const n = f.length; return (x, y, z) => { let d = 1e9; for (let i = 0; i < n; i++) { const v = f[i](x, y, z); if (v < d) d = v; } return d; }; };
const smin = (a, b, k) => { const h = max(k - abs(a - b), 0) / k; return min(a, b) - h * h * k * .25; };
export const su = (k, ...f) => { const n = f.length; return (x, y, z) => { let d = f[0](x, y, z); for (let i = 1; i < n; i++) d = smin(d, f[i](x, y, z), k); return d; }; };
export const resta = (k, a, ...b) => (x, y, z) => { let d = -a(x, y, z); for (const g of b) d = smin(d, g(x, y, z), k); return -d; };
export const inter = (k, a, b) => (x, y, z) => -smin(-a(x, y, z), -b(x, y, z), k);
export const infla = (r, f) => (x, y, z) => f(x, y, z) - r;
export const casc = (g, f) => (x, y, z) => abs(f(x, y, z)) - g;
export const encima = (h, f, k = .01) => inter(k, f, (x, y) => h - y); // se queda con y > h
export const debajo = (h, f, k = .01) => inter(k, f, (x, y) => y - h);

/* ---------- colocar ---------- */
const rotm = (a, b, c) => {
  const cx = cos(a * G), sx = sin(a * G), cy = cos(b * G), sy = sin(b * G), cz = cos(c * G), sz = sin(c * G);
  return [cz * cy, cz * sy * sx - sz * cx, cz * sy * cx + sz * sx, sz * cy, sz * sy * sx + cz * cx, sz * sy * cx - cz * sx, -sy, cy * sx, cy * cx];
};
export const en = (a, b, c, f) => (x, y, z) => f(x - a, y - b, z - c);
export const gira = (a, b, c, f) => { const m = rotm(a, b, c); return (x, y, z) => f(m[0] * x + m[3] * y + m[6] * z, m[1] * x + m[4] * y + m[7] * z, m[2] * x + m[5] * y + m[8] * z); };
export const esc = (s, f) => (x, y, z) => f(x / s, y / s, z / s) * s;
export const esc3 = (a, b, c, f) => { const m = min(a, b, c); return (x, y, z) => f(x / a, y / b, z / c) * m; };
export const esp = f => (x, y, z) => f(abs(x), y, z);
export const dobla = (k, f) => (x, y, z) => { const a = k * y, c = cos(a), s = sin(a); return f(c * x - s * y, s * x + c * y, z); };
const nor = v => { const l = Math.hypot(...v) || 1; return v.map(q => q / l); };
export const cruz = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
// Coloca una forma con su eje Y apuntando a dy y su cara +Z hacia dz
export const orienta = (o, dy, dz, f) => {
  const Y = nor(dy), X = nor(cruz(Y, dz)), Z = cruz(X, Y);
  return (x, y, z) => { x -= o[0]; y -= o[1]; z -= o[2]; return f(x * X[0] + y * X[1] + z * X[2], x * Y[0] + y * Y[1] + z * Y[2], x * Z[0] + y * Z[1] + z * Z[2]); };
};

/* ---------- muchas piezas pequeñas (pelo, rizos) ---------- */
export function nube(items, celda = .12) { // items: {f, c:[x,y,z], r}
  const m = new Map(), k = (i, j, l) => (i + 512) + (j + 512) * 1024 + (l + 512) * 1048576;
  for (const it of items) {
    const a = it.c.map(v => Math.floor((v - it.r - celda) / celda)), b = it.c.map(v => Math.floor((v + it.r + celda) / celda));
    for (let i = a[0]; i <= b[0]; i++) for (let j = a[1]; j <= b[1]; j++) for (let l = a[2]; l <= b[2]; l++) { const q = k(i, j, l); if (!m.has(q)) m.set(q, []); m.get(q).push(it.f); }
  }
  return (x, y, z) => {
    const L = m.get(k(Math.floor(x / celda), Math.floor(y / celda), Math.floor(z / celda)));
    let d = celda * .95; if (L) for (const f of L) { const v = f(x, y, z); if (v < d) d = v; }
    return d;
  };
}
export const azar = s => () => { s |= 0; s = s + 0x6D2B79F5 | 0; let t = Math.imul(s ^ s >>> 15, 1 | s); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296; };
export const grad = (f, x, y, z, e = .003) => nor([f(x + e, y, z) - f(x - e, y, z), f(x, y + e, z) - f(x, y - e, z), f(x, y, z + e) - f(x, y, z - e)]);

/* ---------- piezas de un personaje ---------- */
// mat: r rugosidad, m metal, e brillo propio, a opacidad
export const P = (f, col, cel = .02, mat = {}) => ({ f, col, cel, mat });
export const mueve = (partes, { p = [0, 0, 0], g = [0, 0, 0], c = [0, 0, 0], e = 1 }) => {
  const m = rotm(...g), inv = (x, y, z) => { x = (x - c[0] - p[0]) / e; y = (y - c[1] - p[1]) / e; z = (z - c[2] - p[2]) / e; return [m[0] * x + m[3] * y + m[6] * z + c[0], m[1] * x + m[4] * y + m[7] * z + c[1], m[2] * x + m[5] * y + m[8] * z + c[2]]; };
  return partes.flat().map(q => ({ ...q, cel: q.cel * e, f: (x, y, z) => { const v = inv(x, y, z); return q.f(v[0], v[1], v[2]) * e; }, col: typeof q.col === 'function' ? (x, y, z) => q.col(...inv(x, y, z)) : q.col }));
};

export function ojo(x, y, z, r, o = {}) {
  // mira: hacia dónde ve; p: tamaño de pupila; par/aba: párpado de arriba/abajo (0 a 1); ladeo: enfado o pena
  const { mira = [0, 0], p = .5, fp = 1, par = 0, aba = 0, piel = '#e9a877', ladeo = 0, blanco = '#fffaf0', iris = '#1a1222', prof = .85, e = 0, brillo = true, ang = 0 } = o;
  const L = f => en(x, y, z, gira(0, ang, 0, f)), M = { r: .3, ao: .3, ...(e ? { e } : {}) }, out = [P(L(elip(r, r, r * prof)), blanco, r * .15, M)];
  const boton = (q, a, b, frente) => { q = nor(q); const c = sqrt(1 - Math.min(.9, a * a)), g = (frente - c) * r; return L(esc3(1, 1, prof, orienta(q.map(v => v * c * r), [0, 1, .001], q, elip(a * r, b * r, g)))); };
  out.push(P(boton([mira[0], mira[1], 1], p, p * fp, 1.035), iris, r * .075, { r: .15, ao: .2 }));
  if (brillo) out.push(P(boton([mira[0] - p * .4, mira[1] + p * .42 * fp, 1], p * .3, p * .3, 1.075), '#ffffff', r * .05, { r: .2, e: .5 }));
  if (par > 0) out.push(P(L(gira(0, 0, ladeo, inter(r * .1, elip(r * 1.14, r * 1.14, r * prof * 1.17), (a, b) => r * (1 - 2 * par) - b))), piel, r * .1));
  if (aba > 0) out.push(P(L(gira(0, 0, -ladeo * .4, inter(r * .1, elip(r * 1.13, r * 1.13, r * prof * 1.15), (a, b) => b + r * (1 - 2 * aba)))), piel, r * .1));
  return out;
}
// Punto sobre la superficie de una forma, mirando de frente
export const sobre = (f, x, y, dz = 0, z = 1.6) => { let m = 9, zm = 0; for (let i = 0; i < 120; i++) { const d = f(x, y, z); if (d < m) { m = d; zm = z; } if (d < .0005 || z < -.6) break; z -= Math.max(d * .8, .0004); } return [x, y, zm + dz]; };
// Lámina fina pegada a una forma: franjas y parches con borde nítido
export const zona = (f, region, g = .004, k = .006) => inter(k, infla(g, f), region);

// Mano de tres dedos y pulgar. Muñeca en el origen, dedos hacia +Y, palma hacia +Z.
export function mano(tipo = 'abierta', lado = 1, s = 1) {
  const palma = en(0, .058, 0, elip(.056, .062, .036)), pulgar = (a, b) => cap([.036 * lado, .035, .004], [a * lado, b, .014], .022, .019);
  const D = [-.036, 0, .036], recto = (i, l = 1, ab = 1) => cap([D[i], .09, 0], [D[i] * (1 + .55 * ab), .09 + .088 * l * (i === 1 ? 1.12 : 1), .004], .021, .018);
  const cerrado = i => u(cap([D[i], .095, .004], [D[i], .118, .04], .021, .02), cap([D[i], .118, .04], [D[i], .07, .052], .02, .018));
  const f = {
    abierta: () => su(.022, palma, recto(0), recto(1), recto(2), pulgar(.098, .092)),
    puño: () => su(.016, palma, cerrado(0), cerrado(1), cerrado(2), cap([.04 * lado, .04, .01], [.012 * lado, .092, .062], .021, .018)),
    v: () => su(.016, palma, recto(lado > 0 ? 2 : 0, 1.25, 1.5), recto(1, 1.2, 1), cerrado(lado > 0 ? 0 : 2), cap([.04 * lado, .04, .01], [.0 * lado, .085, .06], .021, .018)),
    indice: () => su(.016, palma, recto(lado > 0 ? 2 : 0, 1.35, .3), cerrado(1), cerrado(lado > 0 ? 0 : 2), cap([.04 * lado, .04, .01], [.005 * lado, .088, .058], .021, .018)),
    agarre: () => su(.016, palma, ...D.map(x => u(cap([x, .092, .002], [x, .125, .032], .021, .02), cap([x, .125, .032], [x, .108, .068], .02, .018))), cap([.04 * lado, .035, .01], [.045 * lado, .075, .066], .022, .018)),
    pinza: () => su(.016, palma, cap([D[lado > 0 ? 2 : 0], .092, .002], [D[lado > 0 ? 2 : 0] * .8, .14, .045], .02, .016), recto(1, .95, .6), recto(lado > 0 ? 0 : 2, 1, 1.6), cap([.04 * lado, .035, .01], [.03 * lado, .11, .07], .021, .016)),
  }[tipo]();
  return s === 1 ? f : esc(s, f);
}

// Tira de papel o tela: curva [z,y] con ancho en X
export function tira(pts, ancho, g = .004, n = 8) {
  const c = n ? curva(pts, n) : pts;
  return (x, y, z) => {
    let d = 1e9;
    for (let i = 0; i < c.length - 1; i++) { const ex = c[i + 1][0] - c[i][0], ey = c[i + 1][1] - c[i][1], wx = z - c[i][0], wy = y - c[i][1], t = clamp((wx * ex + wy * ey) / (ex * ex + ey * ey + 1e-12)); d = min(d, Math.hypot(wx - ex * t, wy - ey * t)); }
    const a = d - g, b = abs(x) - ancho, ox = max(a, 0), oy = max(b, 0); return min(max(a, b), 0) + sqrt(ox * ox + oy * oy);
  };
}
// Brazo de goma: manga hasta la fracción t y después piel
export function brazo(h, e, w, o = {}) {
  const { t = .5, manga = '#e5402f', piel = '#eba97c', rm = [.078, .07], rb = [.046, .04], puño = null, n = 8 } = o;
  const c = curva([h, e, w], n), k = Math.round((c.length - 1) * t), tr = (a, r) => u(...a.slice(1).map((q, i) => cap(a[i], q, mez(r[0], r[1], i / (a.length - 1)), mez(r[0], r[1], (i + 1) / (a.length - 1))))), out = [];
  if (t > 0) out.push(P(tr(c.slice(0, k + 1), rm), manga, .018));
  if (t < 1) out.push(P(tr(c.slice(Math.max(0, k - 1)), rb), piel, .014));
  if (puño) { const a = c[k], b = c[Math.max(0, k - 1)], d = nor([a[0] - b[0], a[1] - b[1], a[2] - b[2]]); out.push(P(cap([a[0] - d[0] * .02, a[1] - d[1] * .02, a[2] - d[2] * .02], [a[0] + d[0] * .012, a[1] + d[1] * .012, a[2] + d[2] * .012], rm[1] + .01), puño, .015)); }
  return out;
}
