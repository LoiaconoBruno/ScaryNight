import { P, u, su, resta, inter, encima, debajo, en, gira, esp, esc3, esf, elip, caja, cil, toro, cap, torno, tronco, placa, tubo, curva, poli, nube, azar, orienta, ojo, mano, brazo, mueve, sobre, zona, casc, grad, mezc, mez, paso, G } from '../formas.mjs';
import { hueso, busto, tronco as losHuesos } from '../articulado.mjs';
export default ({ juego } = {}) => {
  const azul = '#4f7fd6', viol = '#7d5fe0', panza = '#a9ecd9', cuerno = '#efe6ff', garra = '#f4efff', A = [], a = (...p) => A.push(...p.flat());
  const b = (h, ...p) => a(hueso(h, ...p));
  // cuerpo de huevo, encogido de hombros
  const base = su(.16, en(0, .66, 0, elip(.52, .54, .44)), en(0, 1.2, .04, elip(.43, .4, .37))), pieBase = esp(en(.27, .1, .16, elip(.2, .11, .25)));
  const br = s => tubo(s > 0 ? [[.42, 1.0, .05], [.62, .76, .2], [.4, .72, .42], [.2, .84, .46]] : [[-.42, 1.0, .05], [-.64, .84, .24], [-.42, .92, .46], [-.24, 1.0, .46]], [.13, .125, .115, .1], 6);
  const col = (x, y) => mezc(azul, viol, paso(.5, 1.5, y));
  const cuerpo = su(.06, base, br(1), br(-1));
  a(P(cuerpo, col, .026), P(pieBase, azul, .02));
  // pelaje: mechones que siguen la superficie
  const r = azar(21), T = []; const mechones = (f, n, muestra, largo, rad, cae, filtro) => { let k = 0, i = 0; while (k < n && i++ < n * 6) { let p = muestra(); for (let q = 0; q < 14; q++) { const d = f(...p); if (Math.abs(d) < .002) break; const g = grad(f, ...p); p = p.map((v, j) => v - g[j] * d * .9); } const g = grad(f, ...p); if (filtro && filtro(p, g)) continue; const d = [g[0] * .55 + (r() - .5) * .35, g[1] * .4 - cae, g[2] * .55 + (r() - .5) * .3], l = largo * (.75 + r() * .5), m = Math.hypot(...d), e = p.map((v, j) => v + d[j] / m * l); T.push({ f: cap(p.map((v, j) => v - g[j] * rad * .35), e, rad * (.85 + r() * .3), .006), c: p.map((v, j) => (v + e[j]) / 2), r: l * .6 + rad }); k++; } };
  mechones(cuerpo, 780, () => [(r() - .5) * 1.4, .15 + r() * 1.5, (r() - .5) * 1.2], .115, .05, .75, (p, g) => (g[2] > .35 && Math.hypot(p[0] / .29, (p[1] - .62) / .34) < 1) || (g[2] > .3 && Math.hypot(p[0] / .32, (p[1] - 1.3) / .2) < 1) || (g[2] > .3 && Math.abs(p[0]) < .15 && p[1] > .98 && p[1] < 1.2) || p[1] > 1.56);
  mechones(pieBase, 90, () => [(r() - .5) * .9, r() * .22, (r() - .1) * .5], .07, .04, .4, p => p[1] < .06 || p[2] > .3);
  a(P(nube(T, .1), col, .017));
  a(P(zona(base, (x, y, z) => Math.max((Math.hypot(x / .27, (y - .62) / .32) - 1) * .27, -z), .02, .03), panza, .02));
  a(P(u(...[1, -1].flatMap(s => [-.09, 0, .09].map(x => cap([s * .27 + x, .07, .37], [s * .27 + x * 1.15, .035, .445], .034, .014)))), garra, .012));
  // carita asustada
  const carita = en(0, 1.24, .1, elip(.36, .3, .33)), B = (x, y, d = .003) => sobre(u(base, carita), x, y, d);
  a(P(zona(base, (x, y, z) => Math.max((Math.hypot(x / .3, (y - 1.24) / .23) - 1) * .23, -z), .014, .03), '#6f94ea', .018));
  a(ojo(.135, 1.33, .33, .135, { p: .3, mira: [-.45, .0], blanco: '#fbffe6', piel: viol, aba: .14 }), ojo(-.135, 1.33, .33, .135, { p: .3, mira: [-.45, .0], blanco: '#fbffe6', piel: viol, aba: .14 }), ojo(0, 1.495, .345, .058, { p: .36, mira: [-.45, .0], blanco: '#fbffe6', piel: viol }));
  a(P(u(tubo([[.075, 1.548, .4], [.15, 1.53, .4], [.262, 1.452, .345]], [.021, .024, .01]), tubo([[-.075, 1.548, .4], [-.15, 1.53, .4], [-.262, 1.452, .345]], [.021, .024, .01])), '#3b2a86', .012));
  a(P(tubo([-.1, -.066, -.033, 0, .033, .066, .1].map((x, i) => B(x, 1.135 + (i % 2 ? .014 : -.01), .004)), .011), '#2c1f66', .009), P(u(cap(B(-.05, 1.135, .008), B(-.05, 1.098, .012), .017, .006), cap(B(.05, 1.135, .008), B(.05, 1.098, .012), .017, .006)), garra, .008));
  a(P(u(en(...B(.27, 1.2, -.01), elip(.05, .034, .03)), en(...B(-.27, 1.2, -.01), elip(.05, .034, .03))), '#c58cf2', .012));
  // cubo en la cabeza: su mejor disfraz (en el juego se lo pone y se lo quita)
  if (!juego) a(mueve([
    P(resta(.006, tronco(.17, .3, .235, .012), en(0, -.05, 0, tronco(.17, .282, .222, .01))), '#a9b6cf', .015, { r: .34, m: .15 }), P(u(en(0, -.165, 0, toro(.302, .017)), en(0, .02, 0, toro(.268, .0125))), '#c6d1e6', .013, { r: .34, m: .15 }),
    P(gira(0, 0, 0, inter(.008, (x, y, z) => Math.hypot(Math.hypot(x / 1, (y + .13) / 1.45) - .305, z) - .011, (x, y) => y + .13)), '#8794b0', .01, { r: .34, m: .15 }), P(esp(en(.304, -.13, 0, esf(.028))), '#c6d1e6', .01, { r: .34 }),
  ], { p: [.03, 1.7, .0], g: [-8, 0, -11] }));
  a(P(u(cap([-.3, 1.5, .05], [-.42, 1.68, .06], .055, .012), cap([.33, 1.46, .05], [.46, 1.61, .06], .055, .012)), cuerno, .014));
  // manos con garras: una en la boca, la otra abraza el muñeco
  a(P(u(...[-.05, 0, .05].map(d => cap([-.2 + d * .5, 1.0 + d * .9, .53], [-.145 + d * .3, 1.055 + d * .8, .525], .03, .01))), garra, .011), P(u(...[-.05, 0, .05].map(d => cap([.19 + d * .2, .85 + d * .9, .535], [.12 + d * .1, .87 + d * .9, .56], .03, .01))), garra, .011));
  // su muñeco de trapo: una persona
  a(mueve([
    P(su(.012, en(0, .0, 0, elip(.055, .075, .04)), esp(cap([.045, .035, 0], [.12, .0, .01], .02, .018))), '#e5402f', .01), P(esp(cap([.025, -.06, 0], [.035, -.15, .012], .022, .02)), '#565a82', .01), P(esp(en(.037, -.165, .022, elip(.024, .018, .034))), '#fff2da', .009),
    P(su(.01, en(0, .125, 0, esf(.066)), esp(en(.128, -.004, .012, esf(.02)))), '#eba97c', .01), P(u(encima(.14, en(0, .135, 0, esf(.074))), en(0, .145, .06, elip(.05, .009, .05))), '#e5402f', .009),
    P(u(...[1, -1].flatMap(s => [cap([s * .026 - .011, .131, .062], [s * .026 + .011, .109, .064], .0042), cap([s * .026 + .011, .131, .062], [s * .026 - .011, .109, .064], .0042)]), tubo([[-.02, .092, .058], [0, .086, .061], [.02, .092, .058]], .0035)), '#2c1f33', .005),
  ], { p: [.12, .79, .57], g: [-8, -14, 12], e: 1.35 }));
  // cola
  a(P(su(.03, tubo([[.1, .3, -.38], [.32, .16, -.52], [.56, .22, -.46], [.66, .42, -.36]], [.09, .075, .06, .02]), en(.67, .46, -.35, elip(.075, .1, .07))), col, .017));
  return { partes: A, alto: 1.8, ligero: 1.25, ...(juego && { huesos: losHuesos({ cuello: 1.05, cintura: .5 }), reparte: busto({ cuello: 1.05, cintura: .5, juego: .16 }) }) };
};
