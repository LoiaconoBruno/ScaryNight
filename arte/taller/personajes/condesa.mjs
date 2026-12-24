import { P, u, su, resta, inter, encima, debajo, en, gira, esp, esc3, esf, elip, caja, cil, toro, cap, torno, tronco, placa, tubo, curva, poli, nube, azar, orienta, ojo, mano, brazo, mueve, sobre, zona, casc, mezc, mez, paso, G } from '../formas.mjs';
import { hueso, busto, tronco as base } from '../articulado.mjs';
export default ({ juego } = {}) => {
  const piel = '#dfe4fb', noche = '#2a2150', vio = '#4a3590', plata = '#cfcdec', verde = '#46e0a4', guante = '#1f183d', pelo = '#cdc4ea', A = [], a = (...p) => A.push(...p.flat());
  const b = (h, ...p) => a(hueso(h, ...p));
  // falda en tres pisos con ondas
  const piso = (y0, y1, r0, r1, n, f) => { const t = torno([[0, y0], [r0 * .96, y0], [r0, y0 + .03], [mez(r0, r1, .42) * .99, mez(y0, y1, .42)], [r1, y1], [0, y1]]); return (x, y, z) => { const q = Math.atan2(x, z), k = paso(y1, y0, y); return (t(x, y + .018 * Math.sin(q * n + f) * k, z) - .016 * Math.sin(q * n + f) * k) * .86; }; };
  a(P(piso(.02, .6, .6, .4, 16, 0), noche, .021), P(piso(.3, .82, .56, .27, 14, 1), vio, .02), P(piso(.56, 1.04, .43, .13, 12, 2), noche, .018));
  const ribete = (y0, y1, r0, r1, n, f) => { const p = piso(y0, y1, r0, r1, n, f); return (x, y, z) => { const q = Math.atan2(x, z); return Math.max(p(x, y, z) - .007, y - y0 - .042 + .018 * Math.sin(q * n + f)) ; }; };
  a(P(u(ribete(.02, .6, .6, .4, 16, 0), ribete(.3, .82, .56, .27, 14, 1), ribete(.56, 1.04, .43, .13, 12, 2)), plata, .0145));
  // corsé
  const cor = esc3(1, 1, .8, torno([[0, .98], [.125, .99], [.108, 1.06], [.125, 1.18], [.165, 1.3], [.16, 1.38], [.09, 1.44], [0, 1.45]]));
  a(P(cor, vio, .014), P(zona(cor, (x, y, z) => Math.max(Math.abs(x) - .012 - Math.max(0, y - 1.02) * .17, y - 1.36, -z), .008), noche, .01), P(u(...[1.08, 1.14, 1.2, 1.26].flatMap(y => { const w = .02 + (y - 1.02) * .15, p = sobre(cor, -w, y, .008), q = sobre(cor, w, y + .045, .008), p2 = sobre(cor, w, y, .008), q2 = sobre(cor, -w, y + .045, .008); return [cap(p, q, .005), cap(p2, q2, .005)]; })), plata, .006));
  // cuello Médici: abanico de encaje detrás de la cabeza
  const fan = (x, y, z) => { const X = x, Y = y - 1.4, q = Math.atan2(X, Y), R = Math.hypot(X, Y), borde = .37 + .017 * Math.abs(Math.sin(q * 9)); const d2 = Math.max(R - borde, Math.abs(q) - 1.95, .1 - R); const agu = .021 - Math.hypot(R - .305, (((q + 1.95) / .2618) % 1 - .5) * .2618 * R); const d = Math.max(d2, agu), zz = z + .085 + R * .28 - .22 * R * R; return Math.max(d, Math.abs(zz) - .0125) * .85; };
  a(P(fan, plata, .0115));
  // cuello, gargantilla, cabeza severa
  const cara = su(.06, en(0, 1.79, .03, elip(.13, .155, .135)), en(0, 1.655, .055, elip(.075, .07, .08)), esp(en(.07, 1.735, .1, elip(.04, .03, .04)))), B = (x, y, d = .003) => sobre(cara, x, y, d);
  a(P(su(.025, cara, cap([0, 1.4, 0], [0, 1.66, .03], .05, .044), en(0, 1.39, .02, elip(.13, .05, .09)), tubo([[0, 1.79, .155], [0, 1.755, .185], [0, 1.725, .19]], [.016, .018, .017]), esp(en(.13, 1.75, .01, elip(.018, .036, .026)))), (x, y, z) => mezc('#b9a6ee', piel, paso(.02, .075, Math.hypot(Math.abs(x) - .085, y - 1.715, (z - .13) * .7))), .0115));
  a(P(en(0, 1.52, .012, gira(6, 0, 0, toro(.05, .017))), noche, .009), P(en(0, 1.505, .07, gira(8, 0, 0, elip(.02, .028, .013))), verde, .007, { e: 1.0 }));
  a(ojo(.056, 1.79, .137, .036, { p: .5, mira: [0, -.12], par: .5, piel: '#9f8fdd', blanco: '#f4ffe6', e: .12, ladeo: 4 }), ojo(-.056, 1.79, .137, .036, { p: .5, mira: [0, -.12], par: .5, piel: '#9f8fdd', blanco: '#f4ffe6', e: .12, ladeo: -4 }));
  a(P(u(...[1, -1].map(s => tubo([B(.02 * s, 1.862), B(.06 * s, 1.888), B(.108 * s, 1.868)], [.005, .0075, .003]))), noche, .006), P(u(...[1, -1].map(s => cap([.088 * s, 1.788, .148], [.112 * s, 1.802, .138], .0055, .001))), noche, .005));
  a(P(u(tubo([B(-.028, 1.66), B(0, 1.662), B(.028, 1.66)], [.004, .0085, .004]), tubo([B(-.02, 1.65), B(0, 1.648), B(.02, 1.65)], [.003, .007, .003])), '#5b2a7d', .005), P(en(...B(.05, 1.672, .002), esf(.0062)), noche, .0045));
  // pelo: una torre con velas
  const torre = torno([[0, 1.8], [.135, 1.83], [.175, 1.93], [.18, 2.06], [.155, 2.22], [.16, 2.32], [.12, 2.43], [0, 2.47]]);
  a(P(resta(.02, su(.03, (x, y, z) => { const q = Math.atan2(x, z + .02); return (torre(x, y, z + .02) - .0095 * Math.sin(q * 3 + y * 21)) * .85; }, en(0, 1.8, -.06, elip(.145, .15, .11))), en(0, 1.76, .16, elip(.115, .155, .13))), (x, y, z) => mezc(noche, pelo, paso(.0, .16, Math.abs(((Math.atan2(x, z + .02) / 6.283 * 3 + y * 1.0) % 1 + 1) % 1 - .5) - .1)), .014));
  a(P(u(...[1, -1].flatMap(s => [0, 1].map(i => tubo(Array.from({ length: 9 }, (_, k) => [s * (.15 + i * .02) + .016 * Math.sin(k * 1.9 + i), 1.8 - k * .042 - i * .02, .045 - i * .06 + .016 * Math.cos(k * 1.9 + i)]), [.03, .032, .031, .03, .028, .026, .022, .016, .004], 3)))), pelo, .0105));
  const V = [[0, 2.46, .0, .12], [-.105, 2.36, .06, .1], [.105, 2.36, .06, .1], [-.145, 2.14, .11, .085], [.145, 2.14, .11, .085]];
  a(P(u(...V.map(([x, y, z, h]) => cap([x, y - .03, z], [x, y + h, z], .0165))), '#efeaff', .009), P(u(...V.map(([x, y, z]) => en(x, y - .015, z, cil(.01, .036, .006)))), plata, .009), P(u(...V.map(([x, y, z, h]) => su(.01, en(x, y + h + .04, z, elip(.015, .022, .015)), cap([x, y + h + .05, z], [x + .004, y + h + .088, z], .0095, .002)))), verde, .007, { e: 1.9 }));
  // brazos recogidos, guantes largos y abanico cerrado
  a(brazo([-.155, 1.34, 0], [-.31, 1.1, .08], [-.07, 1.06, .235], { t: .38, manga: vio, piel: guante, rm: [.066, .05], rb: [.036, .03], puño: plata }), brazo([.155, 1.34, 0], [.31, 1.08, .08], [.09, 1.04, .25], { t: .38, manga: vio, piel: guante, rm: [.066, .05], rb: [.036, .03], puño: plata }));
  a(P(orienta([-.075, 1.06, .235], [1, -.05, .3], [.2, -.3, -1], mano('puño', 1, .82)), guante, .009), P(orienta([.095, 1.04, .255], [-1, .1, .25], [-.2, -.2, -1], mano('abierta', 1, .82)), guante, .009));
  a(P(orienta([-.015, 1.14, .272], [.28, 1, .1], [0, 0, 1], su(.006, placa([[-.012, -.17], [.012, -.17], [.034, .15], [0, .17], [-.034, .15]], .014, .005))), plata, .008));
  return { partes: A, alto: 2.3, ...(juego && { huesos: base({ cuello: 1.52, cintura: 1 }), reparte: busto({ cuello: 1.52, cintura: 1 }) }) };
};
