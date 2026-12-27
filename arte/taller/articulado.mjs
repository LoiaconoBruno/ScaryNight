// Huesos para las figuras que se mueven dentro del juego.
// Cada pieza puede llevar una marca h: el nombre de un hueso, o una función (x,y,z) → [[hueso, peso], ...].
// Las que no llevan marca se reparten por su altura: cabeza, torso, cadera y piernas.
import { P, u, su, en, esf, cap, mano, orienta, cruz, mez, paso, G } from './formas.mjs';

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

// ---------- Las manos se cierran ----------
// Una mano abierta con cuatro huesos: la muñeca, el nudillo, la mitad de los dedos y el pulgar.
const PALMA = s => [-s * .35, 0, 1], TAM = 1.05;
// Un punto del brazo, a t metros del hombro.
export const enBrazo = (o, s, t) => [s * (o.hombro[0] + Math.sin(ABRE) * t), o.hombro[1] - Math.cos(ABRE) * t, o.hombro[2]];
const muñeca = (o, s) => enBrazo(o, s, (o.lu ?? .24) + (o.lf ?? .2) + .012);
// De un punto de la mano (dedos hacia +Y, palma hacia +Z) a su sitio en la figura.
const enMano = (o, s, [x, y, z]) => {
  const d = [s * Math.sin(ABRE), -Math.cos(ABRE), 0], X = cruz(d, PALMA(s)), l = Math.hypot(...X), a = X.map(v => v / l), b = cruz(a, d), t = o.tam ?? TAM, m = muñeca(o, s);
  return m.map((v, i) => v + (a[i] * x + d[i] * y + b[i] * z) * t);
};
const huesosDeBrazo = (o, s) => { const l = s > 0 ? 'I' : 'D'; return [
  ['brazo' + l, ['torso', [s * o.hombro[0], o.hombro[1], o.hombro[2]]]], ['antebrazo' + l, ['brazo' + l, codo(o, s)]], ['mano' + l, ['antebrazo' + l, muñeca(o, s)]],
  ['dedos' + l, ['mano' + l, enMano(o, s, [0, .088, 0])]], ['puntas' + l, ['dedos' + l, enMano(o, s, [0, .134, .002])]], ['pulgar' + l, ['mano' + l, enMano(o, s, [-s * .04, .04, .006])]]]; };
// Cuánto tira cada hueso de un punto de la mano. lado: por dónde sale el pulgar.
const repartirMano = (l, lado, tam) => {
  const lejos = (x, y, a, b) => { const e = [b[0] - a[0], b[1] - a[1]], t = Math.max(0, Math.min(1, ((x - a[0]) * e[0] + (y - a[1]) * e[1]) / (e[0] ** 2 + e[1] ** 2))); return [Math.hypot(x - a[0] - e[0] * t, y - a[1] - e[1] * t), t]; };
  return (x, y) => {
    x /= tam; y /= tam;
    if (y < .024) return mezcla('antebrazo' + l, 'mano' + l, paso(-.03, .024, y));
    const [dp, t] = lejos(x, y, [.036 * lado, .035], [.098 * lado, .092]), [dd] = lejos(x, y, [.036 * lado, .085], [.05 * lado, .178]), p = paso(.12, .5, t) * paso(-.004, .012, dd - dp + .004), f = paso(.074, .104, y), g = paso(.12, .148, y);
    return [['pulgar' + l, p], ['mano' + l, (1 - p) * (1 - f)], ['dedos' + l, (1 - p) * f * (1 - g)], ['puntas' + l, (1 - p) * f * g]].filter(([, w]) => w > .004);
  };
};

// Dos brazos vacíos y abiertos, con codo. corta: hasta dónde llega la manga (1 = muñeca).
export function brazos(o) {
  const { hombro: [x, y, z], lu = .24, lf = .2, r = [.078, .068, .06], piel, manga, corta = 1, puño = null, tam = TAM, bolas = 0, rp = .042 } = o, A = [];
  for (const s of [1, -1]) {
    const d = [s * Math.sin(ABRE), -Math.cos(ABRE), 0], S = [s * x, y, z], pt = t => [S[0] + d[0] * t, S[1] + d[1] * t, z], L = lu + lf, l = s > 0 ? 'I' : 'D';
    const h = (a, b) => mezcla('brazo' + l, 'antebrazo' + l, paso(lu - .05, lu + .05, (a - S[0]) * d[0] + (b - S[1]) * d[1]));
    const m = corta * L;
    if (bolas) A.push(P(su(.018, ...Array.from({ length: bolas }, (_, i) => en(...pt(m * (i + .3) / bolas), esf(mez(r[0], r[2], i / (bolas - 1)))))), manga, .016));
    else A.push(P(su(.02, cap(pt(-.02), pt(Math.min(lu, m)), r[0], r[1]), cap(pt(Math.min(lu, m)), pt(m), r[1], r[2])), manga, .017));
    if (puño) A.push(P(cap(pt(m - .022), pt(m + .008), r[2] + .01), puño, .015));
    // La muñeca y la mano, de una pieza.
    const enLaMano = f => orienta(pt(L + .012), d, PALMA(s), f), suya = enLaMano(repartirMano(l, -s, tam)), sale = corta < 1 ? m : L;
    A.push({ ...P(su(.02, cap(pt(sale - .03), pt(L + .02), rp * (corta < 1 ? 1.12 : 1), rp * .94), enLaMano(mano('abierta', -s, tam))), piel, .0088), h: (a, b, c) => ((a - S[0]) * d[0] + (b - S[1]) * d[1] > L - .02 ? suya(a, b, c) : h(a, b)) });
    // Lo que hoy tapa un brazo queda a la vista en cuanto se levanta: ni recorta ni se recorta.
    for (const q of A) { q.h ??= h; q.suelto ??= 'brazo' + l; }
  }
  return A;
}

// Lista de huesos de un cuerpo con piernas: nombre → [padre, posición]
export const cuerpo = ({ cuello, cintura, ingle, rodilla = null, pierna = .12, brazo }) => ({
  cadera: [null, [0, ingle + .04, 0]], torso: ['cadera', [0, cintura, 0]], cabeza: ['torso', [0, cuello, 0]],
  ...Object.fromEntries(['I', 'D'].flatMap((l, i) => { const s = i ? -1 : 1; return [
    ...huesosDeBrazo(brazo, s),
    ['pierna' + l, ['cadera', [s * pierna, ingle, 0]]], ...(rodilla === null ? [] : [['pantorrilla' + l, ['pierna' + l, [s * pierna, rodilla, 0]]]])]; })),
});

// Figuras sin piernas (fantasmas, faldas, cuadros): base, torso y cabeza.
export const busto = ({ cuello, cintura, juego = .05 }) => (x, y) => (y > cuello - juego
  ? mezcla('torso', 'cabeza', paso(cuello - juego, cuello + juego, y)) : mezcla('cadera', 'torso', paso(cintura - .12, cintura + .12, y)));
export const tronco = ({ cuello, cintura, z = 0 }, mas = {}) => ({ cadera: [null, [0, 0, 0]], torso: ['cadera', [0, cintura, 0]], cabeza: ['torso', [0, cuello, z]], ...mas });
export const dosBrazos = o => Object.fromEntries([1, -1].flatMap(s => huesosDeBrazo(o, s)));
export const porLado = x => [[x < 0 ? 'brazoD' : 'brazoI', 1]];
