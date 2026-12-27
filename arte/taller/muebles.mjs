// Muebles y objetos de la mansión. Cada función devuelve un modelo; el origen está en el suelo, en el centro.
// node construir.mjs --juego si puerta marco piano …
import { P, u, su, resta, inter, encima, en, gira, esp, esc, esc3, esf, elip, caja, cil, tronco, toro, cap, torno, placa, tubo, curva, poli, azar, orienta, ojo, mano, mueve, sobre, zona, mezc, paso, hex, G } from './formas.mjs';
import { brazos } from './articulado.mjs';
import { brazosDeEvaristo } from './personajes/evaristo.mjs';

const mad = '#5b3d68', madc = '#7d5480', osc = '#3a2648', oro = '#c4954a', vela = '#efeaff', verde = '#46e0a4', crema = '#fff2da', rojo = '#e5402f', alf = '#9a3364', cal = '#a86a44', calo = '#7b4a35';
const M = { r: .5 }, O = { r: .35 };
const cada = (n, f) => Array.from({ length: n }, (_, i) => f(i));
const listo = (A, o = {}) => ({ partes: A.flat(9), ligero: .8, alto: 1, ...o });

// ---------- Puertas ----------
export const puerta = () => {
  const hoja = resta(.014, en(0, 1.3, 0, caja(.84, 1.295, .045, .02)), ...[-.42, .42].flatMap(x => [.045, -.045].map(z => en(x, .55, z, caja(.29, .36, .02, .03)))));
  const cara = su(.05, en(0, 1.86, .05, elip(.33, .4, .07)), en(0, 1.84, .11, elip(.05, .1, .06)));
  return listo([
    P(hoja, mad, .03, M), P(cara, madc, .02, M),
    P(esp(en(.13, 1.97, .1, gira(0, 0, 14, elip(.062, .035, .03)))), '#1c0f28', .014), P(esp(en(.125, 1.965, .125, esf(.018))), verde, .01, { e: 1 }),
    P(esp(tubo([[.05, 2.04, .115], [.13, 2.09, .105], [.23, 2.07, .075]], [.02, .03, .012])), osc, .014, M),
    P(tubo([[-.17, 1.66, .1], [-.08, 1.7, .12], [.08, 1.7, .12], [.17, 1.66, .1]], [.01, .022, .022, .01]), osc, .014, M),
    P(en(0, 1.68, .15, gira(90, 0, 0, toro(.075, .016))), oro, .012, O),
    P(u(...[1, -1].map(s => en(.7, 1.14, .085 * s, esf(.055))), ...[1, -1].map(s => en(.7, 1.14, .055 * s, gira(90, 0, 0, cil(.01, .07, .006))))), oro, .014, O),
  ]);
};
export const marco = () => listo([
  P(u(...[1, -1].map(s => en(s * .97, 1.33, 0, caja(.11, 1.33, .3, .03))), en(0, 2.74, 0, caja(1.12, .13, .32, .035)), en(0, 2.9, 0, caja(1.2, .04, .36, .02))), osc, .045, M),
  P(u(...[1, -1].flatMap(s => [1, -1].map(t => en(s * .97, .14, t * .02, caja(.14, .14, .32, .02))))), mad, .04, M),
  P(u(...[1, -1].map(t => en(0, 2.98, .22 * t, su(.03, elip(.13, .12, .07), esp(en(.13, .02, 0, gira(0, 0, -20, elip(.13, .05, .04)))))))), oro, .022, O),
  P(u(...[1, -1].flatMap(t => [[-.05, 3.0], [.05, 3.0]].map(([x, y]) => en(x, y, .285 * t, esf(.022))))), '#1c0f28', .012),
]);

// ---------- Lo que llevan los jugadores ----------
// Las manos que ve cada uno en su pantalla. Van en blanco: la piel y la manga las pone cada personaje.
const tubito = (pts, r) => u(...pts.slice(1).map((q, i) => cap(pts[i], q, Array.isArray(r) ? r[i] : r, Array.isArray(r) ? r[i + 1] : r)));
// Una manga de a hasta b, con el puño abierto para que salga la muñeca (hueco).
const manga = (a, b, r0, r1, hueco) => { const l = Math.hypot(...b.map((v, i) => v - a[i])), d = b.map((v, i) => (v - a[i]) / l), por = t => a.map((v, i) => v + d[i] * t); return P(resta(.007, su(.018, cap(por(.02), b, r0, r1), orienta(por(.004), d, [.3, .2, 1], toro(r0 - .008, .022))), cap(por(-.12), por(.035), hueco)), '#ffffff', .0068, { r: .9, ao: .45 }); };
const vista = (nombre, piel, tela) => ({ partes: [P(piel, '#ffffff', .0065, { ao: .5 }), tela], nombre, ligero: .65, alto: .3, suelo: false, separado: true });
// Vacía y tranquila: los dedos algo recogidos, hacia +Y, y la palma hacia +Z.
export const manoVista = () => vista('mano', su(.014, en(0, .058, 0, elip(.056, .062, .036)), cap([0, .03, 0], [0, -.05, 0], .042, .046),
  ...[[-.037, .150, .172], [0, .162, .188], [.037, .152, .174]].map(([x, a, b]) => tubito([[x, .088, .002], [x * 1.22, a, .012], [x * 1.3, b, .036]], [.021, .0195, .0178])),
  tubito([[-.036, .032, .004], [-.076, .066, .018], [-.084, .096, .034]], [.0235, .0215, .0185])), manga([0, -.05, 0], [0, -.42, .02], .066, .084, .0475));
