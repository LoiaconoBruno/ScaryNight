// La letra de ScaryNight. Se modela como los personajes: cada trazo es un churro de
// plastilina, más gordo por abajo, y donde dos se tocan se funden.
// node arte/taller/letra.mjs   escribe juego/interfaz/letra.ttf
import fs from 'node:fs'; import path from 'node:path'; import { fileURLToPath } from 'node:url';
const SALIDA = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../../juego/interfaz/letra.ttf');

// Las medidas son del centro del trazo, en milésimas: mayúsculas, minúsculas, base y lo que cuelga.
const T = 640, X = 462, B = 62, D = -136, FUNDE = 34, PASO = 6;
const gordo = y => 80 - 14 * Math.min(1, Math.max(0, y / 700));
// Un churro tumbado es más fino que uno de pie: así la «e» y la «g» no se ciegan.
const APLASTA = 1.24;

// ---------- Trazos ----------
const arco = (cx, cy, rx, ry, a, b) => { const n = Math.max(6, Math.ceil(Math.abs(b - a) / 9)); return Array.from({ length: n + 1 }, (_, i) => { const t = (a + (b - a) * i / n) * Math.PI / 180; return [cx + rx * Math.cos(t), cy + ry * Math.sin(t)]; }); };
const curva = (...p) => { const s = []; for (let i = 0; i < p.length - 1; i++) { const [a, b, c, d] = [p[i - 1] ?? p[i], p[i], p[i + 1], p[i + 2] ?? p[i + 1]]; for (let j = 0; j < 10; j++) { const t = j / 10; s.push([0, 1].map(k => .5 * (2 * b[k] + (c[k] - a[k]) * t + (2 * a[k] - 5 * b[k] + 4 * c[k] - d[k]) * t * t + (3 * b[k] - a[k] - 3 * c[k] + d[k]) * t ** 3))); } } s.push(p.at(-1)); return s; };
const punto = (x, y, g = 1.18) => [[x, y, g]];
const fino = (g, trazo) => trazo.map(([x, y]) => [x, y, g]);
const gira = (trazos, cx, cy) => trazos.map(t => t.map(([x, y, g]) => [2 * cx - x, 2 * cy - y, g]));
const mueve = (trazos, dx, dy) => trazos.map(t => t.map(([x, y, g]) => [x + dx, y + dy, g]));

const panza = cx => arco(cx, 262, 178, 200, 0, 360), arcada = (x, ancho) => [...arco(x + ancho / 2, X - ancho / 2 - 14, ancho / 2, ancho / 2 + 14, 175, 0), [x + ancho, B]];
const ese = (w, base, alto) => curva([w * .95, base + alto * .84], [w * .55, base + alto], [w * .06, base + alto * .8], [w * .46, base + alto * .54], [w, base + alto * .24], [w * .48, base], [0, base + alto * .17]);
const seis = () => [curva([300, 628], [120, 520], [10, 330], [4, 230]), arco(184, 232, 180, 170, 0, 360)];
const pregunta = () => [curva([0, 520], [70, 616], [190, 632], [318, 520], [270, 400], [170, 330], [160, 262]), punto(160, 78)];
const admira = () => [[[0, T, 1.12], [0, 282, .82]], punto(0, 78)];
const agudo = (x, y) => fino(.8, [[x - 26, y], [x + 46, y + 74]]);
const virgulilla = (x, y) => fino(.66, curva([x - 118, y - 12], [x - 62, y + 40], [x, y + 8], [x + 62, y - 22], [x + 118, y + 30]));
const dieresis = (x, y) => [punto(x - 82, y, 1), punto(x + 82, y, 1)];

