// Lo que solo sale en «Uno es el malo»: la pizza en porciones y el invernadero.
// node construir.mjs --juego si porcion seto fuente murcielago_vuela
import { P, u, su, resta, en, gira, esp, esf, elip, caja, cil, tronco, toro, cap, torno, placa, tubo, mezc, paso } from './formas.mjs';

const { sin, cos, PI, abs, hypot } = Math;
const cada = (n, f) => Array.from({ length: n }, (_, i) => f(i));
const O = { r: .3 }, L = { e: 1 }, negro = '#1c0f28', piedra = '#a79cc0', piedrao = '#7d7198';
const listo = (B, o = {}) => ({ partes: B.flat(9), ligero: .95, alto: 1.4, ...o });

// Una porción de pizza con cara de no querer que se la coman. La punta está abajo.
const cuna = (a, b, c, g) => placa([[0, a], [b, c], [-b, c]], g, .012);
export const porcion = () => listo([
  P(en(0, 0, -.008, cuna(0, .215, .47, .026)), '#d9974a', .0095),
  P(su(.02, en(0, 0, .02, cuna(.045, .185, .45, .016)), cap([.05, .16, .026], [.056, .085, .03], .017, .021), cap([-.092, .25, .026], [-.1, .185, .03], .015, .019)), (x, y) => mezc('#ffb52e', '#ffd257', paso(.1, .4, y)), .0085, { r: .35 }),
  P(tubo([[-.225, .455, 0], [-.11, .495, .004], [0, .508, .006], [.11, .495, .004], [.225, .455, 0]], [.04, .051, .054, .051, .04], 5), (x, y, z) => mezc('#b8692c', '#e8a654', paso(-.03, .04, z + .3 * (y - .5))), .0105),
  P(u(...[[-.085, .385, .05], [.1, .335, .046], [.012, .16, .038]].map(([x, y, r]) => en(x, y, .04, gira(90, 0, 0, cil(.0085, r, .006))))), '#d63a2c', .0075, { r: .4 }),
  P(u(...[[.02, .41], [-.03, .11]].map(([x, y]) => en(x, y, .043, gira(90, 0, 0, toro(.016, .007))))), '#3f6a3a', .006),
  P(esp(en(.045, .285, .045, elip(.034, .042, .022))), '#ffffff', .0065, { r: .2 }), P(esp(en(.04, .28, .064, elip(.014, .018, .008))), negro, .005, { r: .2 }),
  P(en(0, .222, .041, elip(.02, .013, .008)), '#7a1f2c', .005),
  P(u(cap([-.075, .345, .05], [-.028, .335, .056], .006), cap([.075, .345, .05], [.028, .335, .056], .006)), '#7a4a1c', .005),
], { alto: .6, suelo: false, lim: [-.32, -.05, -.12, .32, .6, .14], ligero: 1 });

// Un seto recortado, con rosas. Agachado, detrás no se ve a nadie.
const bulto = (x, y, z) => .5 * sin(x * 19 + 2.1 * sin(y * 7)) * sin(y * 17 + 1.7 * sin(z * 9)) * sin(z * 21 + x * 5) + .32 * sin(x * 37 + y * 11) * sin(y * 33 + 1) * sin(z * 35 + 2) + .2 * sin(x * 61 + z * 17) * sin(y * 57);
const mata = caja(.7, .57, .27, .11), rosas = [[-.5, .3, .29], [-.18, .72, .3], [.22, .42, .3], [.52, .86, .29], [-.42, 1.02, .27], [.12, 1.08, .24], [.36, .16, .3], [-.36, .36, -.29], [.3, .8, -.3], [-.1, .2, -.3], [.55, .4, -.29], [-.55, .82, -.29], [.05, .96, -.29]];
export const seto = () => listo([
  P((x, y, z) => (mata(x, y - .62, z) - .045 * bulto(x, y, z)) * .72, (x, y, z) => mezc(mezc('#1f5a3f', '#3f9a5a', paso(-.5, .55, bulto(x, y, z))), '#7cc46a', .55 * paso(.75, 1.2, y + .1 * bulto(x, y, z))), .024, { r: .8 }),
  P(u(...rosas.map(([x, y, z]) => en(x, y, z, (a, b, c) => (hypot(a, b, c * 1.15) - .058 - .006 * sin(5 * Math.atan2(b, a) + 40 * hypot(a, b))) * .8))), (x, y) => mezc('#e0457a', '#ff9ab8', .5 + .5 * sin(x * 40) * sin(y * 40)), .013),
  P(en(0, .05, 0, caja(.7, .05, .27, .02)), '#5a3b34', .024),
], { lim: [-.92, -.05, -.48, .92, 1.4, .48], alto: 1.3, ligero: 1.15 });

