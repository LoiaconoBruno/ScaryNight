// Las músicas del juego. Cada una es una función que devuelve su onda; melodías y arreglos son originales.
import { Pieza, acaba, acordeon, arco, bajo, bombo, cajita, caja, campana, castanuela, celesta, cencerro, charles, clarinete, clavecin, cuerdas, entre, escobilla, fagot, flauta, grave, guiro, guitarra, hz, leer, madera, maraca, marimba, metal, organo, palitos, palmas, pandereta, piano, pizz, plato, redoble, rueda, siembra, sordina, soplo, timbal, tom, trombon, trompeta, tuba, tubos, vibrafono, violin, voces, xilo, azar } from './orquesta.mjs';
import { coro, garganta, letra } from './voces.mjs';

const lista = (n, f) => Array.from({ length: n }, (_, i) => f(i));
const acomp = (notas, t, d, v = 1) => ({ t, d, m: notas, v });

// El motivo de la casa: tres notas iguales que caen, como una risa que no llega. Do menos alegre imposible.
const MOTIVO = 'E5:.5 E5:.5 E5:1 C5:1 | A4:2 -:1 | D5:.5 D5:.5 D5:1 B4:1 | G#4:2 -:1 | C5:.5 C5:.5 C5:1 E5:1 | A5:1.5 G5:.5 F5:1 | E5:1 F5:.5 E5:.5 D#5:1 | E5:2 -:1 | G5:.5 G5:.5 G5:1 E5:1 | F5:2 D5:1 | F5:.5 F5:.5 F5:1 D5:1 | E5:2 C5:1 | A5:1 G5:.5 F5:.5 D5:1 | D#5:1 F#5:.5 E5:.5 B4:1 | G#4:1 B4:1 D5:1 | A4:2 -:1';
const RUEDA = 'Am Am E7 E7 Am F E7 E7 A7 Dm G7 C F B7 E7 Am';
const LAMENTO = 'D5:2 E5:1 | F5:3 | E5:2 D5:1 | C5:3 | B4:2 C5:1 | D5:3 | C5:1 B4:1 A4:1 | E5:3 | F5:2 G5:1 | A5:3 | G5:2 F5:1 | E5:3 | D#5:2 E5:1 | F#5:3 | E5:1 D5:1 B4:1 | G#4:2 -:1';
const RUEDA_L = 'Dm Dm Am Am E7 E7 Am Am Dm Dm Am Am B7 B7 E7 E7';

// Chun-ta-ta: bajo en el primer tiempo y acorde en los otros dos.
const vals = (p, texto, desde, { bajos = tuba, tapas = pizz, vb = .34, vt = .3, centro = 62, sube = 0 } = {}) => {
  const r = rueda(texto, 3);
  p.toca(bajos, r.map((a, i) => acomp([grave((a.raiz + (i % 2 && i && r[i - 1].raiz === a.raiz ? 7 : 0)) % 12, 40)], a.t, .85)), { vol: vb, desde, sube, eco: .1 });
  p.toca(tapas, r.flatMap(a => [1, 2].map(b => acomp(voces(a, centro), a.t + b, .32, b === 1 ? 1 : .85))), { vol: vt, desde, sube });
};

export const tema = () => {
  siembra(11); const p = new Pieza(152, 156);
  vals(p, 'Am Am E7 Am', 0); vals(p, RUEDA, 12); vals(p, RUEDA_L, 60, { tapas: arco, vt: .16 }); vals(p, RUEDA, 108, { tapas: pizz });
  p.toca(celesta, MOTIVO, { vol: .34, desde: 12, eco: .4 }).toca(pizz, MOTIVO, { vol: .22, desde: 12, sube: -12 });
  p.canta(LAMENTO, { vol: .17, desde: 60, eco: .5 }).toca(cuerdas, rueda(RUEDA_L, 3).map(a => acomp(voces(a, 58), a.t, 3)), { vol: .1, desde: 60, eco: .5 });
  p.toca(clarinete, MOTIVO, { vol: .24, desde: 108, sube: -12, liga: .8 }).toca(celesta, 'E6:.5 D#6:.5 E6:2 -:9 D6:.5 C#6:.5 D6:2 -:9 G6:.5 F#6:.5 G6:2 -:9 A6:.5 G#6:.5 A6:2 -:9', { vol: .16, desde: 111, eco: .5 });
  p.golpes(madera, lista(52, i => i * 3), { vol: .1 }).golpes(escobilla, lista(104, i => Math.floor(i / 2) * 3 + 1 + i % 2), { vol: .07 }).golpes(() => timbal(hz(45)), [9, 57, 105, 153], { vol: .3 });
  p.golpes(() => plato(1.8), [60, 108], { vol: .06, eco: .3 });
  return p.fin({ rms: .115 });
};

