import { P, u, su, resta, inter, encima, debajo, en, gira, esp, esc3, esf, elip, caja, cil, toro, cap, torno, placa, tubo, tira, nube, azar, orienta, ojo, mano, brazo, mueve, sobre, zona, mezc, paso, G } from '../formas.mjs';
import { hueso, brazos, repartir, cuerpo } from '../articulado.mjs';
export default ({ juego } = {}) => {
  const piel = '#eba97c', rojo = '#e5402f', osc = '#a92730', crema = '#fff2da', pant = '#40365c', pelo = '#5a2d22', A = [], a = (...p) => A.push(...p.flat());
  // piernas largas y zapatillas grandes
  const pierna = s => tubo([[.1 * s, .8, 0], [.125 * s, .45, .025], [.135 * s, .13, 0]], [.1, .078, .07]);
  a(P(su(.05, pierna(1), pierna(-1), en(0, .82, 0, elip(.185, .12, .15))), pant, .022));
  a(P(esp(en(.15, 0, .055, encima(.025, su(.05, en(0, .06, .02, elip(.085, .075, .15)), en(-.005, .12, -.05, elip(.07, .07, .075)))))), crema, .016));
  a(P(esp(en(.147, .024, .062, esc3(1, 1, 1.78, cil(.024, .096, .014)))), rojo, .015));
  // campera
  const torso = esc3(1, 1, .84, torno([[0, .77], [.17, .775], [.215, .8], [.2, .9], [.19, 1.02], [.205, 1.13], [.17, 1.23], [.07, 1.285], [0, 1.29]]));
  a(P(torso, rojo, .02), P(zona(torso, (x, y) => Math.abs(y - 1.02) - .03), crema, .013), P(zona(torso, (x, y) => y - .832, .007), osc, .013));
  a(P(en(0, 1.265, .0, gira(10, 0, 0, toro(.085, .032))), osc, .014));
  a(P(en(0, 1.0, .168, caja(.007, .2, .012, .004)), osc, .012));
  // cabeza
  const nariz = [0, 1.475, .245], cara = su(.09, en(0, 1.52, .0, elip(.2, .235, .2)), en(0, 1.37, .045, elip(.135, .1, .13)));
  a(P(su(.03, cap([0, 1.22, 0], [0, 1.36, .01], .062), cara, en(...nariz, elip(.052, .047, .075)), esp(en(.205, 1.48, -.01, elip(.032, .058, .042)))), (x, y, z) => mezc('#ea7f5f', piel, paso(.035, .085, Math.hypot(x, y - 1.475, (z - .28) * .8))), .014));
  a(ojo(.078, 1.55, .158, .072, { par: .42, aba: .12, mira: [-.12, -.12], p: .46, piel: '#d98f63', ladeo: -7 }), ojo(-.078, 1.55, .158, .072, { par: .46, aba: .12, mira: [.0, -.12], p: .46, piel: '#d98f63', ladeo: 7 }));
  const B = (x, y) => sobre(cara, x, y, .002);
  a(P(tubo([B(-.052, 1.392), B(-.01, 1.398), B(.03, 1.39), B(.066, 1.366)], [.008, .011, .011, .007]), '#7a2a2c', .008));
  a(P(tubo([B(.066, 1.35), B(.076, 1.366), B(.078, 1.385)], [.004, .006, .004]), '#c97b55', .006));
  // rizos
  const r = azar(7), R = []; for (let i = 0; i < 70; i++) { const t = (75 + r() * 210) * G, y = 1.44 + r() * .18, q = .035 + r() * .02, c = [Math.sin(t) * .205, y, Math.cos(t) * .205]; if (c[2] > .06) continue; R.push({ f: en(...c, esf(q)), c, r: q }); }
  a(P(nube(R), pelo, .016));
  // gorra torcida
  const copa = encima(1.6, en(0, 1.6, -.005, elip(.226, .2, .23)));
  a(mueve([
    P(copa, rojo, .017), P(zona(copa, (x, y, z) => Math.max(Math.abs(x) - .1 - (1.8 - y) * .1, .03 - z), .004), crema, .011),
    P(en(0, 1.612, .235, gira(9, 0, 0, inter(.01, elip(.165, .03, .17), (x, y) => Math.abs(y) - .012))), osc, .014),
    P(en(0, 1.803, 0, esf(.02)), osc, .01),
    P(en(0, 1.7, .213, gira(-24, 0, 0, placa([[-.045, .035], [.045, .035], [0, -.05]], .012, .008))), '#f7b733', .009),
    P(en(0, 1.7, .213, gira(-24, 0, 0, u(en(-.015, .015, .012, elip(.011, .011, .006)), en(.017, .018, .012, elip(.011, .011, .006)), en(.002, -.014, .012, elip(.01, .01, .006))))), rojo, .006),
  ], { c: [0, 1.6, 0], g: [-4, 14, 5] }));
  // la mochila enorme
  const cubo = en(0, 1.2, -.36, caja(.3, .32, .2, .035));
  a(hueso('torso', P(cubo, rojo, .026), P(zona(cubo, (x, y) => 1.415 - y, .005), osc, .02), P(zona(cubo, (x, y) => Math.abs(y - 1.05) - .024), crema, .014)));
  a(hueso('torso', P(en(0, 1.42, -.36, caja(.307, .012, .207, .01)), crema, .02)));
  if (juego) {
    const brazo = { hombro: [.175, 1.17, 0], lu: .22, lf: .2, manga: rojo, piel, corta: .62, puño: osc }, talla = { cuello: 1.285, cintura: .98, ingle: .8, rodilla: .45, pierna: .11 };
    return { nombre: 'beto', partes: [...A, ...brazos(brazo)], huesos: cuerpo({ ...talla, brazo }), reparte: repartir(talla) };
  }
  a(P(esp(tubo([[.13, 1.27, -.17], [.145, 1.27, .03], [.15, 1.12, .165], [.17, .95, .12], [.18, .9, -.15]], .02)), pant, .014));
  // brazo con la caja de pizza en alto
  a(brazo([-.185, 1.17, 0], [-.41, .99, .05], [-.4, 1.16, .2], { t: .45 }));
  a(P(orienta([-.4, 1.165, .205], [.05, .12, 1], [0, 1, -.1], mano('abierta', 1, 1.05)), piel, .012));
  a(mueve([
    P(caja(.215, .024, .215, .006), (x, y, z) => (Math.abs(y) < .003 ? '#c9a36a' : crema), .013),
    P(en(0, .026, 0, cil(.004, .12, .002)), rojo, .01),
    P(en(0, .031, .0, gira(90, 0, 0, placa([[-.06, -.05], [.06, -.05], [0, .07]], .005, .003))), '#f7b733', .008),
  ], { p: [-.4, 1.245, .33], g: [4, 18, -5] }));
  // brazo con el recibo interminable
  a(brazo([.185, 1.17, 0], [.37, 1.0, .1], [.31, 1.06, .33], { t: .45 }));
  a(P(orienta([.31, 1.06, .335], [-.05, .05, 1], [0, -1, .15], mano('pinza', 1, 1.05)), piel, .012));
  a(P(en(.3, 0, 0, tira([[.44, 1.1], [.5, 1.06], [.5, .8], [.47, .5], [.51, .2], [.5, .06], [.56, .012], [.66, .012], [.74, .05], [.73, .13], [.66, .13], [.65, .07]], .062, .0065)), (x, y, z) => (Math.abs(x - .3) < .045 && y < 1.0 && (y * 34 % 1) < .34 ? '#8d86a0' : '#fffaf0'), .009));
  return { partes: A };
};
