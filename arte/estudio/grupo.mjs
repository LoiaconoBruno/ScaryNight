// node grupo.mjs borrador|final|movil → foto de grupo en el vestíbulo
import fs from 'node:fs'; import { fileURLToPath } from 'node:url';
const D = fileURLToPath(new URL('./', import.meta.url)), M = D + 'mallas/';
const modo = process.argv[2] || 'borrador';
const fig = (n, x, y, z, g = 0, e = 1, o = {}) => ({ glb: M + n + '.malla', pos: [x, y, z], giro: [0, g, 0], escala: e, ...o });
export const modelos = [
  { glb: M + 'vestibulo.malla', pos: [0, 0, 0], borde: .05 },
  // los vivos, delante
  fig('tecnico', -2.2, 0, 1.85, 16), fig('repartidor', -.95, 0, 2.35, 12), fig('influencer', .42, 0, 2.55, -6), fig('abuela', 1.86, 0, 2.45, -16),
  fig('pato', -.3, 0, 3.25, 24), fig('pizza', 1.0, 0, 3.35, -24, .8),
  // los de la casa, detrás
  fig('paquito', -3.95, 0, -.1, 26, 1.06), fig('evaristo', -1.5, .5, .2, 10), fig('bruja', 2.62, 0, .1, -16), fig('colmillo', 4.2, 0, .1, -20),
  fig('trasto', -1.42, 1.92, -2.0, 12, .84), fig('abelardo', -3.0, 1.95, -2.42, 6, .98), fig('condesa', 0, 1.71, -4.75, 0, 1.08),
  fig('pato', 4.28, 2.17, -2.5, -24, 1.05),
];
const luces = [
  { tipo: 'foco', pos: [-2.6, 3.4, 9.2], mira: [-.1, .9, 1.9], color: '#ffc78a', e: 9.5, alcance: 16, angulo: 26, caida: .7, borde: .9, sombra: true, blando: .22, humo: .25 },
  { tipo: 'foco', pos: [4.6, 2.6, 7.8], mira: [.8, 1.0, 1.8], color: '#ff9e6b', e: 2.6, alcance: 14, angulo: 28, caida: .8, borde: 1.0, humo: .1 },
  { tipo: 'foco', pos: [.9, 5.0, -6.05], mira: [-.1, .3, 1.6], color: '#a2ecc9', e: 11, alcance: 16, angulo: 34, caida: .6, borde: .8, sombra: true, blando: .3, humo: 1.3, brillo: .6 },
  { tipo: 'sol', pos: [5, 4.4, -4], mira: [0, 1, 0], color: '#8d74ff', e: .75, humo: 0 },
  { tipo: 'sol', pos: [-5, 3.4, -3], mira: [0, 1, 0], color: '#58d6c0', e: .5, humo: 0 },
  { tipo: 'punto', pos: [0, 4.2, -4.0], color: '#6af0b8', e: 2.2, alcance: 3.4, humo: .8 },
  { tipo: 'punto', pos: [-2.35, 2.75, -2.0], color: '#5be6ae', e: 1.7, alcance: 2.6, humo: .6 }, { tipo: 'punto', pos: [2.35, 2.75, -2.0], color: '#5be6ae', e: 1.7, alcance: 2.6, humo: .6 },
  { tipo: 'punto', pos: [-4.7, 2.75, -2.0], color: '#5be6ae', e: 1.7, alcance: 2.6, humo: .6 }, { tipo: 'punto', pos: [3.35, 2.75, -2.0], color: '#5be6ae', e: 1.7, alcance: 2.6, humo: .6 },
  { tipo: 'punto', pos: [-2.6, 2.3, 1.0], color: '#8f8bff', e: 1.6, alcance: 4.2, humo: 0 }, { tipo: 'punto', pos: [2.9, 2.4, 1.1], color: '#8f8bff', e: 1.8, alcance: 4.2, humo: 0 },
];
const planos = [
  { material: 'piso.txt', tam: [30, 24], pos: [0, 0, 2], giro: [-90, 0, 0] },
  { material: 'pared.txt', tam: [18, 9], pos: [0, 4.5, -2.6], valores: { arco: 1.0 } },
  { material: 'pared.txt', tam: [18, 9], pos: [0, 4.5, -6.27], valores: { arco: 0.0 } },
];
const base = { luces, planos, modelos, fondo: '#0d0a1f', ambiente: '#8468cc', ambiente_e: .36, saturacion: 1.16, contraste: 1.06, exposicion: 1.0, glow: true, glow_i: .32, volumen: [.0095, '#b7c4ff'], reflejos: true };
const tomas = {
  borrador: [{ tam: [1200, 600], salida: D + 'grupo_b.png', cuadros: 16, camara: { pos: [0, 1.5, 10.6], mira: [0, 1.62, 0], fov: 26 } }],
  final: [{ tam: [2400, 1200], salida: D + 'grupo.png', cuadros: 16, camara: { pos: [0, 1.5, 10.6], mira: [0, 1.62, 0], fov: 26 } }],
  movil: [{ tam: [1280, 1600], salida: D + 'grupo_m.png', cuadros: 16, camara: { pos: [0, 1.75, 11.4], mira: [0, 1.95, 0], fov: 39 } }],
};
if (!import.meta.url.endsWith('?solo')) {
const fotos = modo.split(',').flatMap(m => tomas[m]).map(t => ({ ...base, ...t }));
fs.rmSync(D + 'hecho.txt', { force: true });
fs.writeFileSync(D + 'tmp.json', JSON.stringify(fotos)); fs.renameSync(D + 'tmp.json', D + 'trabajo.json');
const t0 = Date.now(); while (!fs.existsSync(D + 'hecho.txt') && Date.now() - t0 < 240000) await new Promise(r => setTimeout(r, 200));
await new Promise(r => setTimeout(r, 80)); console.log(fs.existsSync(D + 'hecho.txt') ? fs.readFileSync(D + 'hecho.txt', 'utf8').trim() : 'TIEMPO AGOTADO');
}