// Lección de modales: un minué tieso, de clave, con un reloj que no perdona.
export const vestibulo = () => {
  siembra(12); const p = new Pieza(124, 96), B = 'A4:1 C5:.5 B4:.5 A4:1 | F5:2 E5:1 | D5:1 F5:.5 E5:.5 D5:1 | B4:2 G#4:1 | C5:1 E5:.5 D5:.5 C5:1 | A5:2 G5:1 | F5:.5 E5:.5 D5:.5 C5:.5 B4:1 | C5:2 -:1 | C5:.5 D5:.5 E5:1 C5:1 | F5:2 D5:1 | B4:.5 C5:.5 D5:1 B4:1 | E5:2 C5:1 | A5:.5 G5:.5 F5:.5 E5:.5 D5:1 | C5:1 B4:.5 A4:.5 B4:1 | G#4:.5 A4:.5 B4:1 E4:1 | A4:2 -:1', RB = 'Am F Dm E7 Am F G7 C C Dm G7 C F E7 E7 Am';
  for (const [mel, r, d] of [[MOTIVO, RUEDA, 0], [B, RB, 48]]) {
    p.toca(clavecin, mel, { vol: .3, desde: d, liga: .85 });
    p.toca(clavecin, rueda(r, 3).flatMap(a => [acomp([grave(a.raiz, 45)], a.t, 1), acomp([voces(a, 57)[1]], a.t + 1, .8), acomp([voces(a, 57)[2]], a.t + 2, .8)]), { vol: .22, desde: d });
  }
  p.toca(tubos, rueda(RUEDA, 3).map(a => acomp([grave(a.raiz, 40)], a.t, 2.9)), { vol: .08, eco: .4 }).toca(flauta, B, { vol: .1, desde: 48, eco: .4 });
  p.golpes(() => madera(760), lista(48, i => i * 2), { vol: .16 }).golpes(() => madera(560), lista(48, i => i * 2 + 1), { vol: .12 }).golpes(() => campana(110, 3), [0, 48], { vol: .16, eco: .5 });
  return p.fin({ rms: .11 });
};

// Muebles por los aires: un galope de dibujos animados.
export const pasillo = () => {
  siembra(13); const p = new Pieza(164, 128);
  const A = 'E5:.5 E5:.5 E5:.5 G5:.5 | B4:.5 E5:.5 G4:1 | D#5:.5 D#5:.5 D#5:.5 F#5:.5 | A4:.5 B4:.5 F#4:1 | E5:.5 G5:.5 B5:.5 G5:.5 | A5:.5 E5:.5 C5:1 | B4:.25 C5:.25 C#5:.25 D5:.25 D#5:.5 F#5:.5 | E5:.5 B4:.5 E4:1 |', A2 = A.replace('E5:.5 B4:.5 E4:1 |', 'E5:.5 D#5:.5 E5:1 |');
  const RA = 'Em Em B7 B7 Em Am B7 Em', RB = 'C G Am Em C G F#7 B7 C G Am Em Am Em B7 Em';
  const B = 'G5:1.5 E5:.5 | D5:1.5 B4:.5 | C5:.5 D5:.5 E5:.5 C5:.5 | B4:2 | E5:1.5 C5:.5 | B4:1.5 G4:.5 | A#4:.5 C#5:.5 E5:.5 C#5:.5 | D#5:.5 F#5:.5 B5:1 | G5:1.5 E5:.5 | D5:1.5 B4:.5 | C5:.5 D5:.5 E5:.5 A5:.5 | G5:2 | A5:.5 G5:.5 F#5:.5 E5:.5 | G5:.5 F#5:.5 E5:.5 D5:.5 | B4:.5 D#5:.5 F#5:.5 A5:.5 | E5:1 E4:1';
  const base = [RA, RA, RB, RA, RA, RB].join(' ').split(' ').slice(0, 64).join(' '), r = rueda(base, 2);
  p.toca(tuba, r.flatMap(a => [acomp([grave(a.raiz, 40)], a.t, .5), acomp([grave((a.raiz + 7) % 12, 40)], a.t + 1, .5)]), { vol: .34, eco: .08 });
  p.toca(pizz, r.flatMap(a => [.5, 1.5].map(b => acomp(voces(a, 64), a.t + b, .25))), { vol: .26 });
  p.toca(xilo, A + A2, { vol: .36, sube: 12 }).toca(clarinete, A + A2, { vol: .16, liga: .55 }).toca(clarinete, B, { vol: .24, desde: 32, liga: .8 }).toca(arco, B, { vol: .08, desde: 32, sube: -12 });
  p.toca(xilo, A + A2, { vol: .34, sube: 12, desde: 64 }).toca(trompeta, A + A2, { vol: .13, desde: 64, liga: .5 }).toca(trompeta, B, { vol: .17, desde: 96, liga: .75 }).toca(xilo, B, { vol: .22, desde: 96, sube: 12 });
  p.golpes(escobilla, lista(128, i => [i + .5, i % 2 ? 1 : .7]), { vol: .16 }).golpes(caja, lista(64, i => [i * 2 + 1, .55]), { vol: .15 }).golpes(bombo, lista(64, i => i * 2), { vol: .22 });
  p.golpes(() => madera(1150), [15, 15.25, 15.5, 31, 31.25, 31.5, 63, 63.25, 63.5, 95, 95.25, 95.5, 127, 127.25, 127.5], { vol: .3 }).golpes(() => plato(1.5), [32, 64, 96, 0], { vol: .09, eco: .3 }).golpes(cencerro, [61, 61.5, 62, 125, 125.5, 126], { vol: .16 });
  return p.fin({ rms: .12 });
};

