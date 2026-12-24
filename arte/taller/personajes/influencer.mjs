import { P, u, su, resta, inter, encima, debajo, en, gira, esp, esc3, esf, elip, caja, cil, toro, cap, torno, placa, tubo, curva, poli, nube, azar, orienta, ojo, mano, brazo, mueve, sobre, zona, mezc, paso, G } from '../formas.mjs';
import { hueso, brazos, repartir, cuerpo } from '../articulado.mjs';
export default ({ juego } = {}) => {
  const piel = '#c98455', ama = '#ffc62b', amao = '#f0a312', malla = '#3a2c52', bota = '#fff4e2', pelo = '#4d2350', rosa = '#ff5f98', A = [], a = (...p) => A.push(...p.flat());
  // piernas: una rodilla hacia dentro, botas con plataforma
  a(P(su(.05, tubo([[.09, .8, 0], [.1, .46, .05], [.15, .2, .0]], [.09, .066, .055]), tubo([[-.09, .8, 0], [-.1, .46, .02], [-.12, .2, 0]], [.09, .066, .055]), en(0, .82, 0, elip(.17, .1, .14))), malla, .02));
  const bot = (x, g) => mueve([
    P(su(.05, en(0, .13, .05, elip(.08, .075, .145)), cap([0, .16, -.03], [0, .27, -.03], .075, .078)), bota, .015), P(en(0, .035, .045, esc3(1, 1, 1.7, cil(.035, .096, .012))), rosa, .015),
    P(en(0, .27, -.03, toro(.07, .022)), bota, .013), P(u(...[.14, .175, .21].map(y => cap([-.035, y, .115 - (y - .14) * 1.4], [.035, y, .115 - (y - .14) * 1.4], .008))), rosa, .008)], { p: [x, 0, 0], g: [0, g, 0] });
  a(bot(.155, 24), bot(-.125, -10));
  // campera inflada: rollos
  const rollo = (y, r, h = .082) => en(0, y, 0, elip(r, h, r * .84));
  const inflada = su(.022, rollo(.8, .235, .075), rollo(.92, .265), rollo(1.045, .268), rollo(1.165, .235, .078));
  a(P(inflada, ama, .018));
  a(P(en(0, 1.265, .0, gira(8, 0, 0, u(toro(.115, .05), en(0, .06, -.005, toro(.12, .045))))), amao, .016));
  a(P(tubo(Array.from({ length: 16 }, (_, i) => sobre(inflada, 0, .755 + i * .0305, .002)), .0105, 2), bota, .0085));
  // cabeza
  const cara = su(.08, en(0, 1.56, 0, elip(.2, .215, .195)), en(0, 1.42, .06, elip(.105, .085, .1)));
  a(P(su(.025, cara, cap([0, 1.25, 0], [0, 1.42, .01], .058), en(0, 1.505, .2, elip(.028, .026, .035)), esp(en(.2, 1.52, -.01, elip(.03, .05, .038)))), (x, y, z) => mezc('#e07b57', piel, paso(.02, .07, Math.min(Math.hypot(Math.abs(x) - .125, y - 1.475, (z - .15) * .8), 9))), .014));
  // ojos de susto y sonrisa para la cámara
  a(ojo(.083, 1.585, .145, .08, { p: .32, mira: [.42, .1], piel }), ojo(-.083, 1.585, .145, .08, { p: .32, mira: [.42, .1], piel }));
  const B = (x, y, d = .004) => sobre(cara, x, y, d);
  a(P(tubo([B(.035, 1.7), B(.09, 1.735), B(.15, 1.69)], [.007, .013, .006]), pelo, .009), P(tubo([B(-.035, 1.7), B(-.09, 1.735), B(-.15, 1.69)], [.007, .013, .006]), pelo, .009));
  const pest = s => u(...[[.11, 1.655, 25], [.14, 1.64, 45], [.16, 1.612, 65]].map(([x, y, g]) => cap([s * x, y, .19 - (x - .1) * .9], [s * (x + .035 * Math.sin(g * G)), y + .035 * Math.cos(g * G), .195 - (x - .1) * .9], .007, .002)));
  a(P(u(pest(1), pest(-1)), '#1a1222', .006));
  const boca = poli(curva([[-.092, 1.468], [-.045, 1.452], [0, 1.447], [.045, 1.452], [.092, 1.468], [.07, 1.415], [0, 1.383], [-.07, 1.415]], 5, true));
  a(P(zona(cara, (x, y, z) => Math.max(boca(x, y) - .008, -z), .003), '#7c2136', .007), P(zona(cara, (x, y, z) => Math.max(boca(x, y) + .004, -z), .008), '#fffdf6', .007));
  // pelo: dos rodetes enormes
  const casco = resta(.03, en(0, 1.59, -.02, elip(.228, .23, .222)), en(0, 1.5, .19, elip(.185, .2, .2)), en(0, 1.28, 0, caja(.4, .1, .4)));
  a(P(su(.03, casco, tubo([[.02, 1.79, .12], [.12, 1.74, .19], [.19, 1.64, .15]], [.035, .042, .018]), tubo([[.02, 1.79, .12], [-.1, 1.745, .19], [-.19, 1.64, .15]], [.035, .042, .018])), pelo, .015));
  const rod = s => en(.185 * s, 1.84, -.03, (x, y, z) => { const r = Math.sqrt(x * x + y * y + z * z), t = Math.atan2(y, x * s); return (r - .118 - .0055 * Math.sin(t * 2 + r * 60 + z * 26)) * .8; });
  a(P(u(rod(1), rod(-1)), pelo, .012), P(u(...[1, -1].map(s => en(.135 * s, 1.765, -.02, gira(0, 0, -38 * s, toro(.062, .026))))), rosa, .011));
  a(P(u(...[1, -1].map(s => tubo([[.185 * s, 1.66, .13], [.215 * s, 1.54, .13], [.2 * s, 1.42, .14], [.225 * s, 1.34, .15]], [.02, .024, .019, .004]))), rosa, .01));
  a(P(u(...[1, -1].map(s => en(.222 * s, 1.43, 0, gira(90, 0, 0, gira(0, 0, 70 * s, toro(.05, .009)))))), '#ffd873', .009, { r: .3 }));
  if (juego) {
    // en el juego tiene las manos libres y el móvil colgado al cuello
    const brazo = { hombro: [.2, 1.18, 0], lu: .21, lf: .2, manga: ama, piel, corta: .92, bolas: 5, r: [.098, .09, .072] }, talla = { cuello: 1.29, cintura: .95, ingle: .78, rodilla: .45, pierna: .1 };
    a(hueso('torso', P(en(.02, .99, .262, gira(-6, 0, 5, caja(.052, .095, .011, .01))), rosa, .011), P(en(.02, .99, .275, gira(-6, 0, 5, caja(.044, .083, .003, .002))), '#bdf3ff', .009, { e: .9 }), P(tubo([[.09, 1.27, .1], [.09, 1.16, .225], [.03, 1.08, .262], [-.05, 1.16, .225], [-.09, 1.27, .1]], .007), malla, .009)));
    return { nombre: 'vane', partes: [...A, ...brazos(brazo)], huesos: cuerpo({ ...talla, brazo }), reparte: repartir(talla) };
  }
  // mangas infladas
  const mangas = (h, e, w) => { const c = curva([h, e, w], 8), n = 5; return P(su(.018, ...Array.from({ length: n }, (_, i) => { const q = c[Math.round((c.length - 1) * (.06 + i * .185))]; return en(...q, esf(.098 - i * .007)); })), ama, .016); };
  const h1 = [-.21, 1.18, 0], e1 = [-.45, 1.06, .06], w1 = [-.4, 1.33, .2], h2 = [.21, 1.18, 0], e2 = [.44, 1.12, .1], w2 = [.53, 1.32, .28];
  a(mangas(h1, e1, w1), mangas(h2, e2, w2));
  a(P(cap([-.405, 1.29, .18], [-.395, 1.36, .21], .04), piel, .012), P(orienta([-.395, 1.355, .21], [.12, 1, .1], [.05, 0, 1], mano('v', 1, 1.12)), piel, .011));
  a(P(cap([.52, 1.29, .265], [.545, 1.36, .3], .04), piel, .012), P(orienta([.545, 1.35, .295], [.25, .7, .35], [-.8, .1, .6], mano('puño', -1, 1.12)), piel, .011));
  // palo selfie, móvil y aro de luz
  const F = [.8, 1.98, .56], hacia = [-F[0], 1.55 - F[1], -F[2]];
  a(P(cap([.5, 1.3, .3], F, .014, .011), '#e9e2d4', .01), P(cap([.5, 1.3, .3], [.575, 1.47, .37], .023), malla, .012));
  a(P(orienta(F, [0, 1, 0], hacia, caja(.055, .1, .011, .01)), rosa, .01), P(orienta(F, [0, 1, 0], hacia, en(0, 0, .012, caja(.047, .09, .003, .002))), '#bdf3ff', .009, { e: .9 }));
  a(P(orienta(F, [0, 1, 0], hacia, u(en(.03, .065, -.012, esf(.013)), en(.03, .035, -.012, esf(.013)))), '#241a33', .007, { r: .2 }));
  a(P(orienta(F, [0, 1, 0], hacia, gira(90, 0, 0, toro(.165, .019))), '#fff3cf', .013, { e: 1.6 }));
  return { partes: A };
};
