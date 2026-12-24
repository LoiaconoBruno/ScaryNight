// Huesos para las figuras que se mueven dentro del juego.
// Cada pieza puede llevar una marca h: el nombre de un hueso, o una función (x,y,z) → [[hueso, peso], ...].
// Las que no llevan marca se reparten por su altura: cabeza, torso, cadera y piernas.
import { P, u, su, en, esf, cap, mano, orienta, mez, paso, G } from './formas.mjs';

export const hueso = (h, ...partes) => partes.flat(9).map(q => ({ ...q, h }));

const mezcla = (a, b, t) => (t <= 0 ? [[a, 1]] : t >= 1 ? [[b, 1]] : [[a, 1 - t], [b, t]]);

// Reparto de un cuerpo con dos piernas. Alturas en metros; sin rodilla, la pierna es de una pieza.
export function repartir({ cuello, cintura, ingle, rodilla = null, juego = .035 }) {
  return (x, y) => {
    if (y > cuello - juego) return mezcla('torso', 'cabeza', paso(cuello - juego, cuello + juego, y));
    if (y > cintura - .06) return mezcla('cadera', 'torso', paso(cintura - .06, cintura + .06, y));
    if (y > ingle) return [['cadera', 1]];
    const l = x >= 0 ? 'I' : 'D';
    if (y > ingle - .12) return mezcla('cadera', 'pierna' + l, 1 - paso(ingle - .12, ingle, y));
    if (rodilla === null) return [['pierna' + l, 1]];
    return mezcla('pierna' + l, 'pantorrilla' + l, 1 - paso(rodilla - .06, rodilla + .06, y));
  };
}

const ABRE = 35 * G; // los brazos descansan abiertos para que quepan los giros
export const codo = ({ hombro: [x, y, z], lu = .24 }, s) => [s * (x + Math.sin(ABRE) * lu), y - Math.cos(ABRE) * lu, z];

// Dos brazos vacíos y abiertos, con codo. corta: hasta dónde llega la manga (1 = muñeca).
export function brazos(o) {
  const { hombro: [x, y, z], lu = .24, lf = .2, r = [.078, .068, .06], piel, manga, corta = 1, puño = null, tam = 1.05, bolas = 0, rp = .042 } = o, A = [];
  for (const s of [1, -1]) {
    const d = [s * Math.sin(ABRE), -Math.cos(ABRE), 0], S = [s * x, y, z], pt = t => [S[0] + d[0] * t, S[1] + d[1] * t, z], L = lu + lf, l = s > 0 ? 'I' : 'D';
    const h = (a, b) => { const t = (a - S[0]) * d[0] + (b - S[1]) * d[1]; return mezcla('brazo' + l, 'antebrazo' + l, paso(lu - .05, lu + .05, t)); };
    const m = corta * L;
    if (bolas) A.push(P(su(.018, ...Array.from({ length: bolas }, (_, i) => en(...pt(m * (i + .3) / bolas), esf(mez(r[0], r[2], i / (bolas - 1)))))), manga, .016));
    else A.push(P(su(.02, cap(pt(-.02), pt(Math.min(lu, m)), r[0], r[1]), cap(pt(Math.min(lu, m)), pt(m), r[1], r[2])), manga, .017));
    if (corta < 1) A.push(P(cap(pt(m - .03), pt(L + .02), rp * 1.12, rp), piel, .013)); else A.push(P(cap(pt(L - .03), pt(L + .02), rp, rp), piel, .013));
    if (puño) A.push(P(cap(pt(m - .022), pt(m + .008), r[2] + .01), puño, .015));
    A.push(P(orienta(pt(L + .012), d, [-s * .35, 0, 1], mano('abierta', -s, tam)), piel, .0115));
    for (const q of A) q.h ??= h;
  }
  return A;
}

// Lista de huesos de un cuerpo con piernas: nombre → [padre, posición]
export const cuerpo = ({ cuello, cintura, ingle, rodilla = null, pierna = .12, brazo }) => ({
  cadera: [null, [0, ingle + .04, 0]], torso: ['cadera', [0, cintura, 0]], cabeza: ['torso', [0, cuello, 0]],
  ...Object.fromEntries(['I', 'D'].flatMap((l, i) => { const s = i ? -1 : 1, b = brazo.hombro; return [
    ['brazo' + l, ['torso', [s * b[0], b[1], b[2]]]], ['antebrazo' + l, ['brazo' + l, codo(brazo, s)]],
    ['pierna' + l, ['cadera', [s * pierna, ingle, 0]]], ...(rodilla === null ? [] : [['pantorrilla' + l, ['pierna' + l, [s * pierna, rodilla, 0]]]])]; })),
});

// Figuras sin piernas (fantasmas, faldas, cuadros): base, torso y cabeza.
export const busto = ({ cuello, cintura, juego = .05 }) => (x, y) => (y > cuello - juego
  ? mezcla('torso', 'cabeza', paso(cuello - juego, cuello + juego, y)) : mezcla('cadera', 'torso', paso(cintura - .12, cintura + .12, y)));
export const tronco = ({ cuello, cintura, z = 0 }, mas = {}) => ({ cadera: [null, [0, 0, 0]], torso: ['cadera', [0, cintura, 0]], cabeza: ['torso', [0, cuello, z]], ...mas });
export const dosBrazos = o => Object.fromEntries([['I', 1], ['D', -1]].flatMap(([l, s]) => [['brazo' + l, ['torso', [s * o.hombro[0], o.hombro[1], o.hombro[2]]]], ['antebrazo' + l, ['brazo' + l, codo(o, s)]]]));
export const porLado = x => [[x < 0 ? 'brazoD' : 'brazoI', 1]];
