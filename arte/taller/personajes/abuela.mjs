import { P, u, su, resta, inter, encima, debajo, en, gira, esp, esc3, esf, elip, caja, cil, toro, cap, torno, placa, tubo, curva, poli, nube, azar, orienta, ojo, mano, brazo, mueve, sobre, zona, mezc, paso, G } from '../formas.mjs';
import { hueso, brazos, enBrazo, repartir, cuerpo as losHuesos } from '../articulado.mjs';
export default ({ juego } = {}) => {
  const piel = '#f6c5a6', rosa = '#ff7fa6', rosao = '#e2567f', falda = '#9c3358', crema = '#fff1dc', pelo = '#d9c4f0', oro = '#f2b83f', A = [], a = (...p) => A.push(...p.flat());
  // pantuflas con pompón
  a(P(esp(cap([.095, .06, .0], [.09, .3, 0], .052, .06)), '#e8b48f', .016), P(esp(en(.105, .05, .05, encima(-.035, elip(.078, .058, .135)))), rosao, .014), P(esp(en(.105, .098, .115, esf(.034))), crema, .011));
  // cuerpo redondo
  const cuerpo = esc3(1, 1, .92, torno([[0, .19], [.24, .185], [.3, .2], [.315, .32], [.3, .5], [.265, .68], [.21, .83], [.12, .93], [0, .95]]));
  const lunar = (x, y, z) => { const t = Math.atan2(x, z) * 3.6, f = Math.floor(y * 12), u1 = t + (f & 1) * .5; return Math.hypot(u1 - Math.round(u1), y * 12 - f - .5); };
  a(P(cuerpo, falda, .018), P(zona(cuerpo, (x, y, z) => Math.max(lunar(x, y, z) * .083 - .0215, .215 - y, y - .5), .005, .005), '#ffc2a6', .0075));
  a(P(zona(cuerpo, (x, y) => .5 - y, .006), crema, .018));
  const saco = resta(.02, esc3(1, 1, .92, torno([[0, .4], [.29, .4], [.325, .43], [.31, .56], [.285, .69], [.23, .845], [.13, .955], [0, .97]])), (x, y, z) => Math.max(Math.abs(x) - .035 - Math.max(0, y - .62) * .42, -z));
  a(P(saco, rosa, .018), P(zona(saco, (x, y) => y - .455, .011, .012), rosao, .0105));
  a(P(u(...[.5, .6, .7].map(y => { const q = sobre(saco, .075 + Math.max(0, y - .62) * .42, y); return en(...q, esf(.018)); })), oro, .01, { r: .35 }));
  // perlas
  a(P(u(...Array.from({ length: 13 }, (_, i) => { const t = (-78 + i * 13) * G; return en(Math.sin(t) * .13, .9 - Math.cos(t) * .045, .06 + Math.cos(t) * .145, esf(.02)); })), '#fffaf0', .01, { r: .25 }));
  // cabeza adelantada, con papada
  const C = [0, 1.1, .12], cara = su(.07, en(0, 1.11, .12, elip(.19, .175, .18)), esp(en(.085, 1.025, .175, elip(.085, .07, .09))), en(0, .98, .16, elip(.09, .055, .08)));
  a(P(su(.03, cara, cap([0, .86, .04], [0, 1.02, .1], .075), en(0, 1.06, .315, elip(.032, .036, .042)), esp(en(.19, 1.08, .1, elip(.03, .055, .04)))), (x, y, z) => mezc('#ff9d8d', piel, paso(.02, .075, Math.hypot(Math.abs(x) - .115, y - 1.035, (z - .25) * .7))), .013));
  // ojos aumentados por las gafas
  a(ojo(.082, 1.125, .255, .066, { p: .5, mira: [-.42, .02], par: .36, aba: .1, piel: '#eab092', ladeo: 5 }), ojo(-.082, 1.125, .255, .066, { p: .5, mira: [-.42, .02], par: .2, aba: .1, piel: '#eab092', ladeo: -5 }));
  const lente = s => f => en(.085 * s, 1.12, .322, gira(0, 14 * s, 0, gira(90, 0, 0, f)));
  a(P(u(lente(1)(toro(.077, .0125)), lente(-1)(toro(.077, .0125)), cap([-.012, 1.135, .335], [.012, 1.135, .335], .009), ...[1, -1].map(s => cap([.158 * s, 1.13, .3], [.2 * s, 1.12, .1], .008))), '#8b1f4d', .009, { r: .25 }));
  a(P(u(...[1, -1].map(s => tubo([[.198 * s, 1.1, .1], [.215 * s, .98, .1], [.17 * s, .9, .02]], .006))), oro, .007));
  const B = (x, y, d = .004) => sobre(cara, x, y, d);
  a(P(tubo([B(.045, 1.212), B(.09, 1.214), B(.13, 1.196)], [.008, .013, .007]), '#b79bd6', .009), P(tubo([B(-.045, 1.222), B(-.085, 1.236), B(-.128, 1.214)], [.008, .013, .007]), '#b79bd6', .009));
  // boca fruncida
  a(P(su(.01, en(...B(-.016, .995, 0), elip(.021, .013, .014)), en(...B(.016, .995, 0), elip(.021, .013, .014)), en(...B(0, .983, 0), elip(.022, .012, .014))), '#d63a63', .007));
  a(P(u(tubo([B(-.052, 1.008), B(-.05, .99), B(-.058, .975)], .0045), tubo([B(.052, 1.008), B(.05, .99), B(.058, .975)], .0045)), '#d99a80', .006));
  // permanente lila y rodete
  const r = azar(11), R = []; const mete = (c, q) => R.push({ f: en(...c, esf(q)), c, r: q });
  for (let i = 0; i < 150; i++) { const y = r() * 1.35 - .35, t = r() * 6.283, s = Math.sqrt(Math.max(0, 1 - y * y)), n = [s * Math.sin(t), y, s * Math.cos(t)]; if (n[2] > .42 && n[1] < .72) continue; if (n[2] > .15 && n[1] < .25) continue; mete([n[0] * .19, 1.13 + n[1] * .175, .09 + n[2] * .175], .044 + r() * .02); }
  for (let i = 0; i < 26; i++) { const y = r() * 2 - 1, t = r() * 6.283, s = Math.sqrt(1 - y * y); mete([s * Math.sin(t) * .06, 1.37 + y * .05, .05 + s * Math.cos(t) * .06], .036); }
  a(P(nube(R), pelo, .013));
  a(P(cap([-.13, 1.36, .02], [.14, 1.42, .06], .008), oro, .009), P(en(.145, 1.423, .06, esf(.02)), rosao, .009));
  if (juego) {
    const brazo = { hombro: [.205, .845, .02], lu: .17, lf: .16, manga: rosa, piel, corta: .82, puño: rosao, r: [.076, .068, .058], tam: .98, rp: .038 }, talla = { cuello: .955, cintura: .5, ingle: .27, pierna: .095 };
    // El bolso va colgado del antebrazo izquierdo, con un hueso para él solo. C: por donde pasa el brazo.
    const C = enBrazo(brazo, 1, .245), bolso = f => en(...C, gira(0, 32, 0, f));
    a(hueso('bolso', P(bolso(en(0, -.205, 0, su(.02, tronco2(), caja(.1, .1, .05, .04)))), '#7e2f8a', .0125), P(bolso(en(0, -.11, 0, caja(.105, .012, .062, .008))), oro, .012, { r: .35 }), P(bolso(en(0, -.088, .0, esf(.02))), oro, .011, { r: .35 }),
      P(bolso(en(0, -.028, 0, gira(90, 0, 0, esc3(1, 1, 1.22, toro(.082, .013))))), '#5d1f68', .011)).map(q => ({ ...q, suelto: 'bolso' })));
    return { nombre: 'pura', partes: [...A, ...brazos(brazo)], huesos: { ...losHuesos({ ...talla, brazo }), bolso: ['antebrazoI', C] }, reparte: repartir(talla), alto: 1.35 };
  }
  // dedo acusador con una pelusa
  a(brazo([-.2, .85, .03], [-.39, .74, .1], [-.36, .93, .27], { t: .78, manga: rosa, piel, rm: [.075, .066], rb: [.042, .038], puño: rosao }));
  a(P(orienta([-.362, .935, .272], [-.02, 1, .12], [.35, 0, 1], mano('indice', 1, 1.05)), piel, .011));
  const pel = []; for (let i = 0; i < 22; i++) { const c = [-.33 + (r() - .5) * .07, 1.185 + (r() - .5) * .05, .305 + (r() - .5) * .06]; pel.push({ f: en(...c, esf(.014 + r() * .012)), c, r: .03 }); }
  a(P(nube(pel, .06), '#a79db4', .009));
  // bolso y plumero
  a(brazo([.2, .85, .03], [.41, .7, .06], [.42, .74, .26], { t: .8, manga: rosa, piel, rm: [.075, .066], rb: [.042, .038], puño: rosao }));
  a(P(orienta([.42, .742, .265], [-.1, .12, 1], [-1, .1, -.1], mano('puño', 1, 1.02)), piel, .011));
  a(P(cap([.385, .6, .31], [.455, 1.04, .33], .016), '#b9713c', .011));
  // plumero: plumas largas que caen
  const pl = [], T = [.462, 1.09, .334]; for (let i = 0; i < 84; i++) { const y = r() * 1.5 - .5, t = r() * 6.283, s = Math.sqrt(Math.max(0, 1 - y * y)), n = [s * Math.sin(t), y, s * Math.cos(t)], l = .75 + r() * .35, q = [.02, .1, .185].map((k, m) => [T[0] + n[0] * k * l, T[1] + n[1] * k * l * 1.15 + [0, .03, .012][m], T[2] + n[2] * k * l]); pl.push({ f: tubo(q, [.012, .03, .007], 4), c: q[1], r: .13 }); }
  a(P(nube(pl, .08), (x, y, z) => mezc('#ff7a2e', '#ffd257', paso(.05, .17, Math.hypot(x - T[0], y - T[1] - .02, z - T[2]))), .0115));
  a(P(en(.47, .39, .12, gira(0, 10, 4, su(.02, esc3(1, 1, 1, tronco2()), caja(.1, .1, .05, .04)))), '#7e2f8a', .0115), P(en(.47, .485, .12, gira(0, 10, 4, caja(.105, .012, .062, .008))), oro, .012, { r: .35 }), P(en(.47, .51, .12, esf(.022)), oro, .01, { r: .35 }));
  a(P(en(.455, .57, .11, gira(90, 0, 0, gira(0, 0, 6, esc3(1, 1, 1.25, toro(.085, .014))))), '#5d1f68', .011));
  function tronco2() { return (x, y, z) => { const w = .15 - (y + .1) * .22; return (Math.max(Math.abs(x) - w, Math.abs(y) - .1, Math.abs(z) - .075 + (y + .1) * .08) - .0) * .85; }; }
  return { partes: A, alto: 1.35 };
};
