// node retratos.mjs lote...   (retratos1 retratos2 filas pasos cambios) → imágenes de la página
import fs from 'node:fs'; import { fileURLToPath } from 'node:url';
const D = fileURLToPath(new URL('./', import.meta.url)), M = D + 'mallas/', S = D + 'web/';
fs.mkdirSync(S, { recursive: true });
const html = fs.readFileSync(D + '../diario/index.html', 'utf8'), A = {};
for (const m of html.matchAll(/data-id="([\w-]+)"[^>]*? data-vista="([^"]+)"[\s\S]*?<img src="img\/[\w-]+\.webp" width="(\d+)" height="(\d+)"/g)) A[m[1]] = { v: m[2].split(',').map(Number), w: +m[3], h: +m[4] };
const LUZ = [{ tipo: 'sol', pos: [-2.2, 3.4, 3.6], mira: [0, 0, 0], color: '#ffeed6', e: 1.25, sombra: true, blando: 4 }, { tipo: 'sol', pos: [3, 2.2, -2.6], mira: [0, .4, 0], color: '#b7a2ff', e: .9 }, { tipo: 'sol', pos: [-3, 1, -2.4], mira: [0, .6, 0], color: '#8ff0c4', e: .4 }];
const BASE = { glow: false, ambiente: '#a99fc0', ambiente_e: .66, saturacion: 1.14, luces: LUZ, transparente: true, cuadros: 10 };
const cam = ([cx, cy, H], fov = 16) => ({ pos: [cx, cy + .1 * H, H / 2 / Math.tan(fov * Math.PI / 360)], mira: [cx, cy, 0], fov });
const CAMPO = { condesa: '#241433', pato: '#241433', repartidor: '#5d4180', influencer: '#5d4180', abuela: '#5d4180', tecnico: '#5d4180' };
const uno = (n, sal, o = {}, mo = {}) => { const a = A[n.replace('-v1', '')]; return { campo: CAMPO[n] || '#a9c4a8', tam: [a.w, a.h], salida: S + sal + '.png', ...BASE, modelos: [{ glb: M + n + '.malla', pos: [0, 0, 0], giro: [0, a.v[3], 0], ...mo }], camara: cam(a.v), ...o }; };
const fila = (ns, paso, H, px, sal, sil) => {
  const W = ns.length * paso, d = H / 2 / Math.tan(3.5 * Math.PI / 180), cy = H / 2 - .02;
  return { tam: [Math.round(W * px), Math.round(H * px)], salida: S + sal + '.png', ...BASE, modelos: ns.map((n, i) => { const x = (i - (ns.length - 1) / 2) * paso; return { glb: M + n + '.malla', pos: [x - A[n].v[0], 0, 0], giro: [0, A[n].v[3] * .6 - Math.atan(x / d) * 57.3, 0], ...(sil ? { silueta: sil } : {}) }; }), ...(sil ? { taa: false, cuadros: 3, luces: [], ssao: false } : {}), camara: { pos: [0, cy + .02 * d, d], mira: [0, cy, 0], fov: 7 }, campo: '#33204a' };
};
const vivos = ['repartidor', 'influencer', 'abuela', 'tecnico'], casa = ['abelardo', 'trasto', 'bruja', 'evaristo', 'colmillo', 'paquito', 'condesa'], NEGRO = '#150720';
const paso = (sal, mo, o = {}) => uno('bruja', sal, { tam: [800, 1000], camara: cam([.02, 1.19, 2.86]), campo: '#5d4180', ...o }, mo);
const est = (n, sal, y, d, x = 0, g = 12) => ({ tam: [900, 900], salida: S + sal + '.png', ...BASE, transparente: false, fondo: '#6d5b92', suelo: '#6d5b92', modelos: [{ glb: M + n + '.malla', pos: [x, 0, 0], giro: [0, g, 0] }], camara: { pos: [0, y + .12 * d, 5.2 * d], mira: [0, y, 0], fov: 16 } });
const { modelos: grupo } = await import('./grupo.mjs?solo').catch(() => ({ modelos: [] }));
const noche = { tam: [800, 1000], salida: S + 'paso-noche.png', cuadros: 14, fondo: '#07040f', ambiente: '#6a55b8', ambiente_e: .16, saturacion: 1.14, contraste: 1.06, exposicion: 1.0, glow: true, glow_i: .3, volumen: [.012, '#b7c4ff'], reflejos: true,
  planos: [{ material: 'piso.txt', tam: [30, 24], pos: [0, 0, 2], giro: [-90, 0, 0] }, { material: 'pared.txt', tam: [18, 9], pos: [0, 4.5, -2.6], valores: { arco: 1.0 } }, { material: 'pared.txt', tam: [18, 9], pos: [0, 4.5, -6.27], valores: { arco: 0.0 } }],
  modelos: [{ glb: M + 'vestibulo.malla', pos: [0, 0, 0], borde: .05 }, { glb: M + 'bruja.malla', pos: [.35, 0, 1.4], giro: [0, -4, 0] }],
  luces: [{ tipo: 'foco', pos: [1.1, 2.0, 9.4], mira: [.4, 1.5, 1.4], color: '#ffd9a0', e: 15, alcance: 15, angulo: 9.5, caida: .6, borde: .7, sombra: true, blando: .12, humo: .8 }, { tipo: 'foco', pos: [.9, 5.0, -6.05], mira: [-.1, .3, 1.6], color: '#a2ecc9', e: 6.5, alcance: 16, angulo: 34, caida: .6, borde: .8, sombra: true, blando: .3, humo: 1.2, brillo: .6 }, { tipo: 'sol', pos: [5, 4.4, -4], mira: [0, 1, 0], color: '#8d74ff', e: .5, humo: 0 }, { tipo: 'punto', pos: [-2.35, 2.75, -2.0], color: '#5be6ae', e: 1.7, alcance: 2.6, humo: .6 }, { tipo: 'punto', pos: [2.35, 2.75, -2.0], color: '#5be6ae', e: 1.7, alcance: 2.6, humo: .6 }],
  camara: { pos: [.3, 1.5, 9.8], mira: [.3, 1.42, 0], fov: 21.5 } };