// Uno es el malo: de puntillas por el ala prohibida, y a correr cuando te ven.
export const caza = () => {
  siembra(25); const p = new Pieza(172, 96);
  const A = 'D4:.5 -:.5 D4:.5 F4:.5 | E4:.5 -:.5 C#4:1 | D4:.5 -:.5 D4:.5 A4:.5 | G#4:1 -:1 | G4:.5 -:.5 G4:.5 A#4:.5 | A4:.5 -:.5 F4:1 | E4:.5 F4:.5 E4:.5 D4:.5 | C#4:1 -:1', RA = 'Dm A7 Dm E7 Gm Dm E7 A7';
  const B = 'D5:.5 E5:.5 F5:.5 D5:.5 | A5:.5 F5:.5 A5:1 | G#5:.5 A5:.5 G#5:.5 F5:.5 | E5:.5 C#5:.5 E5:1 | D5:.5 E5:.5 F5:.5 G5:.5 | A5:.5 A#5:.5 A5:.5 F5:.5 | G5:.5 E5:.5 C#5:.5 E5:.5 | D5:1 -:1', RB = 'Dm Dm E7 A7 Dm A# A7 Dm';
  const C = 'F5:1.5 E5:.5 | D5:1 A4:1 | A#4:1.5 A4:.5 | G4:2 | G5:1.5 F5:.5 | E5:1 C#5:1 | F5:.5 E5:.5 D5:.5 C#5:.5 | D5:1 A4:1', RC = 'Dm Dm Gm Gm A7 A7 A7 Dm';
  const r = rueda([RA, RA, RB, RC, RB, RA].join(' '), 2), corre = t => t >= 32 && t < 80;
  p.toca(pizz, r.filter(a => !corre(a.t)).flatMap(a => [0, .5, 1, 1.5].map(b => acomp([grave((a.raiz + [0, 7, 0, 11][b * 2]) % 12, 41)], a.t + b, .3, b % 1 ? .6 : 1))), { vol: .4, eco: .15 });
  p.toca(tuba, r.filter(a => corre(a.t)).flatMap(a => [acomp([grave(a.raiz, 40)], a.t, .5), acomp([grave((a.raiz + 7) % 12, 40)], a.t + 1, .5)]), { vol: .34, eco: .08 });
  p.toca(pizz, r.filter(a => corre(a.t)).flatMap(a => [.5, 1.5].map(b => acomp(voces(a, 64), a.t + b, .25))), { vol: .26 });
  p.toca(clarinete, A, { vol: .24, liga: .5 }).toca(fagot, A, { vol: .24, desde: 16, sube: -12, liga: .55 }).toca(celesta, A, { vol: .16, desde: 16, sube: 24, eco: .4 });
  p.toca(xilo, B, { vol: .34, desde: 32, sube: 12 }).toca(clarinete, B, { vol: .17, desde: 32, liga: .5 }).toca(trompeta, C, { vol: .17, desde: 48, liga: .75 }).toca(arco, C, { vol: .08, desde: 48, sube: -12 });
  p.toca(cuerdas, rueda(RC, 2).map(a => acomp(voces(a, 57), a.t, 2)), { vol: .09, desde: 48, eco: .3 });
  p.toca(xilo, B, { vol: .32, desde: 64, sube: 12 }).toca(trompeta, B, { vol: .13, desde: 64, liga: .5 }).toca(sordina, A, { vol: .16, desde: 80, liga: .6 }).toca(marimba, A, { vol: .22, desde: 80, sube: 12 });
  p.golpes(escobilla, lista(48, i => [32.5 + i, i % 2 ? 1 : .7]), { vol: .16 }).golpes(caja, lista(24, i => [33 + i * 2, .55]), { vol: .15 }).golpes(bombo, lista(24, i => 32 + i * 2), { vol: .22 });
  p.golpes(() => madera(980), [...lista(32, i => i), ...lista(16, i => 80 + i)], { vol: .1 }).golpes(() => madera(1250), [15, 15.25, 15.5, 31, 31.25, 31.5, 95, 95.25, 95.5], { vol: .26 });
  p.golpes(() => plato(1.4), [32, 48, 64], { vol: .1, eco: .3 }).golpes(() => timbal(hz(38)), [0, 16, 30, 31, 46, 47, 78, 79], { vol: .28 }).golpes(cencerro, [62, 62.5, 63], { vol: .16 });
  return p.fin({ rms: .115 });
};

// Una jiga de bruja para fagot, burbujas y sapos. Va en tresillos.
export const croac = (f = 104, seg = .34) => { let a = 0; return acaba(garganta([{ s: 'kro', t: .06, d: seg * .42, f, hasta: f * 1.25 }, { s: 'ak', t: .06 + seg * .46, d: seg * .5, f: f * 1.2, hasta: f * .8 }], { talla: .92, ronca: .5, aire: .1 }).map((x, i) => { a = (a + 38 / 22050) % 1; return x * (a < .5 ? 1 : .22); }), { pico: .8 }); };
export const cocina = () => {
  siembra(14); const p = new Pieza(94, 32), T = 1 / 3, r3 = (s, d = 0) => leer(s).map(n => ({ ...n, t: n.t * T + d, d: n.d * T }));
  const A = 'A3:2 C4:1 E4:2 C4:1 D4:2 C4:1 B3:3 G#3:2 B3:1 D4:2 B3:1 C4:2 B3:1 A3:3 A3:2 C4:1 E4:2 A4:1 G4:2 E4:1 F4:3 E4:1 D4:1 C4:1 B3:1 A3:1 G#3:1 A3:2 E3:1 A3:3', B = 'C4:1 D4:1 E4:1 F4:2 E4:1 D4:2 B3:1 G3:3 C4:1 D4:1 E4:1 G4:2 E4:1 D4:3 D4:3 A4:2 F4:1 D4:2 F4:1 E4:2 C4:1 A3:3 B3:1 C4:1 D4:1 E4:1 D4:1 B3:1 A3:3 -:3';
  p.toca(fagot, r3(A), { vol: .34, liga: .75 }).toca(fagot, r3(B, 16), { vol: .34, liga: .8 }).toca(clarinete, r3(A), { vol: .1, sube: 12, liga: .6 }).toca(violin, r3(B, 16), { vol: .1, sube: 12, eco: .35 });
  const r = rueda('Am E7 E7 Am Am F E7 Am Am Dm Dm Am C G7 C G7 Dm Am E7 Am C G7 C G7 Dm Am E7 Am'.split(' ').slice(0, 16).join(' '), 2);
  p.toca(pizz, r.flatMap(a => [acomp([grave(a.raiz, 40)], a.t, .5), acomp([grave((a.raiz + 7) % 12, 40)], a.t + 1, .5)]), { vol: .42 }).toca(marimba, r.flatMap(a => [2 * T, 1 + 2 * T].map(b => acomp(voces(a, 60), a.t + b, .2))), { vol: .22 });
  p.golpes(() => croac(entre(85, 150)), [1.5, 3.33, 5.5, 7.33, 7.66, 9.5, 11.33, 13.5, 15, 15.33, 15.66, 17.5, 19.33, 21.5, 23.33, 23.66, 25.5, 27.33, 29.5, 31, 31.33, 31.66], { vol: .16 }).golpes(() => burbuja(), lista(40, () => azar() * 32), { vol: .12, eco: .3 });
  p.golpes(madera, lista(32, i => [i + 2 * T, .6]), { vol: .13 }).golpes(maraca, lista(32, i => i), { vol: .12 }).golpes(() => timbal(hz(33)), [0, 8, 16, 24], { vol: .22 });
  return p.fin({ rms: .11 });
};
export const burbuja = () => { const f = entre(260, 700), d = entre(.05, .12); let fase = 0; return Float32Array.from({ length: Math.round(d * 22050) }, (_, i) => { const x = i / 22050 / d; fase += f * (1 + 1.6 * x) / 22050; return Math.sin(6.2832 * fase) * Math.sin(Math.PI * x); }); };

