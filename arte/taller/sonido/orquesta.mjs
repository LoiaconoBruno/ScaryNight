// Instrumentos hechos con números. Todo el audio de ScaryNight es original: no hay ni una muestra ajena.
export const SR = 22050;
const TAU = Math.PI * 2, { sin, cos, exp, abs, min, max, floor, round, tanh } = Math;

let semilla = 7;
export const siembra = n => { semilla = (n * 48271) % 2147483647 || 1; };
export const azar = () => (semilla = semilla * 48271 % 2147483647) / 2147483647;
export const entre = (a, b) => a + (b - a) * azar();
export const ruido = () => azar() * 2 - 1;

// ---------- Notas y acordes ----------

const LETRAS = { C: 0, D: 2, E: 4, F: 5, G: 7, A: 9, B: 11 };
const altura = s => LETRAS[s[0]] + (s[1] === '#' ? 1 : s[1] === 'b' ? -1 : 0);
export const midi = s => { const m = /^([A-G][#b]?)(-?\d)$/.exec(s); if (!m) throw Error('nota rara: ' + s); return altura(m[1]) + 12 * (+m[2] + 1); };
export const hz = m => 440 * 2 ** ((m - 69) / 12);

/** «E5:1 D#5:.5 -:1 A3+C4:2» → notas con su comienzo y su duración, en pulsos. */
export const leer = (texto, largo) => {
  let t = 0; const notas = [];
  for (const x of texto.replaceAll('|', ' ').trim().split(/\s+/)) { const [n, d = 1] = x.split(':'); if (n !== '-') notas.push({ t, d: +d, m: n.split('+').map(midi) }); t += +d; }
  if (largo !== undefined && abs(t - largo) > .001) throw Error(`la melodía dura ${t} pulsos y no ${largo}: ${texto.slice(0, 40)}`);
  return notas;
};

const TIPOS = { '': [0, 4, 7], m: [0, 3, 7], 7: [0, 4, 7, 10], m7: [0, 3, 7, 10], maj7: [0, 4, 7, 11], dim: [0, 3, 6, 9], 6: [0, 4, 7, 9], m6: [0, 3, 7, 9], m7b5: [0, 3, 6, 10] };
export const acorde = s => { const m = /^([A-G][#b]?)(maj7|m7b5|m7|m6|dim|m|7|6)?$/.exec(s), raiz = altura(m[1]); return { raiz, tonos: TIPOS[m[2] ?? ''].map(i => (raiz + i) % 12) }; };
/** Coloca las notas de un acorde alrededor de una altura. */
export const voces = (ac, centro, cuantas = 3) => { const lista = []; for (let m = centro - 5; lista.length < cuantas; m++) if (ac.tonos.includes(((m % 12) + 12) % 12)) lista.push(m); return lista; };
/** La raíz (o la quinta) lo más cerca posible de una altura. */
export const grave = (pc, cerca) => { let m = pc; while (m < cerca - 6) m += 12; return m; };

// ---------- Filtros y osciladores ----------

export class Filtro {
  constructor(tipo, f, q = .707) { this.a = this.b = 0; this.pon(tipo, f, q); }
  pon(tipo, f, q = .707) {
    const w = TAU * min(max(f, 10), SR * .46) / SR, c = cos(w), al = sin(w) / (2 * q), z = 1 + al;
    const [x, y] = tipo === 'bajo' ? [(1 - c) / 2, 1 - c] : tipo === 'alto' ? [(1 + c) / 2, -1 - c] : [al, 0];
    this.b0 = x / z; this.b1 = y / z; this.b2 = (tipo === 'banda' ? -al : x) / z; this.a1 = -2 * c / z; this.a2 = (1 - al) / z;
    return this;
  }
  paso(x) { const y = this.b0 * x + this.a; this.a = this.b1 * x - this.a1 * y + this.b; this.b = this.b2 * x - this.a2 * y; return y; }
}
const blep = (p, d) => p < d ? (p /= d, p + p - p * p - 1) : p > 1 - d ? (p = (p - 1) / d, p * p + p + p + 1) : 0;
export const sierra = (p, d) => 2 * p - 1 - blep(p, d);
const pulso = (p, d, w = .5) => (p < w ? 1 : -1) + blep(p, d) - blep((p + 1 - w) % 1, d);

export const hace = (seg, f) => { const o = new Float32Array(max(1, round(seg * SR))); for (let i = 0; i < o.length; i++) o[i] = f(i / SR, i); return o; };
/** Ataque, caída, sostén y suelta. */
const env = (t, dur, a, d, s, r) => { const v = x => x < a ? x / a : s + (1 - s) * exp(-(x - a) / d); return t <= dur ? v(t) : max(0, v(dur) * (1 - (t - dur) / r)); };
export const filtra = (o, ...pasos) => { for (const [tipo, f, q] of pasos) { const g = new Filtro(tipo, f, q); for (let i = 0; i < o.length; i++) o[i] = g.paso(o[i]); } return o; };
export const suma = (...partes) => { const n = max(...partes.map(([o, t = 0]) => o.length + round(t * SR))), s = new Float32Array(n); for (const [o, t = 0, v = 1] of partes) { const k = round(t * SR); for (let i = 0; i < o.length; i++) if (i + k >= 0) s[i + k] += o[i] * v; } return s; };
export const bordes = (o, a = .002, r = .01) => { const n = o.length, x = round(a * SR), y = round(r * SR); for (let i = 0; i < x && i < n; i++) o[i] *= i / x; for (let i = 0; i < y && i < n; i++) o[n - 1 - i] *= i / y; return o; };

// ---------- Cuerda pulsada (Karplus-Strong) ----------

const pulsada = (f, seg, { t60 = .6, brillo = 2500, s = .5 } = {}) => {
  const p = SR / f - s, L = max(2, floor(p)), fr = p - L, C = (1 - fr) / (1 + fr), g = 10 ** (-3 / (f * t60)), b = new Float32Array(L), filtro = new Filtro('bajo', brillo, .6), o = new Float32Array(round(seg * SR));
  let media = 0; for (let i = 0; i < L; i++) media += b[i] = filtro.paso(filtro.paso(ruido()) + ruido() * .15); media /= L; for (let i = 0; i < L; i++) b[i] -= media;
  let k = 0, ant = 0, ax = 0, ay = 0, pico = 1e-6;
  for (let i = 0; i < o.length; i++) { const x = b[k], y = g * ((1 - s) * x + s * ant); ant = x; const z = C * y + ax - C * ay; ax = y; ay = z; b[k] = z; k = (k + 1) % L; o[i] = x; pico = max(pico, abs(x)); }
  for (let i = 0; i < o.length; i++) o[i] /= pico;
  return bordes(o, .001, .02);
};
export const pizz = (f, dur) => filtra(pulsada(f, min(.8, dur + .25), { t60: .5, brillo: 1900 }), ['bajo', 3200]);
export const guitarra = (f, dur) => pulsada(f, dur + .3, { t60: 1.6, brillo: 2600 });
export const clavecin = (f, dur) => { const o = suma([pulsada(f, dur + .12, { t60: 2.4, brillo: 7000, s: .28 }), 0, .8], [pulsada(f * 2.003, dur + .12, { t60: 1.6, brillo: 7500, s: .25 }), .003, .45], [hace(.012, t => ruido() * exp(-t * 500)), 0, .3]); return bordes(o, .001, .09); };

// ---------- Láminas y campanas ----------

const parciales = (f, seg, lista, golpe = 0) => hace(seg, t => { let y = golpe ? ruido() * golpe * exp(-t * 700) : 0; for (const [k, v, d] of lista) if (f * k < SR * .47) y += v * exp(-t * d) * sin(TAU * f * k * t); return y * min(1, t * 900); });
export const celesta = f => parciales(f, 1.5, [[1, .8, 3.2], [4, .22, 9], [6.8, .1, 22], [2, .08, 5]], .05);
export const cajita = f => parciales(f, 1.7, [[1, .7, 3], [2.01, .16, 4.5], [5.42, .24, 14], [8.9, .08, 30]], .04);
export const xilo = f => parciales(f, .5, [[1, .9, 13], [3, .38, 26], [6.1, .16, 48]], .22);
export const marimba = f => parciales(f, .9, [[1, .95, 6.5], [3.98, .28, 20], [9.2, .08, 45]], .1);
export const vibrafono = (f, dur) => { const o = parciales(f, dur + 1.1, [[1, .8, 1.9], [4, .2, 5], [10, .04, 14]], .03); for (let i = 0; i < o.length; i++) o[i] *= .78 + .22 * sin(TAU * 5.6 * i / SR); return bordes(o, .001, .3); };
export const campana = (f, seg = 3.5) => parciales(f, seg, [[.5, .5, .9], [1, .8, 1.3], [1.19, .55, 1.6], [1.5, .3, 2.2], [2, .6, 2.1], [2.52, .3, 3.4], [2.67, .25, 3.8], [3.01, .3, 4.6], [4.16, .18, 7]], .1);
export const piano = (f, dur) => { const n = min(9, floor(SR * .45 / f)), v = Array.from({ length: n }, (_, k) => [(k + 1) * (1 + .0005 * (k + 1) ** 2), .75 / (k + 1) ** 1.25, 1.3 + k * 1.15 + f / 420]); return bordes(parciales(f, dur + .25, v, .1), .001, .18); };

// ---------- Vientos, teclas y arcos ----------

const armonico = (f, dur, pesos, { a = .02, d = .3, s = .8, r = .05, vib = 0, vf = 5.4, soplo = 0 } = {}) => {
  const n = pesos.filter((_, k) => f * (k + 1) < SR * .46).length, nor = 1 / pesos.slice(0, n).reduce((x, y) => x + y, 1e-6); let fase = azar();
  return hace(dur + r, t => { fase += f * (1 + vib * min(1, max(0, t - .16) * 5) * sin(TAU * vf * t)) / SR; let y = 0; for (let k = 0; k < n; k++) y += pesos[k] * sin(TAU * (k + 1) * fase); return (y * nor * 1.6 + (soplo ? ruido() * soplo : 0)) * env(t, dur, a, d, s, r); });
};
const formado = (f, centros, base = .05) => Array.from({ length: 22 }, (_, k) => base / (k + 1) + centros.reduce((s, [c, w, v]) => s + v * exp(-((((k + 1) * f - c) / w) ** 2)), 0));
export const clarinete = (f, dur) => armonico(f, dur, [1, .03, .5, .04, .26, .04, .14, .03, .07, .02, .03], { a: .025, vib: .004, soplo: .008 });
export const fagot = (f, dur) => armonico(f, dur, formado(f, [[470, 260, 1], [1150, 300, .3]], .25), { a: .02, d: .12, s: .7, vib: .004, soplo: .01 });
export const tuba = (f, dur) => armonico(f, dur, [1, .75, .5, .3, .18, .1, .06, .03], { a: .028, d: .16, s: .72, r: .05 });
export const flauta = (f, dur) => armonico(f, dur, [1, .22, .08, .03], { a: .045, vib: .007, soplo: .035 });
export const organo = (f, dur, reg = [1, .75, .5, .45, 0, .25, 0, .2]) => { const o = armonico(f, dur, reg, { a: .008, s: 1, r: .03, vib: .004, vf: 6.3 }); for (let i = 0; i < o.length; i++) o[i] *= .88 + .12 * sin(TAU * 6.3 * i / SR); return o; };
export const tubos = (f, dur) => armonico(f, dur, [1, .7, .32, .5, .08, .2, .02, .3, 0, 0, 0, .1, 0, 0, 0, .12], { a: .07, s: 1, r: .16, soplo: .01 });

const sierras = (f, dur, { des = [1], corte = 2000, abre = 0, da = .05, dd = .2, q = .8, a = .02, d = .3, s = .8, r = .06, vib = 0, w = 0 } = {}) => {
  const fases = des.map(() => azar()), g = new Filtro('bajo', corte, q), h = new Filtro('bajo', corte * 1.4, .6);
  return hace(dur + r, (t, i) => {
    if (abre && i % 24 === 0) { const c = corte + abre * (t < da ? t / da : exp(-(t - da) / dd)); g.pon('bajo', c, q); h.pon('bajo', c * 1.4, .6); }
    const v = 1 + vib * min(1, max(0, t - .12) * 4) * sin(TAU * 5.3 * t); let y = 0;
    for (let k = 0; k < des.length; k++) { const dp = f * des[k] * v / SR; fases[k] = (fases[k] + dp) % 1; y += w ? pulso(fases[k], dp, w) : sierra(fases[k], dp); }
    return h.paso(g.paso(y / des.length)) * env(t, dur, a, d, s, r);
  });
};
export const metal = (f, dur) => sierras(f, dur, { des: [1, 1.004, .5], corte: 500 + f * .8, abre: 2600, da: .035, dd: .16, a: .018, d: .2, s: .7, vib: .006 });
export const trompeta = (f, dur) => sierras(f, dur, { des: [1, 1.003], corte: 900 + f, abre: 3000, da: .03, dd: .25, a: .015, d: .2, s: .75, vib: .008 });
export const sordina = (f, dur) => filtra(sierras(f, dur, { des: [1], corte: 3500, a: .02, d: .2, s: .7, vib: .008 }), ['banda', 1500, 1.1]).map(x => x * 2.4);
export const trombon = (f, dur) => sierras(f, dur, { des: [1, 1.002], corte: 350 + f, abre: 1700, da: .05, dd: .3, a: .03, s: .8, vib: .007 });
export const cuerdas = (f, dur) => sierras(f, dur, { des: [1, 1.006, .9945, 1.002], corte: 1500 + f, q: .6, a: .11, s: .95, r: .22, vib: .005 });
export const arco = (f, dur) => sierras(f, dur, { des: [1, 1.005, .996], corte: 1700 + f, q: .7, a: .018, d: .14, s: .55, r: .07, vib: .004 });
export const violin = (f, dur) => filtra(sierras(f, dur, { des: [1, 1.0015], corte: 3600, q: .7, a: .05, s: .95, r: .09, vib: .011 }), ['alto', 260]);
export const acordeon = (f, dur) => sierras(f, dur, { des: [1, 1.0065, 2.002, .9955], corte: 2900, q: .7, a: .03, s: .95, r: .06, w: .28 });
export const bajo = (f, dur) => { const o = sierras(f, dur, { des: [1, 1.003], corte: 240, abre: 900, da: .008, dd: .09, q: 1.1, a: .006, d: .22, s: .6, r: .04 }); let p = 0; for (let i = 0; i < o.length; i++) { p += f / SR; o[i] = tanh(o[i] * 1.5 + .55 * sin(TAU * p) * env(i / SR, dur, .006, .22, .6, .04)); } return o; };

/** Theremín: una sola voz que resbala de nota en nota y tiembla. notas en segundos: {t, d, f}. */
export const theremin = (notas, seg, { vib = .014, vf = 5.6, liga = .055 } = {}) => {
  let f = notas[0].f, fase = 0, v = 0, k = 0;
  return hace(seg, t => {
    while (k < notas.length - 1 && t >= notas[k + 1].t) k++;
    const n = notas[k], suena = t >= n.t && t < n.t + n.d * .96;
    f += (n.f - f) * (1 - exp(-1 / (liga * SR))); v += ((suena ? 1 : 0) - v) * (1 - exp(-1 / ((suena ? .05 : .07) * SR)));
    fase += f * (1 + vib * min(1, max(0, t - n.t - .1) * 3) * sin(TAU * vf * t)) / SR;
    return v * (sin(TAU * fase) + .22 * sin(TAU * 2 * fase) + .07 * sin(TAU * 3 * fase));
  });
};

// ---------- Percusión ----------

const seno = (f, seg, cae, amp) => { let p = 0; return hace(seg, t => { p += (typeof f === 'function' ? f(t) : f) / SR; return sin(TAU * p) * (typeof amp === 'function' ? amp(t) : exp(-t * cae)); }); };
const soplo = (seg, cae, ...pasos) => filtra(hace(seg, t => ruido() * (typeof cae === 'function' ? cae(t) : exp(-t * cae))), ...pasos);
export { seno, soplo };
export const bombo = () => suma([seno(t => 46 + 120 * exp(-t * 34), .32, 10), 0, 1], [soplo(.02, 260, ['bajo', 3000]), 0, .5]).map(x => tanh(x * 1.5));
export const caja = () => suma([seno(195, .18, 24), 0, .5], [seno(330, .14, 32), 0, .25], [soplo(.24, 19, ['alto', 1400]), 0, .75]);
export const escobilla = () => soplo(.16, t => min(1, t * 60) * exp(-t * 24), ['banda', 4600, .6]).map(x => x * 1.8);
export const charles = (abierto = false) => soplo(abierto ? .34 : .07, abierto ? 13 : 70, ['alto', 6800]);
export const plato = (seg = 1.9) => suma([soplo(seg, 2.8, ['alto', 3600]), 0, .8], [parciales(1, seg, [[3187, .1, 4], [4211, .1, 4], [5423, .1, 5], [7012, .08, 5]]), 0, .7]);
export const palmas = () => suma(...[0, .011, .021].map((t, i) => [soplo(i === 2 ? .16 : .02, i === 2 ? 26 : 160, ['banda', 1350, .9]), t, i === 2 ? 2.2 : 1.7]));
export const palitos = () => seno(2450, .09, 60);
export const madera = (f = 900) => suma([seno(f, .09, 48), 0, .9], [seno(f * 2.4, .05, 90), 0, .3], [soplo(.008, 400), 0, .25]);
export const castanuela = () => suma([soplo(.05, 90, ['banda', 2700, 2]), 0, 3], [soplo(.05, 110, ['banda', 3300, 2]), .012, 2]);
export const maraca = () => soplo(.06, t => min(1, t * 90) * exp(-t * 60), ['alto', 5600]);
export const guiro = (seg = .2) => { let p = 0; return soplo(seg, t => { p += (52 + 160 * t) / SR; return (p % 1 < .4 ? 1 : .08) * min(1, t * 40) * (1 - t / seg * .5); }, ['banda', 3300, 1]).map(x => x * 1.8); };
export const timbal = f => suma([parciales(f, 1.6, [[1, .9, 3.2], [1.5, .45, 4.5], [1.98, .3, 6], [2.44, .16, 8]]), 0, .9], [soplo(.06, 60, ['bajo', 700]), 0, .8]);
export const tom = f => suma([seno(t => f * (1 + .6 * exp(-t * 30)), .3, 13), 0, .9], [soplo(.03, 130, ['bajo', 2500]), 0, .3]);
export const cencerro = () => { let a = 0, b = 0; return filtra(hace(.22, t => { a = (a + 562 / SR) % 1; b = (b + 845 / SR) % 1; return (pulso(a, 562 / SR) + pulso(b, 845 / SR)) * .5 * exp(-t * 17); }), ['banda', 1500, .7]); };
export const pandereta = () => suma([soplo(.14, 26, ['alto', 6500]), 0, .7], [parciales(1, .2, [[6120, .2, 24], [7430, .2, 28], [8350, .15, 30]]), 0, .6]);
export const redoble = (seg, crece = true) => { const o = new Float32Array(round((seg + .25) * SR)), c = caja(); for (let t = 0; t < seg; t += entre(.026, .034)) { const v = (crece ? .16 + .84 * (t / seg) ** 2 : .6) * entre(.7, 1), k = round(t * SR); for (let i = 0; i < c.length * .6 && i + k < o.length; i++) o[i + k] += c[i] * v * .55; } return o; };

// ---------- Mezcla ----------

const PEINES = [1116, 1188, 1277, 1356, 1422, 1491].map(n => round(n / 2)), PASOS = [556, 441, 341].map(n => round(n / 2));
/** Eco de sala. Si es un bucle, da dos vueltas para que la cola empalme con el principio. */
const sala = (entra, tam, bucle) => {
  const n = entra.length, o = new Float32Array(n), pe = PEINES.map(k => new Float32Array(k)), lp = PEINES.map(() => 0), pa = PASOS.map(k => new Float32Array(k)), previo = round(.018 * SR);
  for (let v = bucle ? 0 : 1; v < 2; v++) for (let i = 0; i < n; i++) {
    const c = i + v * n, x = i >= previo ? entra[i - previo] : bucle ? entra[(i - previo + n) % n] : 0; let y = 0;
    for (let k = 0; k < pe.length; k++) { const b = pe[k], j = c % b.length, z = b[j]; lp[k] = z * .62 + lp[k] * .38; b[j] = x + lp[k] * tam; y += z; }
    for (const b of pa) { const j = c % b.length, z = b[j]; b[j] = y + z * .5; y = z - y * .5; }
    if (v === 1) o[i] = y * .3;
  }
  return o;
};
export class Mezcla {
  constructor(seg, bucle = false) { this.n = round(seg * SR); this.d = new Float32Array(this.n); this.e = new Float32Array(this.n); this.bucle = bucle; }
  pon(t, o, vol = 1, eco = .15) {
    let j = round(t * SR); const n = this.n;
    for (let i = 0; i < o.length; i++, j++) { let k = j; if (k < 0 || k >= n) { if (!this.bucle) { if (k < 0) continue; break; } k = ((k % n) + n) % n; } const v = o[i] * vol; this.d[k] += v; this.e[k] += v * eco; }
    return this;
  }
  fin({ tam = .8, rms = .13, pico = .92, grave: g = 38 } = {}) {
    const r = sala(this.e, tam, this.bucle), o = new Float32Array(this.n), f = new Filtro('alto', g);
    if (this.bucle) for (let i = this.n - 4000; i < this.n; i++) f.paso(this.d[i] + r[i]);
    for (let i = 0; i < this.n; i++) o[i] = f.paso(this.d[i] + r[i]);
    return nivela(o, rms, pico);
  }
}
/** Lleva el volumen a un nivel parejo y redondea los picos sin que chasqueen. */
export const nivela = (o, rms = .13, pico = .92) => {
  const bloque = round(.4 * SR), niveles = []; for (let i = 0; i < o.length; i += bloque) { let s = 0, k = 0; for (; k < bloque && i + k < o.length; k++) s += o[i + k] ** 2; niveles.push(Math.sqrt(s / k)); }
  niveles.sort((a, b) => b - a); const fuerte = niveles[floor(niveles.length * .2)] || 1e-6, g = rms / fuerte; let techo = 0;
  for (let i = 0; i < o.length; i++) { const x = o[i] * g; o[i] = abs(x) < .5 ? x : Math.sign(x) * (.5 + .5 * tanh((abs(x) - .5) / .5)); techo = max(techo, abs(o[i])); }
  if (techo > pico) for (let i = 0; i < o.length; i++) o[i] *= pico / techo;
  return o;
};
/** Con eco y a tope de volumen: para los efectos. */
export const acaba = (o, { eco = 0, tam = .7, cola = eco ? .7 : 0, pico = .85 } = {}) => {
  const m = new Mezcla(o.length / SR + cola); m.pon(0, o, 1, eco); const r = eco ? sala(m.e, tam, false) : null, s = m.d; let t = 1e-6;
  for (let i = 0; i < s.length; i++) { if (r) s[i] += r[i]; t = max(t, abs(s[i])); } for (let i = 0; i < s.length; i++) s[i] *= pico / t;
  return bordes(s, .0008, eco ? .06 : .008);
};

/** Una pieza: pulso, instrumentos y una mezcla. */
export class Pieza {
  constructor(bpm, pulsos, { bucle = true, cola = 0, seg } = {}) { this.s = 60 / bpm; this.m = new Mezcla(seg ?? pulsos * this.s + cola, bucle); this.reloj = t => t * this.s; }
  toca(inst, notas, { vol = .3, eco = .2, liga = .92, sube = 0, desde = 0, suelto = .005 } = {}) {
    for (const n of typeof notas === 'string' ? leer(notas) : notas) for (const k of n.m) { const a = this.reloj(n.t + desde), z = this.reloj(n.t + desde + n.d); this.m.pon(a + entre(-suelto, suelto), inst(hz(k + sube), (z - a) * liga), vol * (n.v ?? 1) * entre(.92, 1.06) / Math.sqrt(n.m.length), eco); }
    return this;
  }
  golpes(inst, pulsos, { vol = .4, eco = .1, desde = 0, suelto = .003 } = {}) { for (const p of pulsos) { const [t, v] = Array.isArray(p) ? p : [p, 1]; this.m.pon(this.reloj(t + desde) + entre(-suelto, suelto), inst(), vol * v * entre(.88, 1.08), eco); } return this; }
  canta(notas, { vol = .3, eco = .35, sube = 0, desde = 0, ...resto } = {}) {
    const n = leer(notas).map(x => ({ t: this.reloj(x.t + desde), d: this.reloj(x.t + desde + x.d) - this.reloj(x.t + desde), f: hz(x.m[0] + sube) })), t0 = n[0].t, u = n.at(-1);
    this.m.pon(t0, theremin(n.map(x => ({ ...x, t: x.t - t0 })), u.t + u.d - t0 + .4, resto), vol, eco); return this;
  }
  fin(o) { return this.m.fin(o); }
}
/** Reparte los acordes: [{t, d, ...acorde}] */
export const rueda = (texto, compas) => texto.trim().split(/\s+/).map((s, i) => ({ t: i * compas, d: compas, ...acorde(s) }));