// La derecha, cerrada alrededor de la linterna, que apunta hacia -Z. Los dedos pasan por debajo y asoman por el otro lado; el pulgar, encima.
const GROSOR = .03, dedoEnVuelta = (z, r, de, a, sesgo = .42) => { const R = GROSOR + r * .8, p = []; for (let i = 0; i <= 7; i++) { const g = (de + (a - de) * i / 7) * Math.PI / 180, y = R * Math.sin(g); p.push([R * Math.cos(g), y, z + sesgo * y]); } return tubito(p, p.map((_, i) => r * (1 - .13 * i / 7))); };
export const manoLinterna = () => vista('mano_linterna', su(.011,
  su(.026, en(.05, -.004, .014, gira(-14, 0, 8, elip(.027, .05, .06))), en(.05, .018, .05, elip(.027, .03, .042)), cap([.056, .004, .07], [.084, -.022, .15], .043, .049)),
  dedoEnVuelta(-.036, .0205, -28, -236), dedoEnVuelta(.006, .021, -28, -240), dedoEnVuelta(.047, .019, -28, -232),
  tubito([[.052, .026, .034], [.036, .044, .0], [.014, .0485, -.032], [.004, .0475, -.058]], [.025, .0225, .0205, .0185])), manga([.079, -.014, .122], [.2, -.17, .5], .069, .09, .0505));
// La derecha, en el canto derecho de la caja: los dedos por debajo y el pulgar encima de la tapa. El canto está en x = 0 y la caja, hacia -X, mide .072 de alto.
export const manoCaja = () => vista('mano_caja', su(.012,
  su(.03, en(.034, -.02, .02, gira(0, 37, 0, elip(.05, .032, .06))), en(.052, .004, .012, elip(.026, .034, .036)), cap([.062, -.022, .052], [.088, -.04, .13], .042, .048)),
  ...[[-.036, .092], [0, .104], [.036, .096]].map(([t, l]) => { const a = [.0 + .6 * t * 1.0, -.0225, .0 - .8 * t]; return tubito([a, [a[0] - .8 * l, -.0215, a[2] - .6 * l]], [.021, .0178]); }),
  tubito([[.05, -.004, -.004], [.044, .044, -.02], [.016, .087, -.036], [-.04, .0955, -.05]], [.029, .0265, .0245, .0212])), manga([.081, -.034, .108], [.19, -.25, .5], .069, .09, .0495));
// Con el mango oscuro, los dedos se distinguen bien.
const alLargo = f => gira(90, 0, 0, f), GOMA = '#33264d', LATON = '#ffc145';
export const linterna = () => ({ partes: [
  P(alLargo(u(en(0, .0, 0, cil(.092, GROSOR, .008)), ...[-.07, -.058, .068, .08].map(y => en(0, y, 0, toro(GROSOR - .003, .005))))), GOMA, .0085, { r: .8 }),
  P(alLargo(u(en(0, -.122, 0, tronco(.036, .05, .032, .007)), en(0, .096, 0, cil(.012, .034, .007)))), LATON, .0085, { r: .4 }),
  P(alLargo(en(0, -.158, 0, cil(.012, .056, .007))), '#d8d2e6', .008, O), P(alLargo(en(0, -.1712, 0, cil(.003, .046, .002))), '#fff6cf', .008, { e: 1 }),
  P(en(0, .034, -.084, caja(.011, .008, .014, .005)), '#e5402f', .006, { r: .4 }),
], ligero: .65, alto: .2, suelo: false });
const porcion = poli([[-.11, -.1], [.11, -.1], [0, .13]]), papelito = placa([[-.09, 0], [.09, 0], [.09, .3], [-.09, .3]], .004);
export const pizza_cerrada = () => ({ partes: [
  P(en(0, .035, 0, caja(.29, .035, .29, .012)), crema, .018), P(en(0, .064, 0, caja(.296, .008, .296, .006)), '#ffe9c4', .014),
  P(en(0, .074, 0, cil(.004, .19, .003)), rojo, .012), P(en(0, .078, 0, (x, y, z) => Math.max(porcion(x, z), Math.abs(y) - .005) * .8), '#ffc145', .009),
  P(u(...[[-.03, -.05], [.045, -.04], [0, .03]].map(([x, z]) => en(x, .083, z, cil(.004, .022, .002)))), rojo, .007),
], ligero: .7, alto: .2 });