// ---------- «Sopa de sapo»: la que se canta en la cocina, a 112 pulsaciones ----------

const VERSOS = [
  ['e cal kal de roun kal se tin', 'A4:1 A4:.5 B4:.5 C5:1 C5:1 D5:.5 C5:.5 B4:2', 0], ['ke ye bas pues to des dea bril', 'E5:.5 E5:1 D5:.5 C5:1 A4:1 B4:.5 C5:.5 A4:2', 1],
  ['re mue be re mue be ke ue le fa tal', 'C5:.5 F5:1 E5:.5 C5:.5 F5:1 E5:.5 D5:.5 G5:1 F5:.5 D5:.5 E5:1.5', 2], ['i si se mue be e ca le sal', 'D5:.5 D5:.5 D5:.5 F5:1 E5:1 -:.5 E5:1 D5:.5 B4:.5 A4:2', 3],
  ['pon leu nau ña del ti o mar tin', 'A4:1 A4:.5 B4:.5 C5:1 C5:.5 D5:.5 D5:.5 C5:.5 B4:2', 0], ['i la pe lu ka deun bai la rin', 'E5:.5 E5:.5 D5:.5 C5:1 B4:.5 A4:.5 B4:.5 C5:.5 A4:2', 1],
  ['re mue be re mue be keem pie saa to ser', 'C5:.5 F5:1 E5:.5 C5:.5 F5:1 E5:.5 D5:.5 G5:1 F5:.5 D5:.5 E5:1.5', 2], ['i si tea bla pon tea ko Rer', 'D5:.5 D5:.5 F5:1 E5:1.5 -:.5 E5:1 D5:.5 B4:.5 A4:2', 3],
  ['da le tres buel tas kon un sa pa to', 'A4:.5 A4:.5 B4:.5 C5:1 B4:.5 C5:.5 C5:.5 D5:.5 C5:1.5 B4:1', 0], ['i pi de per don al se ñor ga to', 'E5:.5 E5:.5 D5:.5 D5:.5 C5:1 A4:.5 B4:.5 C5:.5 B4:1.5 A4:1', 1],
  ['re mue be re mue be ke sa bea pa red', 'C5:.5 F5:1 E5:.5 C5:.5 F5:1 E5:.5 D5:.5 G5:1 F5:.5 D5:.5 E5:1.5', 2], ['i si pre gun ta tu no lo se', 'D5:.5 D5:.5 D5:.5 F5:1 E5:1 -:.5 E5:1 D5:.5 B4:.5 A4:2', 3],
];
const ACORDES_SOPA = ['Am Am Am Am E7 E7 E7 E7 Am Am Am Am', 'Am Am F F E7 Am Am Am Am Am Am Am', 'F F F F G7 G7 C C C C E7 E7', 'Dm Dm Dm E7 E7 E7 Am Am Am Am Am Am'];
export const sopa = () => {
  siembra(15); const p = new Pieza(112, 8 + 144, { bucle: false, cola: 3 });
  const base = [...'Am Am Am Am Am Am E7 E7'.split(' '), ...VERSOS.flatMap(v => ACORDES_SOPA[v[2]].split(' '))].map((s, i) => ({ t: i, ...voz(s) }));
  p.toca(pizz, base.map(a => acomp([grave((a.raiz + (a.t % 2 ? 7 : 0)) % 12, 40)], a.t, .6)), { vol: .46, eco: .08 }).toca(marimba, base.map(a => acomp(voces(a, 62), a.t + .5, .3)), { vol: .24 });
  p.toca(fagot, 'A2:.5 -:.5 C3:.5 -:.5 E3:.5 D3:.5 C3:.5 B2:.5 A2:.5 -:.5 C3:.5 -:.5 B2:.5 G#2:.5 E2:1', { vol: .4 });
  VERSOS.forEach(([s, n, tipo], i) => {
    const d = 8 + i * 12, bruja = letra(s, n, p.reloj, { desde: d, sube: -12 });
    const t0 = bruja[0].t - .2; p.m.pon(t0, garganta(bruja.map(x => ({ ...x, t: x.t - t0 })), { talla: 1.14, ronca: .28, vibrato: .02, aire: .05 }), .62, .22);
    p.toca(clarinete, n, { vol: .13, desde: d, liga: .7 }).toca(xilo, n, { vol: .13, desde: d, sube: 12 });
    if (i > 3) p.toca(acordeon, leer(ACORDES_SOPA[tipo].split(' ').map(() => 'A3:1').join(' ')).map((x, k) => acomp(voces(voz(ACORDES_SOPA[tipo].split(' ')[k]), 57), k, .9)), { vol: .1, desde: d });
    p.toca(fagot, ['E3:.5 F3:.5 E3:.5 D3:.5 C3:.5 B2:.5 A2:1', 'A2:.5 C3:.5 E3:.5 A3:.5 G3:.5 E3:.5 C3:1', 'C3:.5 E3:.5 G3:1 G#3:.5 F3:.5 E3:1', 'A3:.5 G#3:.5 A3:.5 E3:.5 C3:.5 E3:.5 A2:1'][tipo], { vol: .34, desde: d + 8, liga: .7 });
    p.golpes(() => croac(entre(92, 104)), [8, 9, 10, 10.5, 11].map(b => d + b), { vol: .26 }).golpes(() => croac(entre(150, 170)), [9.5, 11.5].map(b => d + b), { vol: .15 });
    if (tipo === 3) p.golpes(() => burbuja(), lista(9, k => d + 8 + k * .4), { vol: .22, eco: .3 }).golpes(() => plato(1.6), [d + 8], { vol: .1, eco: .3 });
  });
  p.golpes(madera, lista(152, i => [i, i % 2 ? .55 : .9]), { vol: .16 }).golpes(maraca, lista(304, i => [i / 2, i % 2 ? 1 : .5]), { vol: .13 }).golpes(guiro, lista(72, i => i * 2 + 9), { vol: .14 }).golpes(bombo, lista(76, i => i * 2), { vol: .24 });
  p.golpes(() => timbal(hz(45)), [152], { vol: .5, eco: .4 }).golpes(() => croac(70, .6), [153.2], { vol: .5, eco: .4 });
  return p.fin({ rms: .13 });
};
function voz(s) { return rueda(s, 1)[0]; }

