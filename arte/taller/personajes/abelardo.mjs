import { P, u, su, resta, inter, encima, debajo, en, gira, esp, esc3, esf, elip, caja, cil, toro, cap, torno, tronco, placa, tubo, curva, poli, nube, azar, orienta, ojo, mano, brazo, mueve, sobre, zona, casc, mezc, mez, paso, G } from '../formas.mjs';
import { hueso } from '../articulado.mjs';
export default ({ juego } = {}) => {
  const piel = '#cbb8e0', oro = '#c79a45', orob = '#e8c676', osc = '#8a6428', frac = '#4a3a7d', blanco = '#f4efff', pelo = '#efeaf8', A = [], a = (...p) => A.push(...p.flat()), M = { r: .38, m: .12 };
  const b = (h, ...p) => a(hueso(h, ...p));
  const Y = .98; // centro del cuadro
  const aro = (x, y, z) => { const e = Math.max(Math.abs(x) / .545, Math.abs(y - Y) / .70); return e; };
  // marco barroco: tres molduras
  const marco = (w, h, t, r) => (x, y, z) => { const p = Math.max(Math.abs(x) - w, 0), q = Math.max(Math.abs(y - Y) - h, 0); const d = (p > 0 && q > 0) ? Math.hypot(p, q) : Math.max(Math.abs(x) - w, Math.abs(y - Y) - h); return Math.hypot(d, z - t) - r; };
  a(P(u(marco(.49, .65, .02, .062), marco(.42, .58, .035, .03)), oro, .017, M), P(marco(.555, .715, .0, .03), osc, .014, M));
  a(P(u(...[1, -1].flatMap(s => [1, -1].map(t => en(.52 * s, Y + .68 * t, .05, su(.03, esf(.06), ...[0, 1, 2, 3, 4].map(i => { const g = (i * 45 - 90 + 45) * G; return en(Math.sin(g) * .075 * s, Math.cos(g) * .075 * t, 0, esf(.036)); })))))), orob, .012, M));
  a(P(u(...[1, -1].flatMap(s => [-.4, -.2, 0, .2, .4].map(d => en(.49 * s, Y + d, .078, elip(.02, .05, .016)))), ...[1, -1].flatMap(t => [-.3, -.15, .15, .3].map(d => en(d, Y + .65 * t, .078, elip(.045, .018, .016))))), orob, .01, M));
  // remate: un murciélago dorado con corona
  a(P(en(0, Y + .752, .04, caja(.13, .022, .035, .012)), oro, .012, M), P(en(0, Y + .8, .04, su(.02, elip(.05, .06, .045), ...[1, -1].map(s => en(.105 * s, .01, 0, gira(0, 0, 14 * s, ala(s)))), ...[1, -1].map(s => cap([.025 * s, .04, 0], [.036 * s, .085, 0], .016, .004)))), orob, .011, M), P(u(...[1, -1].map(s => en(.018 * s, Y + .81, .083, esf(.009)))), '#3a2566', .006));
  function ala(s) { const p = poli([[-.07 * s, .035], [.02 * s, .07], [.115 * s, .035], [.09 * s, -.02], [.05 * s, .0], [.01 * s, -.035], [-.03 * s, -.005], [-.07 * s, -.03]]); return (x, y, z) => { const d = p(x, y) + .01, e = Math.abs(z) - .012; return Math.min(Math.max(d, e), 0) + Math.hypot(Math.max(d, 0), Math.max(e, 0)) - .01; }; }
  a(P(en(0, Y - .755, .085, caja(.17, .042, .014, .01)), orob, .011, M), P(u(en(-.07, Y - .745, .1, caja(.055, .007, .004, .003)), en(.055, Y - .745, .1, caja(.075, .007, .004, .003)), en(0, Y - .768, .1, caja(.09, .005, .004, .003))), osc, .005));
  // lienzo
  a(P(en(0, Y, .0, caja(.43, .59, .012, .004)), (x, y) => mezc('#3d8168', '#173a3f', paso(.1, .62, Math.hypot(x * 1.25, y - Y - .12))), .02));
  a(P(en(0, Y, -.052, caja(.5, .66, .012, .008)), '#6e4a2a', .02), P(u(en(0, Y + .3, -.066, caja(.47, .035, .008, .006)), en(0, Y - .3, -.066, caja(.47, .035, .008, .006))), '#8a6035', .014));
  // busto que sale del lienzo
  const cuerpo = inter(.01, su(.06, en(0, .52, .03, elip(.37, .3, .19)), en(0, .74, .03, elip(.2, .12, .13))), (x, y, z) => Math.max(-z, Math.abs(x) - .405, Y - .575 - y));
  a(P(cuerpo, frac, .017));
  a(P(u(...[1, -1].map(s => en(.105 * s, .7, .19, gira(-18, 0, 24 * s, caja(.045, .15, .012, .01))))), '#2f2358', .012));
  a(P(su(.02, en(0, .8, .15, elip(.075, .05, .05)), en(0, .72, .2, elip(.062, .06, .04)), en(0, .64, .215, elip(.05, .06, .035))), blanco, .011), P(en(0, .775, .215, gira(0, 45, 0, caja(.016, .02, .016, .005))), '#7dffc0', .007, { e: .7 }));
  const cara = su(.08, en(0, 1.14, .14, elip(.175, .185, .17)), en(0, 1.0, .17, elip(.145, .1, .14))), B = (x, y, d = .003) => sobre(cara, x, y, d), cab = [], c = (...p) => cab.push(...p.flat());
  c(P(su(.03, cara, cap([0, .8, .1], [0, .98, .12], .075), su(.02, tubo([[0, 1.165, .29], [0, 1.13, .37], [0, 1.075, .395]], [.03, .042, .046]), en(0, 1.065, .36, elip(.05, .03, .04))), esp(en(.18, 1.09, .1, elip(.03, .055, .04)))), (x, y, z) => mezc('#e08fb0', piel, paso(.04, .1, Math.min(Math.hypot(x, y - 1.07, (z - .4) * .8), 9))), .013));
  c(ojo(.074, 1.16, .272, .048, { p: .5, mira: [-.1, -.1], par: .5, piel: '#a894cc', ladeo: 5 }), ojo(-.076, 1.165, .272, .054, { p: .46, mira: [.1, -.1], par: .2, piel: '#a894cc', ladeo: 3 }));
  c(P(en(-.077, 1.163, .325, gira(90, 0, 0, toro(.062, .0085))), orob, .008, { r: .25, m: .1 }), P(en(-.077, 1.163, .325, gira(90, 0, 0, cil(.004, .058, .003))), '#e6fff6', .012, { r: .05, a: .12 }), P(tubo([[-.135, 1.14, .32], [-.17, 1.02, .3], [-.16, .88, .22], [-.13, .76, .19]], .005), orob, .006));
  c(P(tubo([B(.03, 1.232), B(.075, 1.236), B(.125, 1.21)], [.012, .018, .007]), pelo, .01), P(tubo([B(-.035, 1.265), B(-.085, 1.3), B(-.135, 1.262)], [.012, .018, .007]), pelo, .01));
  // bigote, patillas y mechones
  const big = s => tubo([[0, 1.022, .325], [.055 * s, 1.02, .325], [.115 * s, 1.0, .285], [.155 * s, 1.025, .25], [.15 * s, 1.06, .25]], [.024, .03, .024, .014, .004]);
  c(P(su(.015, big(1), big(-1)), pelo, .01), P(tubo([B(-.035, .965, .004), B(.0, .957, .004), B(.05, .972, .004), B(.075, .99, .002)], [.006, .01, .009, .005]), '#5a2c66', .007));
  const r = azar(4), R = []; for (const s of [1, -1]) for (let i = 0; i < 26; i++) { const t = i / 25, c0 = [s * (.165 + r() * .045), .98 + t * .22 + r() * .02, .11 + (r() - .5) * .1 - t * .03]; const q = .036 + r() * .018; R.push({ f: en(...c0, esf(q)), c: c0, r: q }); }
  c(P(nube(R), pelo, .012), P(u(tubo([[0, 1.3, .1], [.01, 1.36, .12], [.05, 1.39, .14]], [.02, .013, .003]), tubo([[-.015, 1.3, .1], [-.03, 1.37, .1], [-.02, 1.41, .12]], [.02, .012, .003])), pelo, .008));
  b('cabeza', mueve(cab, { c: [0, .95, .12], g: [0, 0, 7] }));
  // acodado en el marco, con la mejilla en el puño
  a(brazo([.28, .62, .16], [.36, .4, .33], [.25, .72, .36], { t: .86, manga: frac, piel, rm: [.085, .066], rb: [.04, .038], puño: blanco }));
  a(P(orienta([.245, .74, .355], [-.35, 1, -.1], [-.5, -.1, -1], mano('puño', -1, 1.12)), piel, .011));
  // y la otra mano por fuera, con una copa
  b('brazoD', brazo([-.29, .6, .16], [-.42, .47, .3], [-.47, .66, .42], { t: .8, manga: frac, piel, rm: [.085, .064], rb: [.04, .038], puño: blanco }));
  b('brazoD', P(orienta([-.473, .675, .43], [-.1, 1, .25], [.4, .1, 1], mano('agarre', 1, 1.08)), piel, .011));
  b('brazoD', P(en(-.475, .8, .52, resta(.006, torno([[0, .0], [.03, .01], [.062, .06], [.06, .12], [.052, .15], [0, .15]]), en(0, .016, 0, torno([[0, .0], [.022, .005], [.053, .05], [.051, .11], [.045, .16], [0, .16]])))), '#dff5ff', .0062, { r: .06, a: .28 }), P(en(-.475, .8, .52, torno([[0, .018], [.028, .022], [.05, .06], [.049, .088], [0, .088]])), '#c0359a', .008, { r: .15, e: .25 }), P(u(cap([-.475, .72, .52], [-.475, .81, .52], .008), en(-.475, .712, .52, cil(.005, .045, .003))), '#dff5ff', .008, { r: .1 }));
  return { partes: A, suelo: false, alto: 1.7, ...(juego && { huesos: { marco: [null, [0, 0, 0]], cabeza: ['marco', [0, .95, .12]], brazoD: ['marco', [-.29, .6, .16]] }, reparte: () => [['marco', 1]] }) };
};