// ---------- Muebles ----------
const pata = (x, z, h, r = .03) => en(x, 0, z, torno([[0, 0], [r * .8, 0], [r * 1.25, h * .12], [r * .7, h * .3], [r * 1.3, h * .62], [r * .8, h * .8], [r * 1.3, h], [0, h]]));
export const mesa = () => listo([P(en(0, .76, 0, caja(.5, .035, .34, .02)), madc, .03, M), P(en(0, .69, 0, caja(.44, .05, .28, .012)), mad, .03, M), P(u(...[1, -1].flatMap(s => [1, -1].map(t => pata(s * .4, t * .24, .66)))), mad, .022, M), P(en(0, .69, .285, esf(.022)), oro, .012, O)]);
export const mesa_larga = () => listo([P(en(0, .88, 0, caja(1.1, .05, .45, .03)), cal, .035, M), P(u(...[1, -1].flatMap(s => [1, -1].map(t => en(s * .95, .42, t * .34, caja(.06, .42, .06, .02))))), calo, .03, M), P(en(0, .26, 0, caja(.98, .025, .36, .012)), calo, .03, M)]);
export const silla = () => listo([
  P(en(0, .46, 0, caja(.23, .03, .22, .02)), cal, .022, M), P(en(0, .5, 0, su(.03, caja(.2, .035, .19, .03))), alf, .02),
  P(u(...[1, -1].map(s => pata(s * .19, .18, .45, .026)), ...[1, -1].map(s => cap([s * .19, 0, -.19], [s * .2, 1.0, -.25], .025, .022))), calo, .02, M),
  P(u(en(0, 1.0, -.25, su(.03, caja(.23, .05, .02, .02), en(0, .05, 0, elip(.09, .05, .03)))), ...[.62, .78].map(y => en(0, y, -.225 - (y - .5) * .03, caja(.2, .025, .014, .01)))), cal, .02, M),
]);
export const sillon = () => listo([
  P(su(.06, en(0, .3, .02, caja(.36, .16, .36, .06)), en(0, .78, -.3, gira(-8, 0, 0, caja(.34, .42, .08, .08))), ...[1, -1].map(s => en(s * .4, .46, 0, su(.04, caja(.06, .16, .34, .05), en(0, .15, .02, gira(90, 0, 0, cil(.33, .075, .03))))))), '#7d3f9a', .028),
  P(en(0, .49, .05, caja(.3, .06, .3, .05)), '#9a5cb4', .026), P(u(...cada(6, i => en(-.2 + (i % 3) * .2, .8 + (i > 2 ? .18 : 0), -.2 - (i > 2 ? .03 : 0), esf(.022)))), oro, .014, O), P(u(...[1, -1].flatMap(s => [1, -1].map(t => en(s * .3, .06, t * .28, tronco(.065, .02, .04))))), osc, .02, M),
]);
// Un piano con cara: las teclas son sus dientes.
export const piano = () => listo([
  P(u(en(0, .72, -.12, caja(.74, .7, .2, .03)), en(0, .7, .16, caja(.74, .09, .2, .03)), ...[1, -1].map(s => en(s * .68, .34, .28, caja(.05, .34, .06, .02)))), mad, .038, M),
  P(en(0, 1.44, -.12, caja(.79, .035, .24, .02)), madc, .03, M),
  P(en(0, .805, .2, caja(.66, .02, .13, .008)), '#fffdf6', .018, O), P(u(...cada(16, i => (i % 7 === 2 || i % 7 === 6 ? null : en(-.6 + i * .08, .83, .15, caja(.02, .018, .08, .006)))).filter(Boolean)), '#1c0f28', .012),
  P(esp(en(.3, 1.14, .09, gira(0, 0, -16, elip(.15, .07, .035)))), '#1c0f28', .016), P(esp(en(.27, 1.13, .115, esf(.032))), '#ffd257', .012, { e: 1 }), P(u(...[1, -1].map(s => en(.42 * s, .06, .1, caja(.06, .02, .08, .01)))), oro, .014, O),
]);
export const reloj = () => listo([
  P(u(en(0, .2, 0, caja(.3, .2, .2, .02)), en(0, .92, 0, caja(.22, .56, .15, .02)), en(0, 1.72, 0, caja(.3, .3, .2, .03)), en(0, 2.02, 0, caja(.34, .03, .23, .015))), mad, .034, M),
  P(en(0, 2.1, .02, su(.03, elip(.12, .1, .06), esp(en(.17, -.02, 0, elip(.14, .05, .04))))), oro, .02, O), P(resta(.01, en(0, .92, .13, caja(.17, .46, .04, .012)), en(0, .92, .17, caja(.13, .42, .04, .01))), osc, .02, M),
  P(en(0, 1.73, .2, gira(90, 0, 0, cil(.02, .22, .01))), '#fff6df', .016), P(en(0, 1.73, .21, gira(90, 0, 0, toro(.225, .022))), oro, .014, O),
  P(u(cap([0, 1.73, .235], [0, 1.9, .235], .013, .006), cap([0, 1.73, .235], [.09, 1.69, .235], .014, .008), ...cada(12, i => en(Math.sin(i * 30 * G) * .18, 1.73 + Math.cos(i * 30 * G) * .18, .222, esf(.012)))), '#2b2140', .009),
  P(u(cap([0, 1.3, .17], [.05, .72, .17], .01), en(.055, .66, .17, gira(90, 0, 0, cil(.015, .085, .008)))), oro, .012, O),
]);
// «A los últimos todavía los tenemos de percheros».
export const perchero = () => listo([
  P(su(.03, en(0, .03, 0, tronco(.03, .26, .16, .015)), cap([0, 0, 0], [0, 1.62, 0], .036, .042), en(0, 1.76, 0, elip(.12, .15, .11)), ...[1, -1].map(s => tubo([[0, 1.45, 0], [s * .28, 1.5, .02], [s * .4, 1.74, .03]], [.045, .036, .028]))), cal, .02, M),
  P(esp(en(.045, 1.79, .1, elip(.026, .034, .02))), '#1c0f28', .01), P(en(0, 1.69, .102, elip(.03, .04, .02)), '#1c0f28', .01),
  P(en(-.4, 1.8, .03, su(.02, encima(0, elip(.13, .13, .13)), cil(.012, .2, .008))), '#4d2a86', .018), P(tubo([[.37, 1.7, .05], [.4, 1.4, .08], [.36, 1.05, .06], [.42, .8, .07]], [.045, .06, .05, .04]), rojo, .018),
]);
export const armario = () => listo([
  P(resta(.012, en(0, 1.06, 0, caja(.72, .98, .32, .025)), ...[1, -1].flatMap(s => [.62, 1.5].map(y => en(s * .35, y, .33, caja(.26, .32, .02, .02))))), mad, .045, M), P(u(en(0, 2.08, 0, caja(.8, .05, .38, .025)), en(0, .05, 0, caja(.78, .06, .36, .02))), madc, .036, M),
  P(en(0, 1.06, .325, caja(.008, .94, .01, .004)), '#1c0f28', .02), P(esp(en(.07, 1.05, .35, esf(.032))), oro, .014, O), P(en(0, 2.2, .1, su(.04, elip(.2, .1, .08), esp(en(.26, -.02, 0, elip(.2, .06, .05))))), oro, .024, O),
]);
export const cama = () => listo([
  P(u(en(0, .36, 0, caja(.86, .1, 1.05, .03)), en(0, .8, -1.06, caja(.92, .6, .05, .03)), en(0, .5, 1.06, caja(.92, .3, .05, .03)), ...[1, -1].flatMap(s => [1, -1].map(t => en(s * .86, .85, t * 1.04, cil(.85, .05, .02))))), mad, .046, M),
  P(en(0, .58, 0, su(.05, caja(.8, .13, .98, .08))), '#e9e0f7', .04), P((x, y, z) => en(0, .66, .28, caja(.88, .1, .74, .08))(x, y + .02 * Math.sin(x * 9 + z * 5), z) * .8, '#6b3fa0', .036), P(esp(en(.38, .76, -.72, gira(16, 0, 0, elip(.3, .11, .2)))), '#fbf8ff', .028),
  P(u(...[1, -1].flatMap(s => [1, -1].map(t => en(s * .86, 1.76, t * 1.04, esf(.08))))), oro, .024, O), P(en(0, 1.44, -1.06, su(.04, elip(.3, .14, .05), esp(en(.42, -.06, 0, elip(.26, .08, .04))))), madc, .03, M),
]);
export const libreria = () => {
  const r = azar(9), B = [[], [], [], []], tonos = ['#b0407f', '#2f8a7f', '#c98a3c', '#5b6fc4'];
  for (let e = 0; e < 5; e++) for (let x = -.76; x < .74;) { const w = .035 + r() * .045, h = .13 + r() * .055; if (r() > .07) B[Math.floor(r() * 4)].push(en(x + w, .2 + e * .46 + h, .02 + r() * .03, gira(0, 0, r() > .9 ? 9 : 0, caja(w - .004, h, .12, .008)))); x += w * 2; }
  return listo([
    P(u(...[1, -1].map(s => en(s * .86, 1.22, 0, caja(.05, 1.22, .19, .015))), ...cada(6, i => en(0, .06 + i * .46 + .06, 0, caja(.86, .025, .18, .008))), en(0, 1.22, -.17, caja(.86, 1.2, .02, .006)), en(0, 2.46, .02, caja(.96, .05, .24, .02))), mad, .042, M),
    ...B.map((b, i) => P(u(...b), tonos[i], .026)), P(en(0, 2.58, .1, su(.04, elip(.18, .1, .07), esp(en(.28, -.04, 0, elip(.18, .05, .04))))), oro, .024, O),
  ], { ligero: 1 });
};
export const baul = () => listo([
  P(en(0, .22, 0, caja(.45, .21, .28, .02)), cal, .03, M), P(en(0, .43, 0, gira(0, 0, 90, inter(.01, cil(.45, .285, .02), (x) => -x))), calo, .028, M),
  P(u(...[-.3, .3].flatMap(x => [en(x, .22, 0, caja(.035, .22, .295, .01)), en(x, .43, 0, gira(0, 0, 90, inter(.01, cil(.035, .3, .01), (X) => -X)))])), oro, .022, O), P(en(0, .4, .29, caja(.06, .075, .02, .01)), oro, .014, O), P(en(0, .385, .312, elip(.014, .024, .01)), '#1c0f28', .008),
]);
export const jarron = () => listo([
  P(resta(.01, torno([[0, 0], [.09, 0], [.1, .03], [.17, .16], [.18, .26], [.12, .37], [.07, .42], [.075, .47], [.11, .5], [0, .5]]), en(0, .47, 0, cil(.06, .06, .01))), '#4f8fb8', .016, O), P(en(0, .22, 0, toro(.178, .012)), '#fff2da', .011), P(esp(en(.055, .27, .165, esf(.024))), '#fff2da', .01), P(esp(en(.055, .27, .184, esf(.012))), '#1c0f28', .007), P(tubo([[-.05, .19, .168], [0, .17, .18], [.05, .19, .168]], .009), '#1c0f28', .008),
]);
export const lampara = () => listo([
  P(u(en(0, .12, 0, toro(.46, .026)), en(0, .1, 0, esf(.085)), ...cada(3, i => { const t = i * 60 * G; return cap([Math.sin(t) * .46, .12, Math.cos(t) * .46], [-Math.sin(t) * .46, .12, -Math.cos(t) * .46], .017); }), cap([0, .1, 0], [0, .72, 0], .02), ...cada(6, i => { const t = i * 60 * G; return cap([Math.sin(t) * .46, .12, Math.cos(t) * .46], [0, .62, 0], .009); })), oro, .018, O),
  P(u(...cada(6, i => { const t = i * 60 * G; return en(Math.sin(t) * .46, .21, Math.cos(t) * .46, cil(.07, .024, .008)); })), vela, .013), P(u(...cada(6, i => { const t = i * 60 * G; return en(Math.sin(t) * .46, .33, Math.cos(t) * .46, elip(.02, .042, .02)); })), verde, .011, { e: 1 }),
  P(u(...cada(6, i => { const t = (i * 60 + 30) * G; return en(Math.sin(t) * .46, .06, Math.cos(t) * .46, elip(.018, .036, .018)); })), '#d9c4f0', .011, { r: .2 }),
]);
export const cojin = () => listo([P((x, y, z) => { const e = Math.abs(x) * Math.abs(z) * 9; return (elip(.3, .13 - Math.min(.06, e * .5), .3)(x * (1 - e * .5), y - .13, z * (1 - e * .5))) * .8; }, '#e0567e', .022), P(u(en(0, .245, 0, esf(.026)), en(0, .015, 0, esf(.026))), oro, .014), P(u(...[1, -1].flatMap(s => [1, -1].map(t => en(s * .27, .13, t * .27, esf(.04))))), '#ffd257', .015)]);
export const candelabro = () => listo([
  P(su(.015, en(0, .02, 0, tronco(.02, .15, .09, .01)), en(0, 0, 0, torno([[0, 0], [.04, 0], [.022, .3], [.04, .55], [.02, .8], [.03, 1.2], [0, 1.22]])), ...[1, -1].map(s => tubo([[0, .95, 0], [s * .16, .9, 0], [s * .24, 1.0, 0], [s * .24, 1.12, 0]], .018))), oro, .016, O),
  P(u(...[-.24, 0, .24].map(x => en(x, x ? 1.22 : 1.32, 0, cil(.1, .026, .01)))), vela, .013), P(u(...[-.24, 0, .24].map(x => en(x, x ? 1.37 : 1.47, 0, elip(.022, .05, .022)))), verde, .011, { e: 1 }),
]);
export const caldero = () => listo([
  P(resta(.02, su(.03, en(0, .58, 0, elip(.66, .52, .66)), en(0, .98, 0, toro(.6, .065)), ...cada(3, i => { const t = i * 120 * G; return cap([Math.sin(t) * .4, .3, Math.cos(t) * .4], [Math.sin(t) * .52, .02, Math.cos(t) * .52], .075, .055); })), en(0, .9, 0, elip(.56, .42, .56)), en(0, 1.3, 0, cil(.3, .9))), '#3b3352', .034, { r: .45 }),
  P(u(...[1, -1].map(s => en(s * .68, .86, 0, gira(0, 90, 0, gira(90, 0, 0, toro(.11, .022)))))), oro, .018, O), P(esp(en(.2, .66, .6, gira(0, 14, 12, elip(.075, .05, .03)))), '#1c0f28', .014), P(tubo([[-.18, .48, .635], [0, .43, .65], [.18, .48, .635]], .022), '#1c0f28', .014),
], { ligero: .9 });
export const cocina = () => listo([
  P(u(en(0, .46, 0, caja(.58, .44, .36, .03)), en(0, .92, 0, caja(.62, .03, .4, .015)), en(.36, 1.8, -.2, cil(.9, .1, .01))), '#46395f', .04, { r: .45 }), P(resta(.01, en(0, .4, .36, caja(.38, .24, .03, .03)), en(0, .4, .4, caja(.28, .13, .04, .05))), '#2a2140', .024), P(en(0, .4, .355, caja(.27, .12, .01, .005)), '#ff8a3c', .03, { e: 1 }),
  P(u(...[-.3, .3].map(x => en(x, .96, .05, cil(.012, .17, .006)))), '#1c0f28', .018), P(u(...cada(4, i => en(-.36 + i * .24, .8, .375, esf(.034)))), oro, .014, O),
]);
export const estante = () => { const r = azar(3), T = ['#8dd06a', '#e0567e', '#ffc145', '#8fd3ff'], B = T.map(() => []), C = []; for (let e = 0; e < 2; e++) for (let i = 0; i < 6; i++) { const x = -.6 + i * .24, h = .1 + r() * .05, y = .05 + e * .42; B[Math.floor(r() * 4)].push(en(x, y + h, .02, su(.02, cil(h, .07, .02)))); C.push(en(x, y + h * 2 + .02, .02, cil(.02, .05, .008))); }
  return listo([P(u(...[0, .42].map(y => en(0, y + .02, 0, caja(.76, .025, .14, .01))), ...[1, -1].flatMap(s => [0, .42].map(y => en(s * .6, y - .06, -.06, caja(.02, .08, .07, .01))))), calo, .026, M), ...B.map((b, i) => P(u(...b), T[i], .02, { r: .25 })), P(u(...C), cal, .016)]); };