const L = {
  A: [[[0, B], [206, T], [412, B]], [[92, 236], [320, 236]]],
  B: [[[0, B], [0, T]], [[0, T], ...arco(160, 508, 134, 132, 90, -90), [0, 376]], [[0, 376], ...arco(178, 219, 160, 157, 90, -90), [0, B]]],
  C: [arco(218, 351, 218, 289, 50, 310)],
  D: [[[0, B], [0, T], ...arco(146, 351, 236, 289, 90, -90), [0, B]]],
  E: [[[312, T], [0, T], [0, B], [320, B]], [[0, 360], [262, 360]]],
  F: [[[312, T], [0, T], [0, B]], [[0, 346], [256, 346]]],
  G: [[...arco(218, 351, 218, 289, 52, 338), [426, 330], [276, 330]]],
  H: [[[0, B], [0, T]], [[372, B], [372, T]], [[0, 358], [372, 358]]],
  I: [[[0, B], [0, T]]],
  J: [[[246, T], ...arco(120, 210, 126, 138, 0, -160)]],
  K: [[[0, B], [0, T]], [[336, T], [24, 326]], [[128, 414], [362, B]]],
  L: [[[0, T], [0, B], [296, B]]],
  M: [[[0, B], [34, T], [250, 226], [466, T], [500, B]]],
  N: [[[0, B], [0, T], [376, B], [376, T]]],
  O: [arco(236, 351, 236, 289, 0, 360)],
  P: [[[0, B], [0, T], ...arco(172, 482, 152, 158, 90, -90), [0, 324]]],
  Q: [arco(236, 351, 236, 289, 0, 360), [[280, 206], [446, 26]]],
  R: [[[0, B], [0, T], ...arco(172, 488, 148, 152, 90, -90), [0, 336]], [[176, 330], [354, B]]],
  S: [ese(352, B, 578)],
  T: [[[0, T], [420, T]], [[210, T], [210, B]]],
  U: [[[0, T], ...arco(188, 260, 188, 188, 180, 360), [376, T]]],
  V: [[[0, T], [206, B], [412, T]]],
  W: [[[0, T], [138, B], [296, 470], [454, B], [592, T]]],
  X: [[[0, T], [378, B]], [[378, T], [0, B]]],
  Y: [[[0, T], [204, 336], [408, T]], [[204, 336], [204, B]]],
  Z: [[[8, T], [366, T], [0, B], [376, B]]],
  a: [panza(180), [[356, X], [356, B]]],
  b: [[[0, 672], [0, B]], panza(184)],
  c: [arco(178, 262, 178, 200, 50, 310)],
  d: [panza(180), [[364, 672], [364, B]]],
  e: [[[24, 258], [350, 258], ...arco(180, 262, 180, 200, 4, 302)]],
  f: [[...curva([262, 660], [170, 670], [108, 566]), [108, B]], [[0, 434], [230, 434]]],
  g: [panza(178), [[358, X], ...arco(186, -46, 172, 112, 0, -146)]],
  h: [[[0, 672], [0, B]], arcada(0, 322)],
  i: [[[0, X], [0, B]], punto(0, 650, 1.2)],
  j: [[[104, X], ...arco(-6, -26, 110, 118, 0, -96)], punto(104, 650, 1.2)],
  k: [[[0, 672], [0, B]], [[282, X], [22, 214]], [[122, 300], [308, B]]],
  l: [[[0, 672], ...arco(92, 158, 92, 88, 180, 262)]],
  m: [[[0, X], [0, B]], arcada(0, 262), arcada(262, 262)],
  n: [[[0, X], [0, B]], arcada(0, 322)],
  o: [arco(188, 262, 188, 200, 0, 360)],
  p: [[[0, X], [0, D]], panza(184)],
  q: [panza(180), [[364, X], [364, D]]],
  r: [[[0, X], [0, B]], arco(166, 268, 166, 176, 176, 62)],
  s: [ese(286, B, 400)],
  t: [[[104, 598], ...arco(204, 172, 100, 100, 180, 292)], [[0, 434], [236, 434]]],
  u: [[[0, X], ...arco(161, 228, 161, 166, 180, 360), [322, X]], [[322, X], [322, B]]],
  v: [[[0, X], [164, B], [328, X]]],
  w: [[[0, X], [116, B], [240, 344], [364, B], [480, X]]],
  x: [[[0, X], [298, B]], [[298, X], [0, B]]],
  y: [[[0, X], [172, 100]], [[336, X], [106, D]]],
  z: [[[8, X], [286, X], [0, B], [298, B]]],
  0: [arco(186, 351, 186, 289, 0, 360)],
  1: [[[0, 510], [142, T], [142, B]]],
  2: [[...curva([4, 498], [64, 606], [186, 634], [330, 512], [250, 330], [0, B]), [346, B]]],
  3: [arco(156, 506, 142, 134, 146, -90), arco(164, 218, 172, 156, 90, -148)],
  4: [[[246, T], [0, 226], [386, 226]], [[278, 400], [278, B]]],
  5: [[[318, T], [48, T], [28, 372], ...arco(162, 232, 180, 170, 128, -146)]],
  6: seis(),
  7: [[[0, T], [344, T], [128, B]]],
  8: [arco(178, 510, 136, 130, 0, 360), arco(178, 220, 176, 158, 0, 360)],
  9: gira(seis(), 184, 352),
  '.': [punto(0, 78)], ',': [[[8, 82, 1.14], [-26, -44, .62]]], ':': [punto(0, 78), punto(0, 372)], ';': [[[8, 82, 1.14], [-26, -44, .62]], punto(6, 372)], '…': [punto(0, 78), punto(214, 78), punto(428, 78)], '·': [punto(0, 300)],
  '!': admira(), '¡': gira(admira(), 0, 258), '?': pregunta(), '¿': gira(pregunta(), 160, 258),
  '-': [[[0, 262], [180, 262]]], '–': [[[0, 262], [300, 262]]], '—': [[[0, 262], [520, 262]]], _: [[[0, -60], [400, -60]]], '+': [[[0, 300], [320, 300]], [[160, 140], [160, 460]]], '=': [fino(.86, [[0, 392], [320, 392]]), fino(.86, [[0, 190], [320, 190]])], '×': [[[0, 160], [270, 430]], [[270, 160], [0, 430]]],
  '(': [curva([120, 740], [0, 520], [-14, 300], [0, 100], [120, -100])], ')': [curva([0, 740], [120, 520], [134, 300], [120, 100], [0, -100])], '/': [[[0, 0], [260, 700]]], '|': [[[0, -60], [0, 740]]],
  '\'': [[[0, 660, 1], [0, 520, .7]]], '"': [[[0, 660, 1], [0, 520, .7]], [[170, 660, 1], [170, 520, .7]]], '*': [0, 60, 120].map(a => fino(.7, [[150 - 120 * Math.cos(a * Math.PI / 180), 540 - 120 * Math.sin(a * Math.PI / 180)], [150 + 120 * Math.cos(a * Math.PI / 180), 540 + 120 * Math.sin(a * Math.PI / 180)]])),
  '‹': [fino(.9, [[150, 430], [0, 262], [150, 94]])], '›': [fino(.9, [[0, 430], [150, 262], [0, 94]])], '«': [0, 220].map(x => fino(.86, [[x + 150, 430], [x, 262], [x + 150, 94]])), '»': [0, 220].map(x => fino(.86, [[x, 430], [x + 150, 262], [x, 94]])), '<': [[[300, 480], [0, 290], [300, 100]]], '>': [[[0, 480], [300, 290], [0, 100]]],
  '%': [arco(104, 520, 104, 112, 0, 360), arco(476, 184, 104, 112, 0, 360), [[430, T], [150, B]]].map(t => fino(.8, t)), '°': [fino(.72, arco(92, 566, 92, 92, 0, 360))], '&': [curva([430, B], [250, 290], [90, 470], [120, 610], [220, 634], [300, 540], [220, 420], [40, 270], [10, 160], [120, 66], [280, 90], [420, 300])],
};
const con = (de, tilde, x, y) => [...L[de], ...tilde(x, y)], una = f => (x, y) => [f(x, y)];
L.i0 = [L.i[0]];
Object.assign(L, { á: con('a', una(agudo), 176, 596), é: con('e', una(agudo), 170, 596), í: con('i0', una(agudo), -6, 596), ó: con('o', una(agudo), 178, 596), ú: con('u', una(agudo), 152, 596), ü: con('u', dieresis, 161, 646), ñ: con('n', una(virgulilla), 164, 626), Á: con('A', una(agudo), 196, 786), É: con('E', una(agudo), 150, 786), Í: con('I', una(agudo), -6, 786), Ó: con('O', una(agudo), 226, 786), Ú: con('U', una(agudo), 178, 786), Ü: con('U', dieresis, 188, 830), Ñ: con('N', una(virgulilla), 188, 812) });
delete L.i0;

