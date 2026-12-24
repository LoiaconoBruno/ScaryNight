import { P, u, su, resta, inter, encima, debajo, en, gira, esp, esc3, esf, elip, caja, cil, toro, cap, torno, placa, tubo, curva, poli, nube, azar, orienta, ojo, mano, brazo, mueve, sobre, zona, casc, mezc, paso, G } from '../formas.mjs';
import { hueso, brazos, repartir, cuerpo } from '../articulado.mjs';
export default ({ juego } = {}) => {
  const piel = '#e8a578', nar = '#ff8420', crema = '#fff0d6', jean = '#565a82', bota = '#d9953f', cuero = '#7a4526', ama = '#ffd33d', big = '#53291f', A = [], a = (...p) => A.push(...p.flat());
  // piernas cortas y botas
  a(P(su(.06, esp(tubo([[.15, .66, 0], [.165, .4, .02], [.17, .16, 0]], [.15, .118, .108])), en(0, .66, -.01, elip(.3, .13, .25))), jean, .022), P(esp(en(.17, .17, 0, toro(.1, .024))), '#6b75ad', .014));
  a(P(esp(en(.178, 0, .06, encima(.03, su(.05, en(0, .075, .02, elip(.1, .078, .16)), en(-.005, .13, -.06, elip(.09, .08, .085)))))), bota, .017), P(esp(en(.176, .026, .066, esc3(1, 1, 1.66, cil(.026, .11, .014)))), cuero, .016));
  // barriga
  const tronco_ = su(.12, esc3(1, 1, .9, torno([[0, .62], [.24, .63], [.31, .72], [.325, .88], [.3, 1.04], [.265, 1.16], [.17, 1.27], [0, 1.31]])), en(0, .86, .12, elip(.27, .22, .23)));
  a(P(tronco_, crema, .022));
  a(P(u(...[.8, .93, 1.06, 1.17].map(y => en(...sobre(tronco_, 0, y, .002), elip(.014, .014, .007)))), '#c9a77c', .008));
  // chaleco reflectante
  const abre = (x, y, z) => Math.max(Math.abs(x) - .1 + (y > 1.05 ? (y - 1.05) * .25 : 0), -z), chal = (x, y, z) => Math.max(tronco_(x, y, z) - .02, .72 - y, y - 1.262, -abre(x, y, z), .1 - Math.hypot(Math.abs(x) - .33, y - 1.13));
  a(P(chal, nar, .0135));
  a(P(inter(.008, infla2(chal, .009), (x, y) => Math.abs(y - .86) - .032), '#fffbe0', .0095, { r: .35 }), P(inter(.008, infla2(chal, .009), (x, y) => Math.max(Math.abs(Math.abs(x) - .185) - .03, .9 - y)), '#fffbe0', .0095, { r: .35 }));
  function infla2(f, g) { return (x, y, z) => f(x, y, z) - g; }
  // cinturón con herramientas
  a(P(zona(tronco_, (x, y) => Math.abs(y - .695) - .034, .02, .012), cuero, .015), P(en(0, .695, .335, caja(.05, .04, .014, .01)), ama, .011, { r: .35 }));
  a(P(en(-.3, .62, .1, gira(0, -50, 0, caja(.07, .09, .035, .015))), cuero, .014), P(cap([-.335, .62, .15], [-.35, .84, .16], .016), '#d8402f', .01), P(cap([-.29, .64, .17], [-.29, .8, .18], .012), '#c9c3d6', .009));
  // cabeza con papada
  const cara = su(.09, en(0, 1.52, .02, elip(.205, .2, .195)), en(0, 1.385, .045, elip(.195, .11, .165)));
  a(P(su(.03, cara, cap([0, 1.22, 0], [0, 1.38, .01], .13), en(0, 1.495, .24, elip(.062, .055, .07)), esp(en(.212, 1.5, 0, elip(.034, .06, .045)))), (x, y, z) => mezc('#f0775a', piel, paso(.04, .1, Math.hypot(x, y - 1.49, (z - .28) * .8))), .015));
  a(ojo(.09, 1.565, .165, .06, { p: .5, mira: [-.42, .02], par: .22, piel: '#d9925f', ladeo: 6 }), ojo(-.09, 1.565, .165, .06, { p: .5, mira: [-.42, .02], par: .36, aba: .14, piel: '#d9925f', ladeo: -6 }));
  const B = (x, y, d = .006) => sobre(cara, x, y, d);
  a(P(u(tubo([B(.04, 1.635), B(.095, 1.655), B(.155, 1.628)], [.014, .022, .012]), tubo([B(-.04, 1.622), B(-.095, 1.628), B(-.155, 1.612)], [.014, .022, .012])), big, .012));
  // bigotazo
  const med = s => tubo([[.0, 1.448, .235], [.05 * s, 1.44, .245], [.12 * s, 1.415, .22], [.185 * s, 1.435, .17], [.2 * s, 1.475, .155]], [.03, .04, .034, .02, .006]);
  a(P(su(.02, med(1), med(-1)), big, .012), P(en(...B(0, 1.375, -.004), elip(.035, .012, .01)), '#8c3030', .008));
  // casco con antena parabólica
  a(mueve([
    P(encima(1.615, en(0, 1.615, .005, elip(.235, .21, .235))), '#fff6e6', .017), P(en(0, 1.622, .035, esc3(1, 1, 1.12, cil(.013, .262, .012))), '#fff6e6', .016),
    P(inter(.01, en(0, 1.615, .005, elip(.25, .226, .25)), (x, y, z) => Math.max(Math.abs(x) - .035, 1.64 - y, z > 0 ? 1.802 - y : -9)), nar, .014),
    ...[[.034, 0], [.066, .008], [.098, .016]].map(([r, d], i) => P(en(...[0, 1.675, .235], gira(-22, 0, 0, inter(.004, gira(90, 0, 0, toro(r, .0105)), (x, y) => Math.abs(x) - y - .002))), '#e5402f', .007)), P(en(0, 1.678, .242, esf(.0125)), '#e5402f', .007),
    P(cap([.05, 1.8, -.03], [.085, 1.93, -.04], .016), '#b9b2c6', .011),
    P(en(.1, 2.0, -.02, gira(-58, 22, 0, resta(.01, en(0, .03, 0, inter(.01, elip(.165, .1, .165), (x, y) => y + .005)), en(0, .05, 0, elip(.146, .096, .146))))), '#efe9f5', .0095),
    P(cap([.095, 1.965, -.0], [.045, 2.05, .13], .008), '#b9b2c6', .008), P(en(.045, 2.05, .132, esf(.022)), '#e5402f', .01, { e: .7 }),
  ], { c: [0, 1.6, 0], g: [0, 0, -4] }));
  if (juego) {
    const brazo = { hombro: [.275, 1.12, 0], lu: .23, lf: .21, manga: crema, piel, corta: .5, r: [.1, .088, .08], tam: 1.18, rp: .056 }, talla = { cuello: 1.285, cintura: .84, ingle: .64, rodilla: .38, pierna: .16 };
    a(hueso('cadera', P(u(...[[.1, .02], [.088, .02], [.112, .018]].map(([R, r], i) => en(.3 + i * .014, .6, -.05, gira(0, 0, 84 + i * 4, toro(R, r))))), ama, .013)));
    a(hueso('torso', P(en(...sobre(chal, .2, 1.02, .008), gira(-6, 14, 6, caja(.05, .066, .005, .004))), '#fffaf0', .009), P(en(...sobre(chal, .2, 1.04, .015), gira(-6, 14, 6, caja(.026, .026, .004, .003))), nar, .007)));
    return { nombre: 'ramirez', partes: [...A, ...brazos(brazo)], huesos: cuerpo({ ...talla, brazo }), reparte: repartir(talla), alto: 1.75 };
  }
  // brazo que busca señal con el router
  a(brazo([-.29, 1.13, 0], [-.55, 1.06, .05], [-.52, 1.36, .16], { t: .42, manga: crema, piel, rm: [.105, .09], rb: [.064, .05] }));
  a(P(orienta([-.52, 1.355, .165], [.0, .45, 1], [0, 1, -.45], mano('abierta', 1, 1.2)), piel, .012));
  a(mueve([
    P(caja(.17, .03, .11, .016), '#2b2140', .013), P(en(0, .0315, 0, caja(.12, .003, .07, .002)), '#44355f', .012),
    P(u(...[-.1, -.06, -.02].map(x => en(x, .0, .111, esf(.0105)))), '#8dff9a', .007, { e: 1.6 }), P(en(.02, 0, .111, esf(.0105)), '#ff6a4d', .007, { e: 1.6 }),
    P(u(...[[-.14, -14], [-.05, -4], [.05, 4], [.14, 14]].map(([x, g]) => en(x, .02, -.09, gira(0, 0, -g, cap([0, 0, 0], [0, .23, 0], .014, .011))))), '#2b2140', .011),
  ], { p: [-.51, 1.5, .29], g: [8, 14, 10] }));
  // rollo de cable y enchufe
  const bob = [[.27, .024], [.245, .022], [.285, .022], [.262, .026]];
  a(P(u(...bob.map(([R, r], i) => en(.3 + (i - 1.5) * .022, 1.0, .01, gira(0, 0, 90 - 6 + i * 3, gira(0, i * 20, 0, esc3(1, 1, .9, toro(R, r))))))), ama, .013));
  a(brazo([.29, 1.13, 0], [.56, .95, .06], [.46, .86, .32], { t: .42, manga: crema, piel, rm: [.105, .09], rb: [.064, .05] }));
  a(P(orienta([.458, .86, .325], [-.3, .15, 1], [-.9, .1, -.3], mano('puño', 1, 1.15)), piel, .012));
  a(P(tubo([[.33, .74, .06], [.42, .58, .2], [.44, .66, .36], [.42, .8, .4], [.41, .93, .42]], .017), ama, .011), P(en(.408, .985, .425, caja(.026, .045, .02, .006)), '#dff2f0', .009, { r: .2 }), P(u(...[-.012, 0, .012].map(x => en(.408 + x, 1.03, .432, caja(.003, .014, .008, .001)))), '#f2b83f', .005));
  // tarjeta de visita con foto
  a(P(en(...sobre(chal, .2, 1.02, .008), gira(-6, 14, 6, caja(.05, .066, .005, .004))), '#fffaf0', .009), P(en(...sobre(chal, .2, 1.04, .015), gira(-6, 14, 6, caja(.026, .026, .004, .003))), nar, .007));
  return { partes: A, alto: 1.75 };
};
