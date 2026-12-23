import { P, u, su, resta, inter, en, gira, esp, esf, elip, caja, cap, tubo, curva, poli, ojo, sobre, zona, mezc, paso } from '../formas.mjs';
export const sapo = (o = {}) => {
  const v = '#6fb04a', vo = '#4f8a3a', panza = '#e6efa6', A = [], a = (...p) => A.push(...p.flat());
  const cuerpo = su(.08, en(0, .19, 0, elip(.2, .19, .18)), en(0, .32, .05, elip(.19, .11, .15)), esp(en(.12, .42, .06, esf(.062)))), boca = en(0, .325, .2, elip(.13, .062, .12));
  a(P(su(.03, resta(.015, cuerpo, boca), esp(en(.19, .1, .02, elip(.09, .1, .13))), esp(cap([.2, .03, .1], [.26, .025, .2], .035, .03))), (x, y, z) => mezc(panza, v, paso(-.03, .03, Math.hypot(x * .95, (y - .16) * .8) - .125 + (z < .08 ? .3 : 0))), .013));
  a(P(inter(.01, (x, y, z) => cuerpo(x, y, z) + .012, (x, y, z) => boca(x, y, z) - .012), '#5a1738', .012), P(en(0, .285, .15, elip(.075, .022, .06)), '#e0567e', .01));
  a(P(en(0, .215, .155, elip(.115, .075, .085)), '#f2f5c0', .012));
  a(ojo(.12, .435, .095, .05, { p: .5, fp: .55, mira: [0, .05], par: .38, piel: vo, blanco: '#fff3a8' }), ojo(-.12, .435, .095, .05, { p: .5, fp: .55, mira: [0, .05], par: .38, piel: vo, blanco: '#fff3a8' }));
  a(P(u(...[[.1, .39, -.09], [-.06, .4, -.1], [.15, .28, -.12], [-.16, .27, -.12], [0, .3, -.165]].map(([x, y, z]) => en(x, y, z, esf(.026)))), vo, .012));
  a(P(u(en(.05, .165, .235, gira(0, 10, 18, elip(.055, .034, .022))), en(-.05, .165, .235, gira(0, -10, -18, elip(.055, .034, .022))), en(0, .165, .245, esf(.022))), '#c23a5c', .01));
  if (!o.simple) { // brazo en el pecho, como un tenor
    a(P(tubo([[-.17, .22, .1], [-.22, .16, .2], [-.09, .13, .26]], [.04, .034, .038]), v, .012), P(tubo([[.17, .24, .08], [.3, .28, .16], [.34, .42, .2]], [.04, .032, .034]), v, .012), P(u(...[-22, 0, 22].map(g => en(.34, .42, .2, gira(0, 0, g - 8, cap([0, 0, 0], [0, .075, .01], .014, .019))))), v, .01));
  }
  return A;
};
export default () => ({ partes: sapo(), alto: .5 });