export const barril = () => listo([P(torno([[0, 0], [.25, 0], [.32, .28], [.33, .45], [.32, .6], [.25, .88], [0, .88]]), cal, .03, M), P(u(...[.14, .74].map(y => en(0, y, 0, toro(.29, .022))), en(0, .45, 0, toro(.328, .02))), '#6d6482', .018, O)]);
export const altavoz = () => listo([
  P(en(0, .7, 0, caja(.42, .7, .32, .04)), '#2b2140', .04), P(u(en(0, .44, .32, gira(90, 0, 0, toro(.28, .035))), en(0, 1.06, .32, gira(90, 0, 0, toro(.15, .028)))), '#7a45d6', .02, O), P(en(0, .44, .3, gira(90, 0, 0, tronco(.03, .26, .16, .01))), '#4a3a6e', .022), P(en(0, .44, .33, elip(.09, .09, .04)), '#1c0f28', .016), P(en(0, 1.06, .32, elip(.1, .1, .03)), '#4a3a6e', .016),
  P(esp(en(.18, 1.28, .32, elip(.045, .045, .03))), '#8dff9a', .012, { e: 1 }),
]);
export const mesa_dj = () => listo([
  P(en(0, .5, 0, caja(1.0, .5, .36, .05)), '#3a2a6e', .045), P(en(0, 1.02, 0, caja(1.06, .03, .42, .015)), '#86b4ec', .03, O), P(u(...[-.55, .55].map(x => en(x, 1.06, 0, cil(.018, .27, .008)))), '#1c0f28', .018, O), P(u(...[-.55, .55].map(x => en(x, 1.082, 0, cil(.004, .09, .003)))), '#ff5f98', .014), P(u(...cada(5, i => en(-.16 + i * .08, 1.065, .06, caja(.012, .012, .12, .004)))), '#ffc145', .01, { e: 1 }),
  P(en(0, .55, .37, placa([[0, .2], [.12, .06], [0, -.2], [-.12, .06]], .02)), '#ff5f98', .016), P(u(...[-.6, -.36, .36, .6].map(x => en(x, .55, .365, esf(.05)))), '#8dff9a', .016, { e: 1 }),
]);
export const bola = () => ({ partes: [P((x, y, z) => { const a = Math.atan2(x, z), b = Math.asin(Math.max(-1, Math.min(1, y / (Math.hypot(x, y, z) || 1)))), g = .012; return esf(.45)(x, y, z) + g * Math.max(0, .5 - Math.abs(Math.sin(a * 11))) + g * Math.max(0, .5 - Math.abs(Math.sin(b * 11))); }, (x, y, z) => mezc('#cfd6ff', '#8f9ae6', (Math.sin(Math.atan2(x, z) * 11) * Math.sin(y * 24) > 0 ? 1 : 0)), .02, { r: .15 }), P(cap([0, .44, 0], [0, 1.6, 0], .016), '#6d6482', .014)], ligero: .6, alto: 1.6, suelo: false, lim: [-.55, -.5, -.55, .55, 1.65, .55] });
export const butaca = () => listo([P(su(.04, en(0, .42, .02, caja(.25, .07, .24, .05)), en(0, .78, -.2, gira(-10, 0, 0, caja(.25, .36, .06, .06)))), '#a8325c', .026), P(u(...[1, -1].map(s => en(s * .3, .34, -.02, caja(.035, .34, .24, .025)))), osc, .026, M), P(u(...[1, -1].map(s => en(s * .3, .69, .02, caja(.045, .02, .22, .012)))), oro, .018, O)]);
export const cesto = () => listo([P(resta(.01, (x, y, z) => tronco(.32, .24, .31, .03)(x, y - .32, z) + .012 * Math.sin(Math.atan2(x, z) * 12) * Math.sin(y * 40), en(0, .4, 0, tronco(.3, .2, .27, .02))), '#c99a5b', .024), P((x, y, z) => en(0, .56, 0, elip(.26, .16, .26))(x, y + .03 * Math.sin(x * 20 + z * 13), z) * .7, '#8fd3ff', .024), P(tubo([[.1, .68, .1], [.24, .72, .16], [.33, .56, .2], [.34, .4, .21]], [.05, .05, .045, .05]), rojo, .018), P(tubo([[-.12, .68, .05], [-.28, .68, .12], [-.34, .48, .13]], [.06, .055, .05]), '#ffc145', .018)]);
export const espejo = () => listo([P(resta(.01, en(0, 1.0, 0, elip(.42, .86, .07)), en(0, 1.0, .08, elip(.33, .74, .08))), oro, .026, O), P(en(0, 1.0, .015, elip(.34, .75, .02)), '#9fb6e6', .028, { r: .12 }), P(u(...[1, -1].map(s => tubo([[s * .2, .02, .22], [s * .3, .3, .0], [s * .42, .9, -.05]], .035))), calo, .022, M)]);
export const biombo = () => listo([P(u(...[-1, 0, 1].map(i => en(i * .56, .95, i ? .1 : 0, gira(0, i * -24, 0, caja(.27, .93, .02, .012))))), '#4f7f86', .04), P(u(...[-1, 0, 1].map(i => en(i * .56, .95, i ? .1 : 0, gira(0, i * -24, 0, resta(.01, caja(.3, .96, .03, .015), caja(.23, .87, .05, .02)))))), oro, .03, O), P(en(0, 1.1, .03, su(.02, elip(.12, .16, .01), en(0, -.3, 0, cap([0, 0, 0], [.02, .2, 0], .02)))), '#e0567e', .018)]);
export const globo = () => listo([P(en(0, .92, 0, esf(.3)), (x, y, z) => mezc('#3f86a8', '#8dd06a', Math.sin(x * 11 + 1) * Math.sin(y * 9) * Math.cos(z * 10 + x * 4) > .12 ? 1 : 0), .024, O), P(u(en(0, .92, 0, gira(0, 0, 72, toro(.35, .018))), cap([0, .1, 0], [0, .58, 0], .035), en(0, .04, 0, tronco(.04, .26, .16, .015))), oro, .02, O)]);
export const calavera = () => listo([P(su(.03, resta(.012, en(0, .19, 0, elip(.14, .14, .16)), esp(en(.055, .19, .14, elip(.038, .042, .05))), en(0, .13, .16, elip(.018, .026, .03))), en(0, .07, .06, caja(.07, .045, .06, .03))), '#f3ead8', .015), P(u(...cada(5, i => en(-.05 + i * .025, .05, .122, caja(.009, .022, .008, .004)))), '#d8c9a8', .008), P(esp(en(.055, .185, .11, esf(.02))), verde, .009, { e: 1 })]);
export const planta = () => listo([P(en(0, .16, 0, tronco(.16, .15, .21, .02)), '#b9603c', .02), P(u(...cada(5, i => tubo([[0, .3, 0], [Math.sin(i * 1.26) * .16, .62, Math.cos(i * 1.26) * .16], [Math.sin(i * 1.26) * .42, .6 + .1 * (i % 2), Math.cos(i * 1.26) * .42]], [.03, .05, .012]))), '#3f9a5a', .02), P(tubo([[0, .3, 0], [.03, .7, 0], [0, 1.0, .06]], .035), '#3f9a5a', .018),
  P(resta(.012, en(0, 1.16, .1, elip(.19, .18, .19)), en(0, 1.14, .28, elip(.2, .05, .16))), '#d6447a', .02), P(u(...cada(7, i => { const t = (i - 3) * .42; return en(Math.sin(t) * .16, 1.18, .1 + Math.cos(t) * .165, gira(180, 0, 0, tronco(.025, .016, .002, .002))); })), '#fffdf6', .01)]);
