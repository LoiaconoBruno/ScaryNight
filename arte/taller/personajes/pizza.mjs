import { P, u, su, resta, inter, en, gira, esf, elip, caja, cil, toro, cap, tubo, curva, poli, azar, mezc, paso, mueve, G } from '../formas.mjs';
export default () => {
  const A = [], a = (...p) => A.push(...p.flat()), r = azar(5), crema = '#fff2da';
  a(P(resta(.004, caja(.3, .035, .3, .008), en(0, .02, 0, caja(.285, .035, .285, .006))), crema, .014));
  a(mueve([P(resta(.004, caja(.3, .035, .3, .008), en(0, -.02, 0, caja(.285, .035, .285, .006))), crema, .014), P(en(0, .034, 0, cil(.012, .2, .006)), '#e5402f', .011), P(en(0, .041, .0, (x, y, z) => { const p = poli([[-.1, -.1], [.1, -.1], [0, .12]])(x, z); return Math.max(p, Math.abs(y) - .013) * .9; }), '#ffc62b', .009)], { p: [0, .3, -.33], g: [-104, 0, 0] }));
  // falta una porción
  const falta = (x, y, z) => { const t = Math.atan2(x, z); return Math.max(.0, Math.abs(t - .5) - .36) > 0 ? -1 : -1; };
  const cuna = (x, y, z) => { const c = Math.cos(.55), s = Math.sin(.55), X = x * c - z * s, Z = x * s + z * c; return Math.max(X - Z * .42, -X - Z * .42) * .92; };
  a(P(resta(.012, su(.02, cil(.018, .262, .012), en(0, .008, 0, toro(.245, .026))), cuna), (x, y, z) => mezc('#d9923f', '#f3bd68', paso(.0, .03, y)), .012));
  a(P(resta(.012, en(0, .019, 0, (x, y, z) => cil(.009, .222 + .007 * Math.sin(Math.atan2(x, z) * 13), .007)(x, y, z) * .9), cuna), '#ffd257', .011, { r: .4 }));
  const pon = (n, R) => Array.from({ length: n }, (_, i) => { let x, z; do { const t = r() * 6.283, q = R * Math.sqrt(r()); x = Math.sin(t) * q; z = Math.cos(t) * q; } while (cuna(x, 0, z) < .045); return [x, z, r() * 6.28]; });
  a(P(u(...pon(9, .19).map(([x, z]) => en(x, .03, z, cil(.006, .034, .005)))), '#d8402f', .009));
  a(P(u(...pon(10, .19).map(([x, z, t]) => en(x, .034, z, gira(0, t / G, 0, su(.006, caja(.024, .01, .013, .006), en(.0, .002, .012, caja(.013, .009, .008, .005))))))), '#fff08a', .008));
  a(P(u(...[-.42, .1].map((t, i) => tubo([[Math.sin(.55 + t) * .2, .02, Math.cos(.55 + t) * .2], [Math.sin(.55 + t * .5) * .21, .0, Math.cos(.55 + t * .5) * .21]], [.012, .004]))), '#ffd257', .007));
  return { partes: A.map(p => ({ ...p })).concat(), alto: .4, lim: [-1, -.1, -1, 1, 1.9, 1] };
};