// ---------- «La Macabrena»: doce vueltas, cada una más deprisa ----------

export const RITMOS = [104, 110, 117, 124, 132, 140, 148, 156, 165, 174, 184, 194];
export const macabrena = () => {
  siembra(16); const ini = lista(13, v => 8 * 60 / 104 + RITMOS.slice(0, v).reduce((s, r) => s + 16 * 60 / r, 0)), p = new Pieza(104, 0, { bucle: false, seg: ini[12] + 3 });
  p.reloj = t => t * 60 / 104; p.golpes(palmas, [0, 1, 2, 3, 4, 5, 6, 6.5, 7, 7.5], { vol: .3 }).golpes(bombo, [0, 1, 2, 3, 4, 5, 6, 7], { vol: .5 }).golpes(palitos, [0, .75, 1.5, 2.5, 3, 4, 4.75, 5.5, 6.5, 7], { vol: .18 });
  p.toca(bajo, 'A1:.5 A2:.5 A1:.5 A2:.5 G1:.5 G2:.5 E1:.5 E2:.5', { vol: .34, desde: 4 }).toca(metal, 'E4+A4:.5 -:.5 E4+A4:.5 E4+A4:.5 F4+B4:.5 E4+G#4:.5 D4+E4+G#4:1', { vol: .2, desde: 4 });
  const ACO = 'Am Am Am Am Am Am Dm Dm E7 E7 Am Am F F E7 E7'.split(' ').map(voz);
  const GANCHO = ['A4:.5 C5:.5 E5:1 D5:.5 C5:.5 D5:1 B4:.5 C5:.5 D5:1 C5:.5 B4:.5 A4:1', 'A4:.5 E5:.5 C5:1 F5:.5 E5:.5 D5:1 E5:.5 D5:.5 B4:1 C5:.5 E5:.5 A5:1'];
  const LLAMADA = ['A4:.5 A4:.5 -:.5 C5:.5 B4:.5 G#4:.5 A4:1', 'E5:.5 E5:.5 -:.5 F5:.5 E5:.5 D5:.5 C5:1', '-:.5 A4:.25 A4:.25 C5:.5 A4:.5 E5:.5 D#5:.5 E5:1'];
  for (let v = 0; v < 12; v++) {
    const q = 60 / RITMOS[v], k = Math.floor(v / 3), copia = v % 3 === 2; p.reloj = t => ini[v] + t * q;
    p.golpes(bombo, lista(16, i => i), { vol: .52, eco: .03 }).golpes(palmas, copia ? lista(8, i => 4 + i) : [1, 3, 5, 7, 9, 11, 13, 13.5, 15, 15.5], { vol: .3 }).golpes(charles, lista(16, i => i + .5), { vol: .17, eco: .03 }).golpes(palitos, [0, 1.5, 3, 5, 6, 8, 9.5, 11, 13, 14], { vol: .15 });
    if (v > 1) p.golpes(maraca, lista(32, i => [i / 2 + .25, .8]), { vol: .13 }); if (v > 4) p.golpes(cencerro, lista(8, i => i * 2), { vol: .13 });
    p.golpes(() => tom(150), [14.5, 14.75], { vol: .3 }).golpes(() => tom(120), [15, 15.25], { vol: .32 }).golpes(() => tom(92), [15.5, 15.75], { vol: .34 }); if (v) p.golpes(() => plato(1.4), [0], { vol: .13, eco: .2 });
    p.toca(bajo, ACO.flatMap((a, i) => { const r = grave(a.raiz, 33); return copia ? [acomp([r], i, .8)] : [acomp([r], i, .42), acomp([r + 12], i + .5, .36, .8)]; }), { vol: .36, sube: k, eco: .03 });
    if (!copia) p.toca(piano, [0, 4, 8, 12].flatMap(b => [0, .5, 1.5, 2.5, 3, 3.5].map(x => acomp(voces(ACO[Math.floor(b + x)], 64, 3), b + x, .3))), { vol: .19, sube: k });
    p.toca(metal, LLAMADA[v % 3], { vol: .24, sube: k, liga: .7 });
    const mel = GANCHO[v % 2];
    if (copia) p.toca(pizz, mel, { vol: .4, desde: 4, sube: k }).toca(marimba, mel, { vol: .22, desde: 4, sube: k + 12 });
    else { p.toca(marimba, mel, { vol: .3, desde: 4, sube: k + 12 }).toca(clarinete, mel, { vol: .2, desde: 4, sube: k, liga: .75 }); if (v > 2) p.toca(trompeta, mel, { vol: .15, desde: 4, sube: k, liga: .7 }); }
    for (const [talla, sube, vol] of [[.92, -12, .42], [1.17, 0, .3]]) { const s = letra('ma ka bre na', 'A4:1 C5:1 B4:1 E5:1', p.reloj, { desde: 12, sube: sube + k, liga: .78 }), t0 = s[0].t - .1; p.m.pon(t0, coro(s.map(x => ({ ...x, t: x.t - t0 })), 3, { talla, ronca: .12, vibrato: .01 }), vol, .25); }
  }
  p.reloj = t => ini[12] + t * 60 / 194; p.toca(metal, 'D#5+G5+C6:1', { vol: .4, eco: .4 }).toca(bajo, 'C2:1', { vol: .4 }).golpes(bombo, [0], { vol: .6 }).golpes(() => plato(2.6), [0], { vol: .25, eco: .3 }).golpes(palmas, [0], { vol: .4 });
  return p.fin({ rms: .15 });
};