// ---------- La plastilina ----------
const azar = (i, j, s) => { let h = Math.imul(i, 374761393) ^ Math.imul(j, 668265263) ^ Math.imul(s, 1442695041); h = Math.imul(h ^ h >>> 13, 1274126177); return ((h ^ h >>> 16) >>> 0) / 4294967296; };
const ruido = (x, y, s) => { const i = Math.floor(x), j = Math.floor(y), u = x - i, v = y - j, a = u * u * (3 - 2 * u), b = v * v * (3 - 2 * v), m = (p, q, t) => p + (q - p) * t; return m(m(azar(i, j, s), azar(i + 1, j, s), a), m(azar(i, j + 1, s), azar(i + 1, j + 1, s), a), b) * 2 - 1; };
const lejos = (x, y, t) => {
  let d = 1e9;
  for (let i = 0; i < Math.max(1, t.length - 1); i++) { const a = t[i], b = t[i + 1] ?? a, ux = b[0] - a[0], uy = b[1] - a[1], l = ux * ux + uy * uy, k = l ? Math.min(1, Math.max(0, ((x - a[0]) * ux + (y - a[1]) * uy) / l)) : 0, py = a[1] + uy * k, g = (a[2] ?? 1) + ((b[2] ?? 1) - (a[2] ?? 1)) * k; d = Math.min(d, Math.hypot(x - a[0] - ux * k, (y - py) * APLASTA) - gordo(py) * g); }
  return d;
};
const campo = (trazos, s) => (x, y) => { let d = 1e9; for (const t of trazos) { const e = lejos(x, y, t), h = Math.max(0, FUNDE - Math.abs(d - e)) / FUNDE; d = Math.min(d, e) - h * h * FUNDE / 4; } return d + 4.5 * ruido(x / 130, y / 130, s); };

