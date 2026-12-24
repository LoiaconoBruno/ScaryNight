import { P, u, su, resta, inter, encima, debajo, en, gira, esp, esc3, esf, elip, caja, cil, toro, cap, torno, tronco, placa, tubo, curva, poli, nube, azar, orienta, ojo, mano, brazo, mueve, sobre, zona, casc, mezc, mez, paso, G } from '../formas.mjs';
import { hueso, busto, tronco as losHuesos, porLado } from '../articulado.mjs';
import { sapo } from './sapo.mjs';
export default ({ juego } = {}) => {
  const piel = '#9ccb62', pielo = '#7fae4b', tun = '#6d3fae', tuno = '#4d2a86', cue = '#f6f0ff', som = '#3b2566', pelo = '#d8dfc4', verde = '#2fae7a', A = [], a = (...p) => A.push(...p.flat());
  const b = (h, ...p) => a(hueso(h, ...p));
  // túnica de coro con pliegues
  const base = torno([[0, .015], [.4, .015], [.45, .05], [.4, .3], [.31, .62], [.235, .92], [.2, 1.12], [.185, 1.27], [.1, 1.38], [0, 1.4]]);
  const tunica = (x, y, z) => { const t = Math.atan2(x, z), k = paso(1.15, .1, y); return (base(x, y, z) - k * (.02 * Math.sin(t * 11) + .008 * Math.sin(t * 23 + 1))) * .88; };
  a(P(tunica, tun, .021), P(zona(tunica, (x, y) => y - .085, .008), '#ffd76a', .017, { r: .4 }));
  a(P(esp(en(.13, .02, .4, elip(.07, .06, .12))), '#2a1b45', .015));
  // esclavina blanca y lazo
  const capa = torno([[.05, 1.43], [.13, 1.4], [.23, 1.27], [.33, 1.06], [.345, 1.05], [.31, 1.06], [.21, 1.25], [.11, 1.37], [.05, 1.4]]);
  a(P((x, y, z) => { const t = Math.atan2(x, z); return infla1(capa, .009)(x, y + .02 * Math.abs(Math.sin(t * 6)) * paso(1.3, 1.05, y), z) * .85; }, cue, .014));
  function infla1(f, g) { return (x, y, z) => f(x, y, z) - g; }
  a(P(u(en(.075, 1.3, .215, gira(0, 14, 24, elip(.085, .045, .03))), en(-.075, 1.3, .215, gira(0, -14, -24, elip(.085, .045, .03))), tubo([[.01, 1.29, .23], [.05, 1.17, .28], [.07, 1.05, .315]], [.02, .03, .012]), tubo([[-.01, 1.29, .23], [-.06, 1.18, .28], [-.09, 1.08, .31]], [.02, .03, .012]), en(0, 1.3, .235, esf(.032))), verde, .011));
  // cuello y cabeza: mandíbula larga y boca cantando
  const cx = .03, boca = en(0, 1.6, .2, elip(.066, .095, .15)), craneo = su(.07, en(0, 1.78, .03, elip(.175, .165, .17)), en(0, 1.62, .07, elip(.13, .14, .13)), cap([0, 1.5, .1], [0, 1.455, .2], .075, .036), esp(en(.095, 1.7, .13, elip(.055, .045, .05))));
  a(P(su(.03, resta(.018, craneo, boca), cap([0, 1.34, -.01], [0, 1.6, .02], .062), esp(gira1()), cap([-.022, 1.425, .222], [-.028, 1.4, .235], .005, .002)), (x, y, z) => mezc('#d9b45c', piel, paso(.03, .08, Math.hypot(Math.abs(x) - .1, y - 1.695, (z - .18) * .8))), .013));
  function gira1() { return en(.17, 1.75, 0, gira(0, 0, -52, tronco(.07, .035, .004, .004))); }
  a(P(inter(.01, infla1(craneo, -.012), infla1(boca, .012)), '#5a1738', .011), P(en(0, 1.548, .185, elip(.045, .025, .07)), '#e0567e', .009), P(u(en(.026, 1.678, .222, gira(8, 0, 0, caja(.016, .022, .009, .006))), en(-.03, 1.526, .222, caja(.013, .02, .009, .006))), '#fff6cf', .007));
  const B = (x, y, d = .003) => sobre(craneo, x, y, d);
  a(P(su(.012, u(tubo([[0, 1.765, .175], [0, 1.775, .28], [0, 1.735, .37], [0, 1.665, .4]], [.036, .044, .032, .014])), en(.012, 1.782, .33, esf(.02))), (x, y, z) => mezc('#e0795a', piel, paso(.24, .38, .62 - z - (y - 1.7) * .4)), .01));
  a(P(u(cap([.014, 1.8, .335], [.024, 1.825, .345], .0035, .001), cap([.006, 1.802, .335], [.0, 1.828, .34], .0035, .001)), som, .005));
  a(ojo(.082, 1.79, .15, .062, { p: .4, mira: [.05, -.05], blanco: '#fff3a8', piel: pielo, par: .08, ladeo: -10 }), ojo(-.082, 1.785, .15, .055, { p: .44, mira: [.15, -.05], blanco: '#fff3a8', piel: pielo, par: .52, aba: .22, ladeo: 12 }));
  a(P(u(tubo([[.03, 1.86, .19], [.085, 1.9, .185], [.15, 1.885, .13]], [.012, .019, .007]), tubo([[-.03, 1.835, .195], [-.085, 1.845, .19], [-.15, 1.855, .13]], [.012, .019, .007])), pelo, .01));
  // pelo ondulado
  const mechon = (s, x0, d, f) => tubo(Array.from({ length: 8 }, (_, i) => { const t = i / 7; return [s * (x0 + d * t + .035 * Math.sin(t * 9 + f)), 1.85 - t * .68, .03 - .05 * t + .03 * Math.cos(t * 9 + f)]; }), [.045, .05, .046, .044, .04, .034, .024, .006], 4);
  a(P(u(...[1, -1].flatMap(s => [mechon(s, .165, .1, 0), mechon(s, .15, .05, 2), mechon(s, .12, .16, 4)]), en(0, 1.72, -.09, elip(.17, .2, .12)), ...[-.09, 0, .09].map((x, i) => tubo(Array.from({ length: 7 }, (_, k) => [x + .03 * Math.sin(k + i * 2), 1.7 - k * .11, -.16 - .02 * k]), [.07, .07, .065, .055, .045, .03, .006], 4))), pelo, .015));
  // sombrero torcido
  a(mueve([
    P((x, y, z) => { const r = Math.hypot(x, z); return elip(.43, .046, .41)(x, y - 1.9 + r * r * .28 - .02 * Math.sin(Math.atan2(z, x) * 3), z) * .8; }, som, .015),
    P(tubo([[0, 1.9, -.01], [0, 2.02, -.02], [.0, 2.16, -.03], [.05, 2.31, -.04], [.16, 2.41, -.05], [.28, 2.41, -.04], [.36, 2.34, -.02]], [.205, .175, .135, .098, .062, .036, .014], 6), som, .017),
    P((x, y, z) => { const f = tubo2(x, y, z) - .012; return Math.max(f, Math.abs(y - 1.96 - x * .06) - .032); }, verde, .013), P(en(0, 1.965, .19, gira(-10, 0, 0, resta(.004, caja(.05, .045, .012, .01), caja(.03, .025, .05, .006)))), '#ffd76a', .009, { r: .35 }),
    P(en(-.09, 2.09, .095, gira(-12, -38, 14, caja(.045, .04, .012, .008))), '#8d5cf0', .01),
  ], { c: [0, 1.88, 0], g: [-7, 0, -7] }));
  function tubo2(x, y, z) { return tronco(.13, .205, .16, .01)(x, y - 1.99, z + .012); }
  a(mueve(sapo({ simple: true }), { p: [.325, 1.86, .06], g: [0, 22, -16], e: .52 }));
  // mangas de campana
  const manga = (h, e, w) => su(.05, tubo([h, e, w], [.085, .1, .125]), en(w[0] * .97, w[1] - .13, w[2] * .8, elip(.07, .17, .1)));
  b(porLado, P(manga([-.15, 1.26, 0], [-.4, 1.2, .08], [-.5, 1.44, .17]), tun, .017), P(manga([.15, 1.26, 0], [.4, 1.16, .1], [.58, 1.27, .26]), tun, .017));
  b(porLado, P(u(cap([-.49, 1.42, .165], [-.525, 1.62, .23], .036, .032), cap([.555, 1.255, .24], [.7, 1.34, .36], .036, .032)), piel, .011));
  b(porLado, P(orienta([-.527, 1.63, .235], [-.05, .9, .35], [.9, .1, .4], mano('puño', 1, 1.05)), piel, .01), P(orienta([.7, 1.345, .365], [.35, .75, .3], [-.6, .1, .8], mano('pinza', -1, 1.08)), piel, .01));
  // cucharón como batuta
  b(porLado, P(cap([-.575, 1.58, .21], [-.44, 2.08, .42], .015, .013), '#b9793f', .01), P(su(.02, en(-.418, 2.155, .452, gira(22, 0, -14, elip(.055, .08, .03)))), '#b9793f', .011));
  return { partes: A, alto: 2.1, lim: [-2, -.1, -2, 2, 3.9, 2], ...(juego && { nombre: 'remedios', huesos: losHuesos({ cuello: 1.42, cintura: .9 }, { brazoI: ['torso', [.15, 1.26, 0]], brazoD: ['torso', [-.15, 1.26, 0]] }), reparte: busto({ cuello: 1.42, cintura: .9 }) }) };
};