// El mismo salón antes de la fiesta: la orquesta de boda toca la canción dormida.
export const salon = () => {
  siembra(17); const p = new Pieza(102, 64), r = rueda('Am Dm E7 Am F Dm E7 E7 Am Dm G7 C F Dm E7 Am', 4);
  const A = 'A4:1 C5:1 E5:2 | D5:1 C5:1 D5:2 | B4:1 C5:1 D5:2 | C5:1 B4:1 A4:2 | A5:1.5 G5:.5 F5:2 | E5:1 D5:1 F5:2 | E5:3 D5:1 | B4:4 | A4:1 C5:1 E5:2 | F5:1 E5:1 D5:2 | D5:1 E5:1 F5:2 | E5:1 D5:1 C5:2 | A4:1.5 C5:.5 F5:2 | D5:1 C5:1 A4:2 | G#4:1 B4:1 D5:1 E5:1 | A4:4';
  p.toca(vibrafono, A, { vol: .3, eco: .4 }).toca(organo, r.map(a => acomp(voces(a, 58), a.t, 3.8)), { vol: .1, eco: .3 }).toca(sordina, A, { vol: .07, sube: 0, eco: .4, liga: .85 });
  p.toca(pizz, r.flatMap(a => [acomp([grave(a.raiz, 40)], a.t, 1.2), acomp([grave((a.raiz + 7) % 12, 40)], a.t + 1.5, .5), acomp([grave(a.raiz, 40)], a.t + 2, 1), acomp([grave((a.raiz + 7) % 12, 40)], a.t + 3, .8)]), { vol: .38 });
  p.golpes(guiro, lista(32, i => i * 2), { vol: .12 }).golpes(maraca, lista(128, i => [i / 2, i % 2 ? .8 : .5]), { vol: .1 }).golpes(palitos, lista(8, i => i * 8).flatMap(b => [0, 1.5, 3, 5, 6].map(x => b + x)), { vol: .1 }).golpes(() => tom(130), lista(16, i => i * 4 + 3).flatMap(b => [b, b + .5]), { vol: .16 });
  return p.fin({ rms: .1 });
};

// Un tango para quien solo se mueve cuando nadie mira.
export const biblioteca = () => {
  siembra(18); const p = new Pieza(108, 64), r = rueda('Dm Dm Gm A7 Dm Gm A7 Dm A#maj7 F Gm A7 Dm Gm A7 Dm', 4);
  const A = 'A4:1.5 Bb4:.5 A4:1 F4:1 | D5:1.5 C#5:.5 D5:2 | Bb4:1.5 C5:.5 Bb4:1 G4:1 | E5:1.5 D5:.5 C#5:2 | F5:1.5 E5:.5 D5:1 A4:1 | Bb4:1 D5:1 G5:2 | G5:.5 F5:.5 E5:1 C#5:1 A4:1 | D5:2 -:2', B = 'F5:3 D5:1 | C5:3 A4:1 | Bb4:1 C5:1 D5:1 Bb4:1 | A4:4 | D5:.5 F5:.5 A5:3 | G5:1 F5:1 E5:1 D5:1 | C#5:1 E5:1 G5:1 Bb5:1 | A5:.5 F5:.5 D5:1 -:2';
  p.toca(acordeon, A, { vol: .22, liga: .8 }).toca(violin, B, { vol: .2, desde: 32, eco: .4 }).toca(acordeon, r.slice(8).map(a => acomp(voces(a, 57), a.t, .6)), { vol: .12 });
  p.toca(pizz, r.flatMap(a => [acomp([grave(a.raiz, 38)], a.t, .8), acomp([grave(a.raiz, 38)], a.t + 1.5, .4, .7), acomp([grave((a.raiz + 7) % 12, 38)], a.t + 2, .8), acomp([grave((a.raiz + 7) % 12, 38)], a.t + 3, .8, .8)]), { vol: .44 });
  p.toca(arco, r.flatMap(a => [0, 1, 2, 3].map(b => acomp(voces(a, 58), a.t + b, .28, b ? .7 : 1))), { vol: .15 });
  p.golpes(() => madera(1250), lista(64, i => [i, i % 2 ? .6 : 1]), { vol: .13, eco: .25 }).golpes(castanuela, [15, 15.25, 15.5, 31, 31.25, 31.5, 31.75, 47, 47.25, 47.5, 63, 63.25, 63.5, 63.75], { vol: .1 }).golpes(() => campana(146.8, 3.4), [0, 32], { vol: .13, eco: .5 });
  return p.fin({ rms: .1 });
};

