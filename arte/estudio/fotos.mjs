// node fotos.mjs hoja nombre [altura] → ficha con frente, 3/4, perfil y espalda en una sola imagen
import fs from 'node:fs'; import { fileURLToPath } from 'node:url';
const D = fileURLToPath(new URL('./', import.meta.url)), M = D + 'mallas/';
const [modo, ...n] = process.argv.slice(2);
export const LUZ = [{ tipo: 'sol', pos: [-2.2, 3.4, 3.6], mira: [0, 0, 0], color: '#ffeed6', e: 1.25, sombra: true, blando: 4 }, { tipo: 'sol', pos: [3, 2.2, -2.6], mira: [0, .4, 0], color: '#b7a2ff', e: .9 }, { tipo: 'sol', pos: [-3, 1, -2.4], mira: [0, .6, 0], color: '#8ff0c4', e: .4 }], BASE = { glow: false, ambiente: '#a99fc0', ambiente_e: .62, saturacion: 1.12 };
const fotos = [];
// node fotos.mjs hoja:nombre:alto cara:nombre:y:distancia[:x] ...
for (const t of [modo, ...n]) {
  const [q, m, a, b, c] = t.split(':');
  if (q === 'hoja') { const h = +(a || 1.9); fotos.push({ tam: [1400, 640], salida: D + m + '_hoja.png', ...BASE, fondo: '#6d5b92', suelo: '#6d5b92', luces: LUZ, modelos: [[-1.95, 0], [-.6, 32], [.8, 90], [2.1, 180]].map(([x, g]) => ({ glb: M + m + '.malla', pos: [x * h / 1.9, 0, 0], giro: [0, g, 0] })), camara: { pos: [0, h * .62, h * 4.4], mira: [0, h * .5, 0], fov: 17.5 } }); }
  if (q === 'cara') { const y = +(a || 1.5), d = +(b || 1); fotos.push({ tam: [1200, 620], salida: D + m + '_cara.png', ...BASE, fondo: '#6d5b92', luces: LUZ, modelos: [[-.5, 0], [.5, 38]].map(([x, g]) => ({ glb: M + m + '.malla', pos: [x * d + +(c || 0), 0, 0], giro: [0, g, 0] })), camara: { pos: [0, y + .1 * d, 4.4 * d], mira: [0, y, 0], fov: 13.5 } }); }
}
fs.rmSync(D + 'hecho.txt', { force: true });
fs.writeFileSync(D + 'tmp.json', JSON.stringify(fotos)); fs.renameSync(D + 'tmp.json', D + 'trabajo.json');
const t0 = Date.now(); while (!fs.existsSync(D + 'hecho.txt') && Date.now() - t0 < 170000) await new Promise(r => setTimeout(r, 120));
await new Promise(r => setTimeout(r, 60)); console.log(fs.existsSync(D + 'hecho.txt') ? fs.readFileSync(D + 'hecho.txt', 'utf8').trim() : 'TIEMPO AGOTADO: mira estudio.log');
