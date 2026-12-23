// Decorado para la foto de grupo: vestíbulo de la mansión (escalera, ventanal, apliques, marcos)
import { P, u, su, resta, inter, en, gira, esp, esf, elip, caja, cil, toro, cap, torno, placa, tubo, mezc, mez, paso, G } from '../formas.mjs';
export default () => {
  const mad = '#4c3358', madc = '#6f4a72', osc = '#33223f', alf = '#8a2c5a', oro = '#b98a45', vela = '#efeaff', verde = '#46e0a4', A = [], a = (...p) => A.push(...p.flat());
  const N = 9, H = .19, F = .31, z0 = -1.55, W = 1.62, zf = -6.2, yT = N * H, zT = z0 - N * F;
  const M = { r: .5 };
  // escalera: macizo, huellas de madera y alfombra
  const pel = i => [(z0 - i * F + zf) / 2, (z0 - i * F - zf) / 2];
  a(P(u(...Array.from({ length: N }, (_, i) => { const [c, h] = pel(i); return en(0, (i + .5) * H - .02, c, caja(W, H / 2 + .0, h - .03, .01)); })), osc, .035));
  a(P(u(...Array.from({ length: N }, (_, i) => en(0, (i + 1) * H - .022, z0 - i * F - F / 2 + .02, caja(W + .06, .022, F / 2 + .03, .014)))), madc, .026, M));
  a(P(u(...Array.from({ length: N }, (_, i) => [en(0, (i + 1) * H + .004, z0 - i * F - F / 2 + .03, caja(.82, .012, F / 2 + .035, .01)), en(0, (i + .5) * H, z0 - i * F + .062 - .06, caja(.82, H / 2, .012, .01))]).flat()), (x) => mezc('#d9a35c', alf, paso(.0, .012, .76 - Math.abs(x)) + paso(.0, .012, Math.abs(x) - .79)), .02, { r: .9 }));
  a(P(en(0, yT - .06, (zT + zf) / 2 + .02, caja(W + .5, .06, (zT - zf) / 2 + .04, .015)), madc, .035, M));
  // barandas
  const bal = torno([[0, 0], [.036, .0], [.036, .04], [.018, .07], [.034, .2], [.016, .38], [.026, .5], [.018, .56], [.03, .6], [.03, .64], [0, .64]]);
  a(P(u(...[1, -1].flatMap(s => Array.from({ length: N - 1 }, (_, i) => en(s * W, (i + 1) * H, z0 - i * F - F * .55, bal)))), mad, .021, M));
  const y1 = .19 + .66, y2 = yT + .66;
  a(P(u(...[1, -1].map(s => tubo([[s * W, y1 - .02, z0 + .02], [s * W, y1 + .1, z0 - F * .8], [s * W, y2 - .1, zT + F * .6], [s * W, y2, zT - .1]], [.05, .05, .05, .05], 8))), madc, .025, M));
  const poste = torno([[0, 0], [.13, 0], [.13, .16], [.1, .19], [.1, .74], [.13, .78], [.13, .84], [.05, .88], [0, .88]]);
  a(P(u(...[1, -1].flatMap(s => [en(s * (W + .02), 0, z0 + .14, poste), en(s * (W + .02), yT, zT - .1, poste)])), mad, .024, M));
  // bolas talladas con cara de susto sobre los postes
  a(P(u(...[1, -1].map(s => en(s * (W + .02), 1.0, z0 + .14, resta(.012, esf(.135), esp(en(.048, .025, .115, elip(.026, .034, .05))), en(0, -.06, .118, elip(.03, .04, .05)))))), oro, .012, { r: .4 }));
  // arco de entrada a la escalera
  const arc = (p, q) => (q < 3 ? Math.abs(p) - 1.95 : Math.hypot(p, (q - 3) * 1.15) - 1.95), molde = (f, g, zc, gz) => (x, y, z) => { const d = Math.abs(f(x, y)) - g, e = Math.abs(z - zc) - gz; return (Math.min(Math.max(d, e), 0) + Math.hypot(Math.max(d, 0), Math.max(e, 0)) - .02) * .86; };
  a(P(molde(arc, .075, -2.55, .1), mad, .035, M), P(molde((x, y) => arc(x, y) - .13, .02, -2.5, .06), oro, .026, { r: .42 }), P(en(0, 4.72, -2.44, su(.03, elip(.17, .2, .09), esp(en(.17, .02, 0, gira(0, 0, -24, elip(.14, .06, .05)))))), oro, .02, { r: .42 }));
  // zócalo de madera con paneles
  const zoc = (x0, x1) => { const c = (x0 + x1) / 2, h = (x1 - x0) / 2, n = Math.max(1, Math.round(h * 2 / .8)); return u(resta(.012, en(c, .5, -2.56, caja(h, .5, .05, .012)), ...Array.from({ length: n }, (_, i) => en(x0 + (i + .5) * h * 2 / n, .52, -2.5, caja(h / n - .09, .32, .03, .012)))), en(c, 1.02, -2.53, caja(h, .035, .085, .02)), en(c, .06, -2.52, caja(h, .06, .08, .015))); };
  a(P(u(zoc(-7, -2.05), zoc(2.05, 7)), mad, .035, M));
  // ventanal con luna
  const vent = (w, h) => (x, y) => (y < h ? Math.max(Math.abs(x) - w, 2.35 - y) : Math.hypot(x, y - h) - w);
  const V = vent(1.25, 4.25), pl = (f, zc, g) => (x, y, z) => { const d = f(x, y), e = Math.abs(z - zc) - g; return Math.min(Math.max(d, e), 0) + Math.hypot(Math.max(d, 0), Math.max(e, 0)) - .006; };
  a(P(pl(V, -6.24, .02), (x, y) => { const m = Math.hypot(x - .5, y - 4.55), n = .5 + .5 * Math.sin(x * 3.1 + y * 5.2 + Math.sin(y * 3.4 + x) * 1.6); return m < .4 ? mezc('#fdffe6', '#dff2c4', paso(.1, .4, Math.hypot(x - .62, y - 4.42))) : mezc(mezc('#1d4f7d', '#49b3b0', paso(5.4, 2.6, y)), '#9fe8d2', Math.max(paso(1.15, .38, m) * .62, n * .16)); }, .02, { e: .8 }));
  a(P(u(molde(V, .07, -6.15, .07), ...[-.42, .42].map(x => (X, y, z) => Math.max(caja(.026, 2.2, .03, .008)(X - x, y - 4, z + 6.16), V(X, y))), ...[3.0, 3.65, 4.3].map(y => (x, Y, z) => Math.max(caja(1.3, .026, .03, .008)(x, Y - y, z + 6.16), V(x, Y)))), osc, .024));
  // cortinas
  const cort = s => (x, y, z) => { const X = x * s, b = 1.42 + .28 * Math.sin(paso(5.6, 2.2, y) * 2.6), o = .045 * Math.sin(X * 26); return Math.max(Math.abs(X - b - .05) - .3 - .1 * paso(3.4, 5.4, y), Math.abs(z + 6.02 - o) - .035, 2.0 - y, y - 5.7) * .6; };
  a(P(u(cort(1), cort(-1)), '#5c2350', .03, { r: .9 }));
  // apliques con llama verde
  const apl = (x, y) => [P(en(x, y, -2.52, u(elip(.075, .12, .03), tubo([[0, -.03, .02], [0, -.1, .1], [0, -.06, .19], [0, .02, .2]], .016), en(0, .03, .2, cil(.012, .06, .008)))), oro, .012, { r: .4 }), P(en(x, y + .1, -2.32, cil(.075, .028, .01)), vela, .012), P(en(x, y + .24, -2.32, su(.012, elip(.028, .042, .028), cap([0, .02, 0], [.008, .1, 0], .018, .003))), verde, .01, { e: 1.9 })];
  a(apl(-2.35, 2.35), apl(2.35, 2.35), apl(-4.7, 2.35), apl(3.35, 2.35));
  // marco para el retrato del pato y otro torcido
  const marco = (cx, cy, w, h, g) => (x, y, z) => { const c = Math.cos(g * G), s = Math.sin(g * G), X = (x - cx) * c + (y - cy) * s, Y = -(x - cx) * s + (y - cy) * c, p = Math.max(Math.abs(X) - w, 0), q = Math.max(Math.abs(Y) - h, 0), d = p > 0 && q > 0 ? Math.hypot(p, q) : Math.max(Math.abs(X) - w, Math.abs(Y) - h); return Math.hypot(d, z + 2.5) - .055; };
  a(P(u(marco(4.28, 2.62, .4, .5, 0), marco(-4.05, 2.7, .3, .38, -11), marco(5.6, 2.5, .36, .46, 7)), oro, .02, { r: .4 }));
  a(P(u(en(4.28, 2.62, -2.55, caja(.4, .5, .012, .004)), en(-4.05, 2.7, -2.55, gira(0, 0, -11, caja(.3, .38, .012, .004))), en(5.6, 2.5, -2.55, gira(0, 0, 7, caja(.36, .46, .012, .004)))), (x, y) => (x > 3.7 && x < 4.8 ? mezc('#3f7f86', '#1b3350', paso(.05, .6, Math.hypot(x - 4.28, y - 2.7))) : '#2b3a55'), .025));
  // lámpara de araña, con velas verdes
  a(P(u(en(0, 5.05, .3, toro(.62, .03)), en(0, 5.05, .3, esf(.09)), ...[0, 1, 2].map(i => { const t = i * 60 * G; return cap([Math.sin(t) * .62, 5.05, .3 + Math.cos(t) * .62], [-Math.sin(t) * .62, 5.05, .3 - Math.cos(t) * .62], .018); }), cap([0, 5.05, .3], [0, 6.4, .3], .016)), oro, .02, { r: .4 }));
  a(P(u(...Array.from({ length: 6 }, (_, i) => { const t = i * 60 * G; return en(Math.sin(t) * .62, 5.14, .3 + Math.cos(t) * .62, cil(.08, .026, .008)); })), vela, .014), P(u(...Array.from({ length: 6 }, (_, i) => { const t = i * 60 * G; return en(Math.sin(t) * .62, 5.27, .3 + Math.cos(t) * .62, elip(.024, .05, .024)); })), verde, .012, { e: 1.9 }));
  return { partes: A, alto: 6, lim: [-7.2, -.2, -6.6, 7.2, 6.6, 1.5] };
};