// El borde, por cuadritos: cada lado va con la plastilina a la derecha, y los huecos salen al revés.
const borde = (trazos, semilla) => {
  const p = trazos.flat(), x0 = Math.min(...p.map(q => q[0])) - 126, x1 = Math.max(...p.map(q => q[0])) + 126, y0 = Math.min(...p.map(q => q[1])) - 126, y1 = Math.max(...p.map(q => q[1])) + 126;
  const f = campo(trazos, semilla), n = Math.ceil((x1 - x0) / PASO), m = Math.ceil((y1 - y0) / PASO), v = Array.from({ length: m + 1 }, (_, j) => Float64Array.from({ length: n + 1 }, (_, i) => f(x0 + i * PASO, y0 + j * PASO))), sigue = new Map();
  const corta = (i, j, k, l) => { const a = v[j][i], b = v[l][k], t = a / (a - b); return [i + (k - i) * t, j + (l - j) * t]; }, clave = q => `${q[0].toFixed(5)},${q[1].toFixed(5)}`;
  for (let j = 0; j < m; j++) for (let i = 0; i < n; i++) {
    const c = [[i, j], [i + 1, j], [i + 1, j + 1], [i, j + 1]], dentro = c.map(([a, b]) => v[b][a] < 0); if (dentro.every(Boolean) || !dentro.some(Boolean)) continue;
    const sale = [], entra = []; for (let k = 0; k < 4; k++) { const a = c[k], b = c[(k + 1) % 4]; if (dentro[k] === dentro[(k + 1) % 4]) continue; const q = a[0] + a[1] * 1e4 < b[0] + b[1] * 1e4 ? corta(...a, ...b) : corta(...b, ...a); (dentro[k] ? sale : entra).push(q); }
    for (let k = 0; k < sale.length; k++) sigue.set(clave(sale[k]), [sale[k], entra[sale.length > 1 ? (dentro[0] ? 1 - k : k) : 0]]);
  }
  const vueltas = [];
  while (sigue.size) { let [k] = sigue.keys(); const vuelta = []; while (sigue.has(k)) { const [a, b] = sigue.get(k); sigue.delete(k); vuelta.push([x0 + a[0] * PASO, y0 + a[1] * PASO]); k = clave(b); } if (vuelta.length > 8) vueltas.push(vuelta); }
  return vueltas.map(repartir);
};
// Puntos a la misma distancia: las curvas de la letra pasan por en medio de cada dos.
const repartir = v => { const l = v.map((a, i) => { const b = v[(i + 1) % v.length]; return Math.hypot(b[0] - a[0], b[1] - a[1]); }), total = l.reduce((a, b) => a + b, 0), n = Math.max(8, Math.round(total / 24)), s = []; let i = 0, va = 0; for (let k = 0; k < n; k++) { const q = total * k / n; while (va + l[i] < q) va += l[i++]; const a = v[i], b = v[(i + 1) % v.length], t = l[i] ? (q - va) / l[i] : 0; s.push([Math.round(a[0] + (b[0] - a[0]) * t), Math.round(a[1] + (b[1] - a[1]) * t)]); } return s.filter((q, k) => k === 0 || q[0] !== s[k - 1][0] || q[1] !== s[k - 1][1]); };

