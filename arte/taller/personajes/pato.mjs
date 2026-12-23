import { P, u, su, resta, inter, en, gira, esp, esc3, esf, elip, caja, cap, tubo, curva, poli, placa, ojo, sobre, zona, mezc, paso } from '../formas.mjs';
export default () => {
  const b = '#fff9ec', n = '#ff9b2b', A = [], a = (...p) => A.push(...p.flat());
  a(P(su(.05, en(0, .245, 0, gira(-10, 0, 0, elip(.135, .115, .19))), tubo([[0, .27, -.13], [0, .33, -.2], [0, .4, -.225]], [.09, .05, .006]), tubo([[0, .28, .1], [0, .38, .135], [0, .47, .13]], [.09, .056, .055]), en(0, .5, .14, elip(.078, .08, .08))), b, .013));
  a(P(esp(su(.02, en(.13, .26, -.01, gira(-14, -10, 8, elip(.028, .075, .13))), en(.135, .285, -.13, gira(-20, -8, 0, elip(.018, .034, .062))))), '#efe4d2', .008));
  a(P(su(.012, en(0, .487, .235, gira(8, 0, 0, elip(.05, .014, .07))), en(0, .468, .225, gira(16, 0, 0, elip(.042, .011, .055))), en(0, .5, .2, elip(.04, .025, .03))), n, .0065));
  a(P(u(en(.016, .502, .232, elip(.006, .004, .009)), en(-.016, .502, .232, elip(.006, .004, .009))), '#b5611a', .005));
  a(ojo(.052, .525, .178, .029, { p: .5, par: .5, piel: '#efe4d2', mira: [0, 0], ang: 26 }), ojo(-.052, .525, .178, .029, { p: .5, par: .5, piel: '#efe4d2', mira: [0, 0], ang: -26 }));
  a(P(esp(u(cap([.055, .17, .02], [.06, .03, .01], .014, .013), en(.066, .013, .05, gira(0, 12, 0, placaPie())))), n, .0065));
  function placaPie() { const p = poli([[0, -.05], [.052, .055], [.022, .043], [0, .066], [-.022, .043], [-.052, .055]]); return (x, y, z) => { const d = p(x, z) + .004, e = Math.abs(y) - .006; return Math.min(Math.max(d, e), 0) + Math.hypot(Math.max(d, 0), Math.max(e, 0)) - .005; }; }
  return { partes: A, alto: .6 };
};