// Tarta de boda con los novios encima. Nadie la ha cortado desde el patatús.
export const tarta = () => listo([
  P(su(.012, ...[[.13, .3, .13], [.37, .22, .11], [.58, .14, .1]].map(([y, r, h]) => en(0, y, 0, cil(h, r, .03)))), '#fff2e0', .02, M),
  P(u(...[[.23, .3], [.46, .22], [.66, .14]].flatMap(([y, r]) => cada(Math.round(r * 44), (i, _, n = Math.round(r * 44)) => en(Math.sin(i / n * 6.283) * r, y, Math.cos(i / n * 6.283) * r, esf(.026))))), '#ff9dbb', .013),
  P(u(...cada(9, i => en(Math.sin(i * .698) * .29, .05, Math.cos(i * .698) * .29, esf(.034)))), '#c86a8a', .015),
  P(en(-.055, .76, 0, su(.02, tronco(.075, .035, .02, .01), en(0, .11, 0, esf(.035)))), '#2b2140', .01), P(en(.055, .76, 0, su(.02, tronco(.075, .06, .02, .01), en(0, .11, 0, esf(.035)))), '#f4f0ff', .01),
  P(cil(.02, .4, .01), '#c4954a', .02, O),
]);
export const banera = () => listo([P(resta(.02, su(.03, en(0, .36, 0, caja(.42, .24, .72, .2)), en(0, .58, 0, caja(.44, .025, .75, .025))), en(0, .46, 0, caja(.35, .24, .64, .18))), '#fbf8ff', .032, { r: .3 }), P(u(...[1, -1].flatMap(s => [1, -1].map(t => en(s * .3, .07, t * .5, elip(.06, .08, .06))))), oro, .02, O), P(tubo([[0, .56, -.74], [0, .84, -.74], [0, .86, -.58], [0, .78, -.55]], .025), oro, .016, O)]);