// ---------- El sitio de cada letra ----------
const FRANJA = 20, SUELO = -200, FRANJAS = 56, LEJOS = 170, AIRE = 104;
const perfil = vueltas => { const izq = Array(FRANJAS).fill(null), der = Array(FRANJAS).fill(null); for (const v of vueltas) v.forEach((a, i) => { const b = v[(i + 1) % v.length]; for (let k = 0; k <= 4; k++) { const x = a[0] + (b[0] - a[0]) * k / 4, y = a[1] + (b[1] - a[1]) * k / 4, f = Math.floor((y - SUELO) / FRANJA); if (f < 0 || f >= FRANJAS) return; izq[f] = Math.min(izq[f] ?? 1e9, x); der[f] = Math.max(der[f] ?? -1e9, x); } }); return { izq, der }; };
const franjas = alto => Array.from({ length: Math.round(alto / FRANJA) }, (_, i) => i + -SUELO / FRANJA), MINUS = franjas(520), MAYUS = franjas(700), media = l => l.reduce((a, b) => a + b, 0) / l.length;
const signos = Object.keys(L).sort((a, b) => a.codePointAt(0) - b.codePointAt(0)), letras = [];
for (const [i, c] of signos.entries()) {
  const vueltas = borde(L[c], i + 7), x = vueltas.flat().map(q => q[0]), x0 = Math.min(...x), x1 = Math.max(...x), p = perfil(vueltas), alta = !/[acemnorsuvwxzgpqyáéóúüñ.,:;…·]/.test(c), f = alta ? MAYUS : MINUS;
  const hueco = (lado, tope) => media(f.map(k => lado[k] === null ? 130 : Math.min(130, Math.abs(lado[k] - tope)))), aire = h => Math.round(Math.max(14, AIRE / 2 + 8 - h * .5));
  letras.push({ c, vueltas, x0, x1, p, alta, izq: aire(hueco(p.izq, x0)), der: aire(hueco(p.der, x1)) });
}
// Las cifras ocupan todas lo mismo: así un reloj no baila.
const cifras = letras.filter(l => /\d/.test(l.c)), ancha = Math.max(...cifras.map(l => l.x1 - l.x0)) + 58;
for (const l of cifras) { const sobra = ancha - (l.x1 - l.x0); l.izq = Math.round(sobra / 2); l.der = Math.round(sobra) - l.izq; }
for (const l of letras) { const dx = l.izq - l.x0; l.vueltas = l.vueltas.map(v => v.map(([x, y]) => [Math.round(x + dx), y])); l.ancho = Math.round(l.x1 - l.x0 + l.izq + l.der); l.p.izq = l.p.izq.map(x => x === null ? null : x + dx); l.p.der = l.p.der.map(x => x === null ? null : l.ancho - x - dx); }
// Las parejas que dejan hueco se arriman, y las que se tocan se apartan.
const parejas = [], esLetra = /[A-Za-zÁÉÍÓÚÜÑáéíóúüñ]/;
for (const [i, a] of letras.entries()) for (const [j, b] of letras.entries()) {
  if (!(esLetra.test(a.c) || esLetra.test(b.c)) || !/[A-Za-zÁÉÍÓÚÜÑáéíóúüñ.,:;…!?»)]/.test(b.c) || !/[A-Za-zÁÉÍÓÚÜÑáéíóúüñ¡¿«(]/.test(a.c)) continue;
  const f = a.alta && b.alta ? MAYUS : MINUS, h = f.map(k => Math.min(LEJOS, (a.p.der[k] ?? LEJOS) + (b.p.izq[k] ?? LEJOS))), junto = Math.min(...a.p.der.map((x, k) => (x ?? 1e3) + (b.p.izq[k] ?? 1e3)));
  const k = Math.round(Math.max(-120, Math.min(24, (AIRE + 8 - media(h)) * .75), 46 - junto)); if (Math.abs(k) > 9) parejas.push([i + 1, j + 1, Math.min(k, 40)]);
}