// Una nana de caja de música a la que le falta un tornillo.
export const nana = () => {
  siembra(19); const p = new Pieza(92, 48), desafina = f => cajita(f * entre(.992, 1.007));
  p.toca(desafina, MOTIVO, { vol: .34, eco: .55, sube: 9, suelto: .025 }).toca(desafina, rueda(RUEDA, 3).flatMap(a => [0, 1, 2].map(b => acomp([voces(a, 69)[b]], a.t + b, .9))), { vol: .13, eco: .5, sube: -3, suelto: .02 });
  p.toca(cuerdas, rueda(RUEDA, 3).map(a => acomp([grave(a.raiz, 42), voces(a, 54)[1]], a.t, 3)), { vol: .09, eco: .5, sube: -3 });
  p.golpes(() => soplo(1.5, t => Math.sin(Math.PI * t / 1.5) ** 2, ['banda', 480, 1.6]), lista(12, i => i * 4), { vol: .16, eco: .3 }).golpes(() => madera(420), lista(24, i => i * 2 + 1), { vol: .07, eco: .4 });
  return p.fin({ rms: .075 });
};

// ---------- El teatro ----------

export const teatro_previa = () => {
  siembra(20); const p = new Pieza(116, 64), r = rueda('Am Am F E7 Am Dm E7 Am F C Dm Am B7 E7 Am E7', 4), sw = s => leer(s, 64);
  const A = 'E5:.67 E5:.33 E5:1 C5:.67 A4:1.33 | -:1 A4:.67 C5:.33 E5:1 D5:1 | C5:.67 A4:.33 F4:1 A4:.67 C5:1.33 | B4:2 G#4:2 | E5:.67 E5:.33 E5:1 G5:.67 E5:1.33 | F5:.67 E5:.33 D5:1 F5:2 | E5:.67 D5:.33 B4:1 G#4:.67 B4:1.33 | A4:3 -:1 | A5:.67 A5:.33 A5:1 G5:.67 F5:1.33 | E5:.67 G5:.33 E5:1 C5:2 | D5:.67 F5:.33 D5:1 A4:2 | C5:.67 E5:.33 C5:1 A4:2 | D#5:.67 F#5:.33 A5:1 F#5:2 | E5:.67 D5:.33 B4:1 G#4:2 | A4:.67 C5:.33 E5:1 A5:2 | G#5:.67 E5:.33 D5:1 B4:1 G#4:1';
  p.toca(sordina, sw(A), { vol: .22, eco: .3 }).toca(pizz, r.flatMap(a => [a.raiz, a.tonos[1], a.tonos[2], (a.raiz + 9) % 12].map((n, b) => acomp([grave(n, 41)], a.t + b, .8))), { vol: .42 }).toca(piano, r.flatMap(a => [.67, 2.67].map(b => acomp(voces(a, 62, 4), a.t + b, .3))), { vol: .16 });
  p.golpes(escobilla, lista(64, i => i).concat(lista(32, i => i * 2 + 1.67)), { vol: .14 }).golpes(charles, lista(32, i => i * 2 + 1), { vol: .1 }).golpes(() => plato(1.6), [0, 32], { vol: .07, eco: .4 }).golpes(() => timbal(hz(45)), [31, 31.33, 31.67, 63, 63.33, 63.67], { vol: .22 });
  return p.fin({ rms: .1 });
};

