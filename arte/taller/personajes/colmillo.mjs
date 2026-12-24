import { P, u, su, resta, inter, encima, debajo, en, gira, esp, esc3, esf, elip, caja, cil, toro, cap, torno, tronco, placa, tubo, curva, poli, nube, azar, orienta, ojo, mano, brazo, mueve, sobre, zona, casc, mezc, mez, paso, G } from '../formas.mjs';
import { hueso, repartir, cuerpo, brazos } from '../articulado.mjs';
export default ({ juego } = {}) => {
  const piel = '#d9cff0', capa = '#3b2168', forro = '#2fa394', negro = '#261a40', chal = '#5e7fd0', blanco = '#fbf8ff', metal = '#c6d3ea', A = [], a = (...p) => A.push(...p.flat());
  const b = (h, ...p) => a(hueso(h, ...p));
  // piernas de palillo y zapatos en punta
  a(P(su(.04, esp(tubo([[.075, .86, 0], [.08, .45, .01], [.085, .1, 0]], [.075, .05, .042])), en(0, .88, 0, elip(.14, .1, .1))), negro, .017), P(esp(su(.03, en(.095, .05, .05, encima(-.035, elip(.055, .05, .12))), cap([.1, .035, .13], [.115, .06, .24], .035, .01))), '#4a3190', .012, { r: .25 }));
  const torso = esc3(1, 1, .8, torno([[0, .82], [.14, .83], [.155, .95], [.165, 1.12], [.2, 1.3], [.17, 1.4], [.07, 1.46], [0, 1.47]]));
  a(P(torso, negro, .017), P(zona(torso, (x, y, z) => Math.max(Math.abs(x) - .02 - Math.max(0, y - .9) * .21, .86 - y, -z), .01), chal, .012), P(u(...[.93, 1.01, 1.09].map(y => en(...sobre(torso, 0, y, .012), esf(.013)))), '#ffd76a', .008, { r: .3 }));
  a(P(su(.02, en(0, 1.37, .15, elip(.07, .045, .04)), en(0, 1.29, .165, elip(.06, .055, .035)), en(0, 1.21, .165, elip(.045, .05, .028))), blanco, .01), P(en(0, 1.375, .19, esf(.024)), '#7dffc0', .008, { e: .7 }));
  // capa: espalda cerrada y un lado extendido como ala
  const espalda = (x, y, z) => { const t = Math.atan2(x, z), r = cono(x, y, z) - .012 * Math.sin(t * 9) * paso(1.2, .3, y); return Math.max(Math.abs(r) - .014, z - .02 - .05 * paso(1.0, 1.4, y) + (x < 0 ? .06 : 0)) * .8; };
  const cono_ = torno([[0, .04], [.42, .04], [.36, .4], [.28, .9], [.235, 1.3], [.17, 1.44], [0, 1.46]]); function cono(x, y, z) { return cono_(x, y, z * 1.12); }
  a(P(espalda, (x, y, z, n) => ((n[0] * x + n[2] * z) > 0 || z > .004 + .05 * paso(1.0, 1.4, y) - (x < 0 ? .06 : 0) ? capa : forro), .015));
  // ala de murciélago: puntas unidas por arcos hacia adentro
  const puntas = [[-.9, 1.8], [-.95, 1.26], [-.86, .8], [-.67, .4], [-.42, .08]], arco = (p, q, k) => Array.from({ length: 7 }, (_, i) => { const t = i / 7, mx = (p[0] + q[0]) / 2 + k, my = (p[1] + q[1]) / 2 + k * .55; return [(1 - t) ** 2 * p[0] + 2 * t * (1 - t) * mx + t * t * q[0], (1 - t) ** 2 * p[1] + 2 * t * (1 - t) * my + t * t * q[1]]; });
  const borde = [[-.12, 1.44], ...arco([-.3, 1.47], [-.9, 1.8], .1), ...puntas.slice(1).flatMap((q, i) => arco(puntas[i], q, .2)), [-.42, .08], [-.2, .05], [-.12, .5]], pa = poli(borde);
  if (!juego) a(P((x, y, z) => { const zz = z - (.03 + .16 * Math.sin((x + .1) * 3.2) * paso(1.9, .4, y) - .05 * Math.cos(x * 16) * paso(1.7, .5, y) + (x + .5) * -.1); const d = pa(x, y) + .01, e = Math.abs(zz) - .004; return (Math.min(Math.max(d, e), 0) + Math.hypot(Math.max(d, 0), Math.max(e, 0)) - .011) * .72; }, (x, y, z, n) => (n[2] > 0 ? forro : capa), .014));
  // cuello alto
  const pc = poli(curva([[.02, 0], [.16, .04], [.235, .2], [.29, .44], [.17, .36], [.09, .22], [.03, .12]], 4, true));
  a(P(u(...[1, -1].map(s => (x, y, z) => { const X = x * s, c = Math.cos(.62), q = Math.sin(.62), Z0 = z + .03; const xx = X * c - Z0 * q * -1, zz = Z0 * c - X * q; const d = pc(xx, y - 1.4) + .008, e = Math.abs(zz + .05) - .004; return (Math.min(Math.max(d, e), 0) + Math.hypot(Math.max(d, 0), Math.max(e, 0)) - .012) * .9; })), (x, y, z, n) => (n[2] > .0 ? forro : capa), .012));
  // cabeza: gota invertida, mejilla hinchada
  const cara = su(.07, en(0, 1.79, .04, elip(.165, .165, .16)), cap([0, 1.68, .07], [0, 1.58, .1], .1, .045), esp(en(.085, 1.71, .11, elip(.05, .04, .05))), en(.105, 1.635, .115, esf(.062))), B = (x, y, d = .003) => sobre(cara, x, y, d), cab = [], c = (...p) => cab.push(...p.flat());
  c(P(su(.025, cara, cap([0, 1.42, -.01], [0, 1.62, .03], .055), tubo([[0, 1.765, .18], [0, 1.735, .27], [0, 1.675, .285]], [.024, .028, .012]), esp(cap([.155, 1.76, .02], [.245, 1.86, -.03], .042, .006))), (x, y, z) => mezc('#ef86ad', piel, paso(.03, .085, Math.min(Math.hypot(x - .115, y - 1.635, (z - .16) * .8), Math.hypot(x, y - 1.68, (z - .29) * .8) + .015))), .012));
  // sonrisa con aparato
  const boca = poli(curva([[-.088, 1.652], [-.03, 1.64], [.03, 1.64], [.082, 1.648], [.07, 1.6], [0, 1.578], [-.06, 1.6]], 5, true));
  c(P(zona(cara, (x, y, z) => Math.max(boca(x, y) - .006, -z), .004), '#451a52', .006));
  c(P(u(...[-.054, -.018, .018, .054].map(x => { const q = B(x, 1.626, .004); return en(...q, gira(0, x * 420, 0, caja(.0165, .0165, .008, .006))); }), ...[-.036, -.004, .03].map(x => { const q = B(x, 1.594, .003); return en(...q, gira(0, x * 420, 0, caja(.014, .0105, .007, .005))); })), blanco, .0055, { r: .3 }));
  c(P(u(...[-.07, .068].map(x => { const q = B(x, 1.632, .008); return cap(q, [q[0], 1.568, q[2] + .004], .0145, .003); })), blanco, .0055, { r: .3 }));
  c(P(tubo([-.076, -.04, 0, .04, .074].map(x => B(x, 1.628, .015)), .0042), metal, .004, { r: .25 }), P(u(...[-.07, -.036, 0, .036, .068].map(x => { const q = B(x, 1.628, .017); return en(...q, gira(0, x * 420, 0, caja(.0085, .0085, .005, .002))); })), '#7dffc0', .0045, { r: .25 }));
  c(ojo(.07, 1.785, .172, .045, { p: .46, mira: [-.05, .05], par: .34, aba: .2, piel: '#b4a3dc', ladeo: -16, blanco: '#f4ffc9', e: .2 }), ojo(-.07, 1.79, .172, .05, { p: .42, mira: [.1, .0], par: .26, piel: '#b4a3dc', ladeo: -20, blanco: '#f4ffc9', e: .2 }));
  c(P(u(tubo([B(.03, 1.862), B(.075, 1.876), B(.13, 1.848)], [.012, .016, .004]), tubo([B(-.022, 1.836), B(-.07, 1.872), B(-.13, 1.905)], [.014, .017, .004])), negro, .009), P(su(.008, en(...B(.112, 1.755, .004), esf(.011)), cap(B(.112, 1.765, .003), B(.112, 1.782, .002), .006, .001)), '#9fe4ff', .006, { r: .05, e: .25 }));
  // pelo engominado en pico
  const frente = (x, y, z) => Math.max(1.868 + Math.abs(x) * .55 - .07 * Math.max(0, 1 - Math.abs(x) / .055) - y, -9);
  c(P(su(.02, inter(.012, (x, y, z) => en(0, 1.8, .02, elip(.182, .178, .185))(x, y, z), (x, y, z) => (z > .02 ? frente(x, y, z) : z > -.02 ? mez(frente(x, y, z), 1.72 - y, (.02 - z) / .04) : 1.68 - y)), tubo([[0, 1.95, .02], [0, 1.97, -.1], [0, 1.86, -.2], [0, 1.74, -.2]], [.05, .07, .05, .01])), negro, .012, { r: .28 }));
  // pañuelo de dolor de muelas con lazo de conejo
  const venda = (x, y, z) => { const q = Math.hypot(x / .195, (y - 1.76) / .245), d = (q - 1) * .2; return Math.max(Math.abs(d) - .014, Math.abs(z - .035) - .036) * .9; };
  c(P(venda, blanco, .011), P(u(en(0, 2.015, .035, elip(.034, .03, .032)), en(.055, 2.09, .035, gira(0, 0, -30, elip(.034, .09, .018))), en(-.055, 2.09, .035, gira(0, 0, 30, elip(.034, .09, .018)))), blanco, .011));
  b('cabeza', mueve(cab, { c: [0, 1.55, 0], g: [0, 0, -8] }));
  // una mano abre la capa y la otra se agarra la mejilla
  if (!juego) a(brazo([-.17, 1.34, 0], [-.46, 1.36, .1], [-.8, 1.68, .13], { t: .9, manga: negro, piel, rm: [.062, .052], rb: [.032, .03], puño: blanco }), P(orienta([-.805, 1.69, .135], [-.65, .75, .05], [.1, .0, 1], mano('agarre', 1, 1.02)), piel, .01));
  if (!juego) a(brazo([.17, 1.34, 0], [.38, 1.2, .16], [.265, 1.5, .23], { t: .84, manga: negro, piel, rm: [.062, .052], rb: [.032, .03], puño: blanco }), P(orienta([.255, 1.515, .225], [-.28, 1, -.1], [-.85, -.1, -.5], mano('abierta', -1, 1.0)), piel, .01));
  const br = { hombro: [.17, 1.34, 0], lu: .26, lf: .25, manga: negro, piel, corta: .9, puño: blanco, r: [.062, .056, .05], tam: 1.15, rp: .032 }, talla = { cuello: 1.5, cintura: .95, ingle: .84, rodilla: .45, pierna: .08 };
  return { partes: juego ? [...A, ...brazos(br)] : A, alto: 2.05, ...(juego && { huesos: cuerpo({ ...talla, brazo: br }), reparte: repartir(talla) }) };
};