// ---------- El fichero ----------
const u16 = n => { const b = Buffer.alloc(2); b.writeUInt16BE(n & 0xffff); return b; }, u32 = n => { const b = Buffer.alloc(4); b.writeUInt32BE(n >>> 0); return b; }, palabras = (...n) => Buffer.concat(n.map(u16)), rellena = b => Buffer.concat([b, Buffer.alloc((4 - b.length % 4) % 4)]);
const glifo = vueltas => {
  if (!vueltas.length) return Buffer.alloc(0);
  const p = vueltas.flat(), xs = p.map(q => q[0]), ys = p.map(q => q[1]), marcas = [], dx = [], dy = []; let x = 0, y = 0, n = -1;
  for (const [a, b] of p) { const [i, j] = [a - x, b - y]; let m = 0; if (Math.abs(i) < 256) { m |= 2; if (i >= 0) m |= 16; dx.push(Buffer.from([Math.abs(i)])); } else dx.push(u16(i)); if (Math.abs(j) < 256) { m |= 4; if (j >= 0) m |= 32; dy.push(Buffer.from([Math.abs(j)])); } else dy.push(u16(j)); marcas.push(m); [x, y] = [a, b]; }
  return rellena(Buffer.concat([palabras(vueltas.length, Math.min(...xs), Math.min(...ys), Math.max(...xs), Math.max(...ys)), ...vueltas.map(v => u16(n += v.length)), u16(0), Buffer.from(marcas), ...dx, ...dy]));
};
const ESPACIO = 236, todas = [{ vueltas: [[[60, 0], [60, 700], [440, 700], [440, 0]]], ancho: 500, izq: 60 }, ...letras, { vueltas: [], ancho: ESPACIO, izq: 0, c: ' ' }, { vueltas: [], ancho: ESPACIO, izq: 0, c: '\u00a0' }];
const datos = todas.map(l => glifo(l.vueltas)), loca = []; let va = 0; for (const d of datos) { loca.push(u32(va)); va += d.length; } loca.push(u32(va));
const puntos = todas.map(l => l.vueltas.flat()), xs = puntos.flat().map(q => q[0]), ys = puntos.flat().map(q => q[1]), ALTURA = 940, FONDO = 250;
const claves = todas.map((l, i) => [l.c?.codePointAt(0), i]).filter(q => q[0]).sort((a, b) => a[0] - b[0]), tramos = []; for (const [c, i] of claves) { const t = tramos.at(-1); if (t && t[1] === c - 1 && t[3] === i - 1) { t[1] = c; t[3] = i; } else tramos.push([c, c, i, i]); } tramos.push([0xffff, 0xffff, 0, 0]);
const potencia = n => 2 ** Math.floor(Math.log2(n)), busca = (n, t) => [potencia(n) * t, Math.log2(potencia(n)), n * t - potencia(n) * t], nT = tramos.length;
const cmap4 = Buffer.concat([palabras(4, 16 + nT * 8, 0, nT * 2, ...busca(nT, 2)), ...tramos.map(t => u16(t[1])), u16(0), ...tramos.map(t => u16(t[0])), ...tramos.map(t => u16(t[0] === 0xffff ? 1 : t[2] - t[0])), ...tramos.map(() => u16(0))]);
const nombres = [[1, 'ScaryNight'], [2, 'Regular'], [3, 'ScaryNight 1.0'], [4, 'ScaryNight'], [5, 'Version 1.0'], [6, 'ScaryNight-Regular']].map(([k, t]) => [k, Buffer.from(t, 'utf16le').swap16()]); let en = 0;
const name = Buffer.concat([palabras(0, nombres.length, 6 + nombres.length * 12), ...nombres.map(([k, t]) => { const r = palabras(3, 1, 0x409, k, t.length, en); en += t.length; return r; }), ...nombres.map(q => q[1])]);
const os2 = Buffer.concat([palabras(4, Math.round(media(todas.map(l => l.ancho))), 800, 5, 0, 650, 600, 0, 75, 650, 600, 0, 350, 50, 300, 0), Buffer.from([2, 0, 8, 0, 0, 0, 0, 0, 0, 0]), u32(3), u32(0), u32(0), u32(0), Buffer.from('LOIA'), palabras(0x40, 32, 0x203a, ALTURA, -FONDO, 0, ALTURA + 60, FONDO + 40), u32(1), u32(0), palabras(520, 700, 0, 32, 2)]);
const tablas = {
  'OS/2': os2, cmap: Buffer.concat([palabras(0, 1, 3, 1), u32(12), cmap4]), glyf: Buffer.concat(datos),
  head: Buffer.concat([u32(0x10000), u32(0x10000), u32(0), u32(0x5f0f3cf5), palabras(3, 1000), Buffer.alloc(16), palabras(Math.min(...xs), Math.min(...ys), Math.max(...xs), Math.max(...ys), 0, 8, 2, 1, 0)]),
  hhea: Buffer.concat([u32(0x10000), palabras(ALTURA, -FONDO, 0, Math.max(...todas.map(l => l.ancho)), 0, 0, Math.max(...xs), 1, 0, 0, 0, 0, 0, 0, 0, todas.length)]), hmtx: Buffer.concat(todas.map((l, i) => palabras(l.ancho, puntos[i].length ? Math.min(...puntos[i].map(q => q[0])) : 0))),
  kern: Buffer.concat([palabras(0, 1, 0, 14 + parejas.length * 6, 1, parejas.length, ...busca(parejas.length, 6)), ...parejas.map(q => palabras(...q))]), loca: Buffer.concat(loca),
  maxp: Buffer.concat([u32(0x10000), palabras(todas.length, Math.max(...puntos.map(p => p.length)), Math.max(...todas.map(l => l.vueltas.length)), 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0)]), name, post: Buffer.concat([u32(0x30000), u32(0), palabras(-100, 60), u32(0), Buffer.alloc(16)]),
};
const suma = b => { let s = 0; for (let i = 0; i < b.length; i += 4) s = (s + b.readUInt32BE(i)) >>> 0; return s; }, claveT = Object.keys(tablas).sort(), n = claveT.length; let sitio = 12 + n * 16;
const indice = claveT.map(k => { const b = rellena(tablas[k]), r = Buffer.concat([Buffer.from(k), u32(suma(b)), u32(sitio), u32(tablas[k].length)]); sitio += b.length; return r; });
const ttf = Buffer.concat([u32(0x10000), palabras(n, ...busca(n, 16)), ...indice, ...claveT.map(k => rellena(tablas[k]))]), head = indice[claveT.indexOf('head')].readUInt32BE(8); ttf.writeUInt32BE((0xb1b0afba - suma(ttf)) >>> 0, head + 8);
fs.writeFileSync(SALIDA, ttf); console.log(`${path.basename(SALIDA)}: ${letras.length} signos, ${parejas.length} parejas, ${Math.round(ttf.length / 1024)} KB`);
