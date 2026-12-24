import { P, u, su, resta, inter, encima, debajo, en, gira, esp, esc3, esf, elip, caja, cil, toro, cap, torno, tronco, placa, tubo, curva, poli, nube, azar, orienta, ojo, mano, brazo, mueve, sobre, zona, casc, mezc, mez, paso, G } from '../formas.mjs';
import { hueso, busto, tronco as base, brazos, dosBrazos } from '../articulado.mjs';
// En el juego baila con brazos de verdad… hasta que se le caen.
export const brazosDeEvaristo = { hombro: [.345, 1.2, .02], lu: .26, lf: .22, manga: '#86b4ec', piel: '#d6dcff', corta: .82, puño: '#2c3a80', r: [.088, .08, .072], tam: 1.3, rp: .055 };
export default ({ juego } = {}) => {
  const piel = '#d6dcff', traje = '#86b4ec', raso = '#2c3a80', blanco = '#fbfaff', noche = '#2b2140', vio = '#7a45d6', A = [], a = (...p) => A.push(...p.flat());
  const b = (h, ...p) => a(hueso(h, ...p));
  // la cadera se va para un lado: todo el cuerpo hace una S
  const S = (f) => (x, y, z) => f(x - .075 * Math.sin((y - .25) * 3.1), y, z);
  const fal = torno([[0, .36], [.2, .3], [.33, .25], [.37, .34], [.355, .55], [.35, .74], [.3, .9], [0, .95]]), faldon = (x, y, z) => { const t = Math.atan2(x, z), r = fal(x, y + .055 * Math.sin(t * 5 + .6) * paso(.62, .26, y), z); return (r + .014 * Math.sin(t * 5 + .6) * paso(.7, .3, y)) * .82; };
  a(P(S(faldon), (x, y) => mezc('#8ff0dc', piel, paso(.24, .66, y)), .019, { e: .2, r: .5 }));
  // smoking celeste
  const torso = torno([[0, .68], [.34, .68], [.375, .72], [.365, .88], [.325, 1.06], [.27, 1.22], [.17, 1.33], [.07, 1.365], [0, 1.37]]), T = S(torso);
  const abre = (x, y) => Math.abs(x - .075 * Math.sin((y - .25) * 3.1)) - .018 - Math.max(0, y - .84) * .29;
  a(P(T, blanco, .02), P((x, y, z) => Math.max(T(x, y, z) - .014, z > 0 ? .012 - abre(x, y) : -9, y - 1.335), traje, .017));
  const solapa = s => (x, y, z) => { const c = .075 * Math.sin((y - .25) * 3.1), q = (x - c) * s, w = .018 + Math.max(0, y - .84) * .29; return Math.max(T(x, y, z) - .032, -z, w - .006 - q, q - w - .02 - .3 * paso(.86, 1.12, y) * Math.max(0, 1.33 - y) * .95, .86 - y, y - 1.31); };
  a(P(u(solapa(1), solapa(-1)), raso, .013));
  // chorreras: volantes de la camisa
  a(P(u(...[1.2, 1.145, 1.09, 1.035, .98, .925].map((y, i) => { const w = .035 + (y - .84) * .2, c = .075 * Math.sin((y - .25) * 3.1), z0 = sobre(T, c, y)[2] + .012, e = elip(w, .026, .035); return (X, Y, Z) => e(X - c, Y - y - .012 * Math.sin((X - c) * 90 + i * 1.6), Z - z0) * .7; })), blanco, .009));
  a(P(u(en(...sobre(T, .06, .815), esf(.02)), en(...sobre(T, .07, .755), esf(.02))), raso, .01, { r: .3 }));
  const cy = 1.335, cx0 = .075 * Math.sin((cy - .25) * 3.1);
  a(P(en(cx0, 1.325, .185, u(gira(0, 0, 16, en(.075, 0, 0, elip(.075, .05, .032))), gira(0, 0, -16, en(-.075, 0, 0, elip(.075, .05, .032))), esf(.03))), vio, .011));
  a(P(u(...[0, 1, 2, 3, 4].map(i => en(...sobre(T, -.13 + .026 * Math.cos(i * 1.257), 1.16 + .026 * Math.sin(i * 1.257), .035), esf(.019)))), '#d8a6ff', .009), P(en(...sobre(T, -.13, 1.16, .046), esf(.015)), '#ffe08a', .008));
  // cabeza, ladeada con estilo
  const cara = su(.09, en(0, 1.6, .02, elip(.215, .205, .2)), en(0, 1.47, .045, elip(.185, .11, .16))), B = (x, y, d = .004) => sobre(cara, x, y, d), cab = [];
  const c = (...p) => cab.push(...p.flat());
  c(P(su(.03, cara, cap([0, 1.3, -.01], [0, 1.45, .01], .085), en(0, 1.565, .235, elip(.045, .042, .06)), esp(en(.21, 1.56, 0, elip(.032, .055, .042)))), (x, y, z) => mezc('#e3a5ef', piel, paso(.03, .09, Math.min(Math.hypot(x, y - 1.56, (z - .28) * .8), Math.hypot(Math.abs(x) - .14, y - 1.5, (z - .16) * .7)))), .015));
  c(ojo(.085, 1.635, .165, .058, { p: .5, mira: [-.3, -.05], par: .42, piel: '#a9aef0', ladeo: -5, blanco: '#f4ffe0', e: .15 }), ojo(-.085, 1.635, .165, .058, { p: .5, mira: [-.3, -.05], par: .34, piel: '#a9aef0', ladeo: 5, blanco: '#f4ffe0', e: .15 }));
  c(P(u(tubo([B(.035, 1.71), B(.09, 1.728), B(.145, 1.704)], [.01, .015, .007]), tubo([B(-.035, 1.728), B(-.09, 1.765), B(-.15, 1.735)], [.01, .015, .007])), raso, .01));
  const big = s => tubo([[0, 1.503, .232], [.06 * s, 1.498, .24], [.13 * s, 1.475, .205], [.195 * s, 1.505, .165], [.225 * s, 1.56, .16], [.2 * s, 1.59, .17]], [.026, .032, .025, .016, .011, .004]);
  c(P(su(.015, big(1), big(-1)), raso, .01));
  const son = poli(curva([[-.075, 1.458], [0, 1.449], [.09, 1.468], [.06, 1.412], [0, 1.397], [-.05, 1.418]], 5, true));
  c(P(zona(cara, (x, y, z) => Math.max(son(x, y) - .007, -z), .003), '#3a2a6e', .007), P(zona(cara, (x, y, z) => Math.max(son(x, y) + .006, -z), .007), blanco, .006), P(en(...B(.035, 1.436, .005), elip(.011, .014, .005)), '#ffce4a', .005, { r: .25 }));
  // pelo de cortinilla
  c(P(u(...[-.05, -.02, .012, .044, .075].map((z, i) => tubo([[-.205, 1.655, z - .01], [-.14, 1.782 + i * .002, z + .012], [0, 1.822, z + .025], [.13, 1.786, z + .012], [.2, 1.7 - i * .01, z]], [.013, .011, .01, .009, .003]))), raso, .009));
  c(P(zona(cara, (x, y, z) => Math.max(Math.abs(y - 1.6 - z * .12) - .062 - .012 * Math.sin(Math.atan2(x, z) * 9), z - .035), .02, .025), raso, .013));
  // auriculares: uno en la oreja, el otro al aire
  c(P(gira2([0, 1.6, -.02], inter(.01, (x, y, z) => { const q = Math.hypot(x, y) - .262; return Math.hypot(q, z * .55) - .017; }, (x, y) => -y - .06)), vio, .013), P(en(.245, 1.565, -.01, gira(0, 0, 90, cil(.034, .078, .02))), noche, .013), P(en(.283, 1.565, -.01, gira(0, 0, 90, cil(.008, .05, .006))), '#9dffc0', .01, { e: 1.0 }));
  c(P(en(-.262, 1.67, -.045, gira(0, -18, 72, cil(.034, .078, .02))), noche, .013), P(en(-.3, 1.683, -.055, gira(0, -18, 72, cil(.008, .05, .006))), '#9dffc0', .01, { e: 1.0 }));
  function gira2(p, f) { return en(...p, f); }
  b('cabeza', mueve(cab, { c: [0, 1.4, 0], p: [cx0 - .01, 0, 0], g: [0, 0, 9] }));
  // los brazos, sueltos
  const suelto = (h, e, w, dy, dz, tipo, lado) => { const q = curva([h, e, w], 8), k = q.length; return [
    P(u(...q.slice(1).map((p, i) => cap(q[i], p, mez(.085, .068, i / k), mez(.085, .068, (i + 1) / k)))), traje, .017), P(en(...h, esf(.06)), '#8ff0dc', .015, { e: .5 }),
    P(cap(q.at(-1), [0, 1, 2].map(d => q.at(-1)[d] + (q.at(-1)[d] - q.at(-2)[d]) * .5), .076), raso, .014), P(orienta([0, 1, 2].map(d => w[d] + (q.at(-1)[d] - q.at(-2)[d]) * .3), dy, dz, mano(tipo, lado, 1.25)), blanco, .012)]; };
  if (!juego) a(suelto([-.42, 1.3, .02], [-.72, 1.42, .02], [-.52, 1.68, -.04], [.75, .5, -.1], [.2, .1, 1], 'abierta', 1));
  if (!juego) a(suelto([.5, 1.16, .06], [.74, 1.0, .08], [.55, .84, .2], [-.8, -.25, .3], [0, .3, -1], 'abierta', 1));
  // chispas donde se separan
  if (!juego) a(P(u(...[[-.33, 1.32, .06, .02], [-.36, 1.24, .02, .013], [-.34, 1.4, 0, .012], [.42, 1.2, .1, .02], [.41, 1.1, .07, .013], [.44, 1.27, .05, .011]].map(([x, y, z, r]) => en(x, y, z, (X, Y, Z) => (Math.abs(X) ** .6 + Math.abs(Y) ** .6 + Math.abs(Z) ** .6) ** 1.667 - r * 1.9))), '#d5fff0', .007, { e: 1.6 }));
  // vinilo flotando
  b('cadera', mueve([P(cil(.012, .19, .007), noche, .013, { r: .22 }), P(cil(.017, .072, .005), vio, .011), P(cil(.021, .015, .004), blanco, .007), P(u(...[.105, .135, .165].map(r => en(0, .011, 0, toro(r, .004)))), '#54457a', .007)], { p: [.86, 1.5, .12], g: [68, 0, -24] }));
  const br = brazosDeEvaristo;
  return { partes: juego ? [...A, ...brazos(br)] : A, suelo: false, alto: 1.8, ...(juego && { huesos: base({ cuello: 1.4, cintura: .8 }, dosBrazos(br)), reparte: busto({ cuello: 1.36, cintura: .8 }) }) };
};