const L = {
  retratos1: () => [...vivos, 'pato', 'abelardo'].map(n => uno(n, n)),
  retratos2: () => ['trasto', 'bruja', 'evaristo', 'colmillo', 'paquito', 'condesa'].map(n => uno(n, n)),
  filas: () => [fila(casa, 1.95, 2.95, 200, 'casa-color'), fila(casa, 1.95, 2.95, 200, 'casa-negro', NEGRO), fila(vivos, 1.9, 2.6, 200, 'vivos-color'), fila(vivos, 1.9, 2.6, 200, 'vivos-negro', NEGRO)],
  pasos: () => [paso('paso-silueta', { silueta: NEGRO }, { taa: false, cuadros: 3, luces: [], ssao: false }), paso('paso-forma', { arcilla: '#b9adc9' }), paso('paso-color', {}), noche],
  cambios: () => [est('trasto-v1', 'antes-trasto', 1.42, .82), est('trasto', 'ahora-trasto', 1.42, .82), est('paquito-v1', 'antes-paquito', 1.14, 1.02), est('paquito', 'ahora-paquito', 1.14, 1.02)],
};
for (const lote of process.argv.slice(2)) {
  const pedidas = lote.startsWith('=') ? Object.values(L).flatMap(f => f()).filter(f => lote.slice(1).split(',').some(n => f.salida.endsWith('/' + n + '.png'))) : L[lote]();
  // cada foto recortada se hace dos veces: en color sobre el tono de su sección, y en silueta blanca como máscara
  const fotos = pedidas.flatMap(f => f.transparente ? [{ ...f, transparente: false, fondo: f.campo || '#5d4180', salida: f.salida.replace('.png', '.k.png') }, { ...f, transparente: false, fondo: '#000000', ssao: false, taa: false, cuadros: 3, luces: [], saturacion: 1, contraste: 1, modelos: f.modelos.map(m => ({ ...m, silueta: '#ffffff', arcilla: '' })), salida: f.salida.replace('.png', '.w.png') }] : [f]);
  fs.rmSync(D + 'hecho.txt', { force: true }); fs.writeFileSync(D + 'tmp.json', JSON.stringify(fotos)); fs.renameSync(D + 'tmp.json', D + 'trabajo.json');
  const t0 = Date.now(); while (!fs.existsSync(D + 'hecho.txt') && Date.now() - t0 < 400000) await new Promise(r => setTimeout(r, 200));
  await new Promise(r => setTimeout(r, 80)); console.log(lote, fs.existsSync(D + 'hecho.txt') ? '\n' + fs.readFileSync(D + 'hecho.txt', 'utf8').trim() : 'TIEMPO AGOTADO');
}