// La fuente del invernadero. Encima va san Pato.
export const fuente = () => listo([
  P(resta(.02, torno([[1.28, 0], [1.3, .1], [1.2, .16], [1.17, .3], [1.24, .42], [1.3, .5], [1.24, .56]], 4), en(0, .42, 0, cil(.22, 1.08, .05))), piedra, .034, { r: .7 }),
  P(u(...cada(12, i => { const t = i * PI / 6; return en(sin(t) * 1.21, .3, cos(t) * 1.21, esf(.075)); })), piedrao, .024),
  P(torno([[.42, .1], [.3, .24], [.17, .42], [.15, .7], [.2, .86], [.5, 1.02], [.6, 1.14], [.52, 1.12], [.3, 1.05], [.2, 1.1], [.24, 1.22], [.2, 1.3]], 4), piedra, .02, { r: .7 }),
  P(en(0, .44, 0, cil(.012, 1.1, .006)), (x, y, z) => mezc('#1d6f86', '#4fc0b8', .5 + .5 * sin(hypot(x, z) * 34)), .034, L), P(en(0, 1.1, 0, cil(.01, .5, .005)), (x, y, z) => mezc('#2a8a98', '#6fd8c8', .5 + .5 * sin(hypot(x, z) * 40)), .02, L),
  P(u(...cada(6, i => { const t = i * PI / 3 + .3; return tubo([[sin(t) * .56, 1.13, cos(t) * .56], [sin(t) * .68, 1.05, cos(t) * .68], [sin(t) * .76, .8, cos(t) * .76], [sin(t) * .8, .46, cos(t) * .8]], [.022, .02, .016, .022], 4); })), '#9fe8dc', .013, L),
], { lim: [-1.45, -.05, -1.45, 1.45, 1.45, 1.45], alto: 1.4, ligero: 1 });

// El conde, cuando tiene prisa. Las alas salen planas hacia los lados: el juego las bate.
const ala = [[.05, .1], [.2, .19], [.4, .2], [.62, .1], [.52, .02], [.47, -.09], [.37, -.02], [.29, -.12], [.2, -.04], [.12, -.13], [.05, -.1]];
export const murcielago_vuela = () => listo([
  P(su(.03, en(0, 0, -.02, elip(.085, .075, .12)), en(0, .035, .11, elip(.08, .075, .075)), esp(en(.052, .13, .1, gira(12, 0, -16, elip(.03, .062, .014))))), '#4a3a6e', .0115),
  P(esp(en(0, .02, 0, gira(90, 0, 0, placa(ala, .0085, .006)))), (x, y, z) => mezc('#6b4a94', '#8d5fb4', paso(.1, .55, abs(x))), .0095),
  P(esp(tubo([[.05, .024, -.08], [.24, .03, -.17], [.42, .03, -.19], [.62, .024, -.1]], [.013, .012, .01, .006], 4)), '#3a2a5a', .008),
  P(esp(en(.034, .055, .172, esf(.025))), '#ffd257', .007, L), P(esp(en(.033, .054, .194, esf(.0105))), negro, .005), P(esp(en(.02, -.002, .176, tronco(.018, .001, .009, .001))), '#ffffff', .005),
  P(en(0, -.02, .165, elip(.03, .009, .01)), '#2a1230', .006), P(tubo([[-.05, -.03, .06], [0, -.055, .09], [.05, -.03, .06]], [.014, .02, .014], 3), '#c23048', .009),
], { lim: [-.72, -.2, -.35, .72, .3, .35], alto: .3, suelo: false, ligero: 1 });