// ---------- Objetos ----------
export const llave = () => ({ partes: [P(u(en(0, .3, 0, gira(90, 0, 0, toro(.075, .02))), cap([0, .23, 0], [0, 0, 0], .018), en(.04, .03, 0, caja(.04, .016, .012, .005)), en(.034, .085, 0, caja(.034, .014, .012, .005))), '#ffd257', .011, { r: .3 }), P(en(0, .3, .022, su(.01, esf(.022), esp(cap([0, 0, 0], [.03, .03, 0], .008)))), '#ff5f98', .008)], ligero: .7, alto: .4 });
export const cubo = () => ({ partes: [P(resta(.006, en(0, .17, 0, tronco(.17, .3, .235, .012)), en(0, .12, 0, tronco(.17, .282, .222, .01))), '#a9b6cf', .018, { r: .34, m: .1 }), P(u(en(0, .012, 0, toro(.3, .014)), en(0, .2, 0, toro(.268, .009)), en(0, .335, 0, toro(.232, .01))), '#8794b0', .012, { r: .34, m: .1 })], ligero: .8, alto: .4 });
export const tomate = () => ({ partes: [P(en(0, .1, 0, (x, y, z) => elip(.125, .1, .125)(x, y + .02 * Math.exp(-(x * x + z * z) * 260), z) * .85), '#e5402f', .013, { r: .3 }), P(en(0, .19, 0, u(...cada(5, i => { const t = i * 72 * G; return cap([0, 0, 0], [Math.sin(t) * .07, -.012, Math.cos(t) * .07], .012, .005); }), cap([0, 0, 0], [.01, .045, 0], .009))), '#4f9a46', .008)], ligero: .8, alto: .25 });
export const telefono = () => ({ partes: [P(su(.02, en(0, .07, 0, tronco(.07, .15, .1, .02)), en(0, .15, 0, caja(.05, .02, .04, .01))), '#b0263f', .014, { r: .3 }), P(en(0, .1, .11, gira(62, 0, 0, cil(.012, .075, .005))), crema, .01), P(u(...cada(8, i => { const t = i * 40 * G; return en(Math.sin(t) * .052, .1 + Math.cos(t) * .046 + .004, .122 + -Math.cos(t) * .024, esf(.011)); })), '#2b2140', .007), P(su(.02, tubo([[-.15, .2, 0], [-.08, .225, 0], [.08, .225, 0], [.15, .2, 0]], .026), esp(en(.155, .18, 0, elip(.045, .035, .045)))), '#8f1c33', .012, { r: .3 })], ligero: .8, alto: .3 });
export const microfono = () => listo([P(u(en(0, .015, 0, cil(.015, .16, .008)), cap([0, 0, 0], [0, 1.28, 0], .014)), '#6d6482', .014, O), P(u(cap([0, 1.28, 0], [0, 1.4, .1], .024, .03)), '#2b2140', .012), P(en(0, 1.45, .14, esf(.065)), '#cfd6ff', .011, { r: .25 })]);
export const recibo = () => ({ partes: [P((x, y, z) => papelito(x, y, z - .02 * Math.sin(y * 16)) * .8, '#fffaf0', .011), P(u(...[.24, .21, .18, .15].map((y, i) => en(-.01 * i, y, .008 + .02 * Math.sin(y * 16), caja(.06 - .008 * i, .005, .003, .002)))), '#6d6482', .006), P(en(0, .06, .006 + .02 * Math.sin(.96), caja(.065, .003, .003, .001)), rojo, .005)], ligero: .7, alto: .3 });
export const flecha = () => ({ partes: [P(placa([[0, .5], [.42, .04], [.18, .04], [.18, -.46], [-.18, -.46], [-.18, .04], [-.42, .04]], .06, .04), '#ffffff', .03)], alto: 1, suelo: false });
// Los brazos que se le caen a don Evaristo.
export const brazo_suelto = () => { const b = brazosDeEvaristo, A = brazos({ ...b, hombro: [0, 0, 0] }), n = A.length / 2; return { partes: [...A.slice(0, n).map(({ h, ...p }) => p), P(esf(.075), '#8ff0dc', .014, { r: .5 })], alto: .5, suelo: false, ligero: 1.2 }; };
export const calcetin = () => ({ partes: [P(su(.03, cap([0, .3, 0], [0, .1, 0], .055, .05), cap([0, .08, .01], [0, .055, .13], .055, .045)), (x, y) => (Math.floor(y * 22) % 2 ? '#ff5f98' : '#fff2da').match(/\w\w/g).map(v => parseInt(v, 16) / 255), .011)], ligero: .8, alto: .35 });
export const dentadura = () => ({ partes: [P(u(...[0, 1].map(k => en(0, .04 + k * .075, 0, inter(.008, toro(.075, .026), (x, y, z) => -z - .03)))), '#ff93ab', .009), P(u(...[0, 1].flatMap(k => cada(7, i => { const t = (i - 3) * 24 * G; return en(Math.sin(t) * .078, .066 + k * .026, Math.cos(t) * .078, caja(.012, .014, .01, .004)); }))), '#fffdf6', .006)], ligero: .8, alto: .2 });