// El concurso: 8 pulsos de entrada y dos números de 24, a 128.
export const teatro = () => {
  siembra(21); const p = new Pieza(128, 8 + 48, { bucle: false, cola: 2.5 });
  p.m.pon(0, redoble(6 * p.s), .3, .15); p.toca(trompeta, 'A4:.5 A4:.5 A4:.5 C#5:.5 E5:1 C#5:1 E5:.5 E5:.5 A5:2 -:1', { vol: .26, liga: .8 }).toca(tuba, 'A2:2 E2:2 A2:1 E2:1 A2:2', { vol: .36 }).golpes(() => plato(2), [5], { vol: .22, eco: .3 });
  const N = [
    ['C#5:.5 D5:.5 E5:.5 C#5:.5 A5:.5 E5:.5 C#5:1 | B4:.5 C#5:.5 D5:.5 B4:.5 G#5:.5 E5:.5 B4:1', 'A5:.5 G#5:.5 A5:.5 E5:.5 F#5:.5 D5:.5 A4:1 | G#4:.5 B4:.5 E5:.5 G#5:.5 A5:.5 E5:.5 A5:1', 'A A A A E7 E7 E7 E7', 'D D D D E7 E7 A A'],
    ['E5:.5 E5:.5 F#5:.5 E5:.5 C#5:.5 A4:.5 E5:1 | D5:.5 D5:.5 E5:.5 D5:.5 B4:.5 G#4:.5 D5:1', 'A5:.5 A5:.5 G#5:.5 F#5:.5 E5:.5 D5:.5 C#5:1 | F#5:.5 E5:.5 D5:.5 B4:.5 A4:.5 C#5:.5 A5:1', 'A A A A E7 E7 E7 E7', 'D D A A E7 E7 A A'],
  ];
  N.forEach(([uno, dos, r1, r2], i) => {
    const d = 8 + i * 24, a = ['A', 'A', 'E7', 'E7', ...r1.split(' '), 'E7', 'E7', ...r2.split(' '), 'A', 'A'].map(voz);
    p.toca(tuba, a.map((c, b) => acomp([grave((c.raiz + (b % 2 ? 7 : 0)) % 12, 40)], b, .5)), { vol: .36, desde: d, eco: .06 }).toca(arco, a.map((c, b) => acomp(voces(c, 62), b + .5, .26)), { vol: .17, desde: d });
    p.toca(clarinete, 'A4:.5 B4:.5 C#5:.5 D5:.5 E5:.5 D5:.5 E5:1', { vol: .2, desde: d }).toca(clarinete, uno, { vol: .24, desde: d + 4, liga: .7 }).toca(xilo, uno, { vol: .26, desde: d + 4, sube: 12 }).toca(trompeta, dos, { vol: .2, desde: d + 14, liga: .7 }).toca(xilo, dos, { vol: .26, desde: d + 14, sube: 12 });
    p.toca(flauta, 'E5:.25 F#5:.25 G#5:.25 A5:.25 B5:.25 C#6:.25 D#6:.25 E6:.25', { vol: .22, desde: d + 12 }).golpes(() => plato(1.5), [d + 4, d + 14], { vol: .15, eco: .2 }).golpes(cencerro, [d + 12, d + 12.5, d + 13, d + 13.5], { vol: .2 }).toca(metal, 'C#5+E5+A5:.5 -:.5 C#5+E5+A5:1', { vol: .28, desde: d + 22 });
    p.golpes(caja, lista(24, b => [d + b + .5, .6]), { vol: .24 }).golpes(bombo, lista(24, b => d + b), { vol: .3 }).golpes(pandereta, lista(24, b => d + b + .5), { vol: .1 }).golpes(castanuela, lista(12, b => d + b * 2 + 1.75), { vol: .09 });
  });
  p.golpes(() => plato(2.4), [56], { vol: .26, eco: .3 }).golpes(() => timbal(hz(45)), [56], { vol: .5 });
  return p.fin({ rms: .14 });
};

// El silencio que queda cuando ni así.
export const silencio = () => {
  siembra(22); const p = new Pieza(56, 28); let v = 0, w = 0;
  p.toca(piano, 'E4:1 E4:1 E4:2 C4:2 A3:4 -:4 D4:1 D4:1 D4:2 B3:2 G#3:4 -:4', { vol: .3, eco: .6 });
  const n = p.m.n; p.m.pon(0, soplo(p.s * 28, t => { if (azar() < .002) w = azar(); v += (w - v) * .00012; return .25 + v; }, ['banda', 420, 2.4]).map((x, i) => x * Math.min(1, i / 9000, (n - i) / 9000)), .32, .3);
  return p.fin({ rms: .05, pico: .6 });
};

// La puerta de la calle: el mismo motivo, pero por fin en mayor.
export const final = () => {
  siembra(23); const p = new Pieza(178, 96), M = 'E5:.5 E5:.5 E5:1 C#5:1 | A4:2 -:1 | D5:.5 D5:.5 D5:1 B4:1 | G#4:2 -:1 | C#5:.5 C#5:.5 C#5:1 E5:1 | A5:1.5 G#5:.5 F#5:1 | E5:1 F#5:.5 E5:.5 D#5:1 | E5:2 -:1 | G5:.5 G5:.5 G5:1 E5:1 | F#5:2 D5:1 | F5:.5 F5:.5 F5:1 D5:1 | E5:2 C#5:1 | A5:1 G#5:.5 F#5:.5 D5:1 | D#5:1 F#5:.5 E5:.5 B4:1 | G#4:1 B4:1 D5:1 | A4:2 -:1', R = 'A A E7 E7 A D E7 E7 A7 D Dm A D B7 E7 A';
  vals(p, R, 0, { vt: .3 }); vals(p, R, 48, { tapas: arco, vt: .2 });
  p.toca(trompeta, M, { vol: .24, liga: .75 }).toca(celesta, M, { vol: .26, sube: 12 }).toca(metal, M, { vol: .24, desde: 48, liga: .75 }).toca(xilo, M, { vol: .28, desde: 48, sube: 12 }).toca(cuerdas, rueda(R, 3).map(a => acomp(voces(a, 69), a.t, 3)), { vol: .1, desde: 48, eco: .4 });
  p.golpes(pandereta, lista(64, i => Math.floor(i / 2) * 3 + 1 + i % 2), { vol: .16 }).golpes(bombo, lista(32, i => i * 3), { vol: .32 }).golpes(palmas, lista(16, i => 48 + i * 3 + 1).concat(lista(16, i => 48 + i * 3 + 2)), { vol: .16 }).golpes(() => plato(2), [0, 24, 48, 72], { vol: .13, eco: .3 }).golpes(() => timbal(hz(45)), [21, 22, 23, 45, 46, 47, 69, 70, 71, 93, 94, 95], { vol: .28 });
  return p.fin({ rms: .13 });
};
export const EN_BUCLE = ['tema', 'vestibulo', 'pasillo', 'cocina', 'salon', 'biblioteca', 'nana', 'teatro_previa', 'silencio', 'final', 'caza'];