// ---------- La calle ----------
// La casa de Doña Pura. El cristal de la ventana lo pone el juego, porque se enciende.
export const casita = () => {
  const pared = '#f0a9b8', blanco = '#fff3e2', teja = '#b8485c', x0 = 1.0, y0 = 1.85;
  const cuerpo = resta(.03, u(en(0, 1.55, 0, caja(2.5, 1.62, 1.5, .1)), en(0, 3.1, 0, placa([[-2.45, 0], [2.45, 0], [0, 1.5]], 1.42, .05))), en(x0, y0, 1.5, caja(.66, .56, .16, .04)), en(-1.4, 1.02, 1.52, caja(.47, .98, .1, .06)));
  return { ...listo([
    P(cuerpo, (x, y, z) => (y < .42 ? hex('#b98a94') : Math.abs(((y * 5.2) % 1 + 1) % 1 - .5) > .46 ? hex('#dd94a6') : hex(pared)), .06, M),
    P(u(...[-1, 1].map(s => en(s * 1.52, 3.86, 0, gira(0, 0, s * -31.5, su(.02, ...cada(5, i => en((i - 2) * .72, .03 * Math.sin(i * 9), 0, caja(.4, .085, 1.86, .05))))))), en(0, 4.74, 0, gira(90, 0, 0, cil(1.88, .13, .06)))), (x, y, z) => (Math.abs(((z * 1.9 + Math.floor(Math.abs(x) * 1.6) * .5) % 1 + 1) % 1 - .5) > .45 ? hex('#8f3348') : hex(teja)), .055, M),
    P(resta(.02, en(1.5, 4.55, -.5, caja(.3, .62, .3, .05)), en(1.5, 5.2, -.5, caja(.17, .3, .17, .03))), '#a8606a', .04, M), P(en(1.5, 5.1, -.5, caja(.36, .07, .36, .03)), blanco, .035, M),
    P(resta(.02, en(x0, y0, 1.53, caja(.8, .7, .07, .05)), en(x0, y0, 1.53, caja(.62, .52, .3, .03))), blanco, .03, M), P(u(en(x0, y0, 1.56, caja(.02, .55, .02, .008)), en(x0, y0, 1.56, caja(.64, .02, .02, .008))), blanco, .02, M),
    P(en(x0, y0 - .8, 1.68, caja(.82, .12, .17, .04)), '#9a5b3c', .03, M), P(u(...cada(9, i => en(x0 - .68 + i * .17, y0 - .6 + .03 * (i % 3), 1.68 + .05 * Math.sin(i * 5), esf(.085)))), (x) => hex(['#ffc145', '#ff6f8f', '#fff3e2'][Math.abs(Math.round(x * 5.9)) % 3]), .022), P(u(...cada(8, i => en(x0 - .6 + i * .17, y0 - .69, 1.7, esf(.07)))), '#5f9a55', .025),
    P(resta(.02, en(-1.4, 1.06, 1.53, caja(.58, 1.07, .08, .05)), en(-1.4, 1.0, 1.53, caja(.44, .97, .3, .03))), blanco, .03, M), P(resta(.012, en(-1.4, 1.0, 1.49, caja(.45, .98, .05, .02)), en(-1.4, 1.5, 1.55, caja(.26, .3, .03, .03)), en(-1.4, .62, 1.55, caja(.26, .34, .03, .03))), '#5b8f8a', .03, M), P(en(-1.07, 1.0, 1.57, esf(.05)), oro, .015, O),
    P(u(en(-1.4, .06, 1.95, caja(.75, .07, .4, .04)), en(-1.4, .14, 1.75, caja(.6, .08, .22, .04))), '#c9b8b0', .035, M), P(en(-1.4, .145, 2.12, caja(.42, .02, .22, .015)), '#a5483c', .02),
  ]), ligero: 1.4 };
};
export const arbol = () => ({ ...listo([
  P(su(.08, tubo([[0, 0, 0], [.05, .8, .03], [-.04, 1.7, 0]], [.2, .14, .11]), cap([0, 1.2, 0], [.45, 1.9, .1], .07, .05), en(.1, .02, .1, elip(.36, .1, .3))), '#7a5140', .05, M),
  P(su(.12, en(0, 2.7, 0, esf(.92)), en(.72, 2.35, .15, esf(.6)), en(-.7, 2.4, -.1, esf(.66)), en(.12, 3.4, -.05, esf(.62)), en(-.1, 2.3, .62, esf(.52))), (x, y, z) => mezc('#4f7f4a', '#a9bd62', Math.min(1, Math.max(0, (y - 1.9) / 2 + .16 * Math.sin(x * 7) * Math.sin(z * 6)))), .075),
]), ligero: 1.1 });
export const valla = () => ({ ...listo([
  P(u(...cada(5, i => en(-.88 + i * .44, .46 + .012 * Math.sin(i * 4), 0, gira(0, 0, 1.6 * Math.sin(i * 7), u(caja(.085, .44, .034, .015), en(0, .44, 0, gira(0, 0, 45, caja(.06, .06, .034, .012)))))))), '#fff3e2', .022, M),
  P(u(en(0, .3, -.055, caja(1.1, .05, .036, .01)), en(0, .66, -.055, caja(1.1, .05, .036, .01))), '#e9d3c4', .026, M),
]), ligero: 1.2 });
export const buzon = () => listo([
  P(en(0, .5, 0, caja(.045, .5, .045, .015)), '#7a5140', .02, M), P(u(en(0, 1.06, 0, caja(.14, .1, .24, .03)), en(0, 1.14, 0, gira(90, 0, 0, cil(.24, .14, .02)))), '#e5402f', .02, M),
  P(u(en(.155, 1.22, -.05, caja(.012, .11, .015, .006)), en(.155, 1.3, 0, caja(.012, .04, .06, .006))), '#ffc145', .012), P(en(0, 1.12, .245, caja(.08, .014, .008, .004)), '#3b1a2a', .008),
]);
