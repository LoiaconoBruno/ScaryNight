// Una garganta de mentira: un zumbido que pasa por cinco resonancias, como la boca. Con ella
// hablan, cantan y se ríen los monstruos. No se usa la voz de nadie ni la del ordenador.
import { SR, Filtro, azar, entre, hace, hz, leer, ruido, sierra, suma } from './orquesta.mjs';
const { sin, cos, exp, PI, min, max, round, tanh } = Math;

const VOCAL = { a: [760, 1300, 2550], e: [480, 1900, 2600], i: [300, 2300, 3050], o: [500, 900, 2500], u: [330, 780, 2350] };
// Cada consonante es una lista de trocitos: segundos, voz, resonancias y, si acaso, soplido [fuerza, tono, estrechez].
const LETRA = {
  p: [[.045, 0, [300, 850, 2300]], [.012, 0, [300, 850, 2300], [.6, 900, .8]]], t: [[.04, 0, [300, 1700, 2700]], [.014, 0, [300, 1700, 2700], [.6, 4200, 1]]], k: [[.04, 0, [300, 1800, 2400]], [.02, 0, [300, 1800, 2400], [.6, 1900, 1.4]]],
  b: [[.045, .22, [230, 850, 2300]]], d: [[.04, .26, [240, 1650, 2700]]], g: [[.045, .26, [240, 1900, 2350]]],
  m: [[.065, .42, [260, 1000, 2200]]], n: [[.06, .42, [260, 1500, 2600]]], ñ: [[.075, .42, [260, 2150, 2900]]],
  l: [[.05, .5, [350, 1250, 2750]]], y: [[.05, .42, [280, 2250, 3050]]], r: [[.022, .1, [380, 1400, 2200]]], R: [[.022, .1, [380, 1300, 2100]], [.02, .6, [420, 1300, 2100]], [.022, .1, [380, 1300, 2100]], [.02, .6, [420, 1300, 2100]], [.022, .1, [380, 1300, 2100]]],
  s: [[.085, 0, [350, 1700, 2700], [.42, 6300, .9]]], z: [[.08, 0, [350, 1500, 2600], [.3, 4800, .6]]], c: [[.03, 0, [300, 2000, 2800]], [.06, 0, [300, 2000, 2800], [.6, 3500, 1]]],
  f: [[.07, 0, [350, 1200, 2300], [.2, 3600, .4]]], j: [[.065, 0, [500, 1500, 2500], [.5, 1500, .9]]], h: [[.045, 0, [600, 1300, 2500], [.35, 1200, .6]]],
};
const COLA = { n: [.07, .4, [280, 1450, 2600]], m: [.07, .4, [260, 1000, 2200]], l: [.06, .5, [350, 1250, 2750]], r: [.04, .25, [400, 1400, 2200]], s: [.09, 0, [350, 1700, 2700], [.4, 6300, .9]], k: [.03, 0, [400, 1700, 2400]], f: [.12, 0, [350, 1200, 2300], [.3, 2600, .35]] };

/** Trocea una sílaba escrita como suena: «brè», «chal» (c = ch), «roun». */
const trocea = s => { const m = /^([^aeiou]*)([aeiou]+)([^aeiou]*)$/.exec(s); return { antes: [...m[1]].flatMap(l => LETRA[l] ?? []), centro: [...m[2]], cola: [...m[3]].map(l => COLA[l]).filter(Boolean) }; };

/**
 * silabas: [{s, t, d, f, v?, hasta?}] en segundos y hercios. Con «hasta», el tono resbala hasta ahí.
 * talla: tamaño de la garganta (1 hombre, 1.17 mujer, .75 monstruo grande). ronca: de 0 a 1.
 */
export const garganta = (silabas, { talla = 1, ronca = .1, aire = .04, vibrato = .012, vf = 5.4, seg } = {}) => {
  const fin = seg ?? Math.max(...silabas.map(x => x.t + x.d)) + .12, tramos = [];
  for (const x of silabas) {
    const { antes, centro, cola } = trocea(x.s), da = antes.reduce((s, a) => s + a[0], 0), dc = cola.reduce((s, a) => s + a[0], 0), v = x.v ?? 1; let t = x.t - da;
    for (const [d, voz, F, r] of antes) { tramos.push({ t, voz: voz * v, F, r: r && [r[0] * v, r[1], r[2]] }); t += d; }
    const libre = max(.03, x.d - dc);
    centro.forEach((c, i) => { tramos.push({ t, voz: v, F: VOCAL[c] }); t += centro.length > 1 ? libre * (i ? .75 : .25) : libre; });
    for (const [d, voz, F, r] of cola) { tramos.push({ t, voz: voz * v, F, r: r && [r[0] * v, r[1], r[2]] }); t += d; }
    tramos.push({ t, voz: 0, F: tramos.at(-1).F });
  }
  tramos.sort((a, b) => a.t - b.t);
  const F = [...tramos[0].F], B = [85, 110, 160, 230, 300], F45 = [3550, 4550], res = Array.from({ length: 5 }, () => ({ a: 0, b: 0, A: 1, B: 0, C: 0 })), rf = new Filtro('banda', 2000, 1), limpia = new Filtro('alto', 75);
  let k = -1, j = -1, voz = 0, sop = 0, fase = 0, f = silabas[0].f, tiembla = 0, sub = 0;
  const kF = 1 - exp(-32 / (.016 * SR)), kV = 1 - exp(-1 / (.007 * SR)), kf = 1 - exp(-1 / (.02 * SR));
  return hace(fin, (t, i) => {
    while (k < tramos.length - 1 && t >= tramos[k + 1].t) { k++; if (tramos[k].r) rf.pon('banda', tramos[k].r[1] * (.5 + talla * .5), tramos[k].r[2]); }
    while (j < silabas.length - 1 && t >= silabas[j + 1].t - .03) j++;
    const T = tramos[max(k, 0)], S = silabas[max(j, 0)], activo = k >= 0;
    if (i % 32 === 0) {
      for (let q = 0; q < 3; q++) F[q] += (T.F[q] - F[q]) * kF;
      for (let q = 0; q < 5; q++) { const c = min(SR * .46, (q < 3 ? F[q] : F45[q - 3]) * talla), r = exp(-PI * B[q] * (.7 + .3 * talla) / SR), z = res[q]; z.C = -r * r; z.B = 2 * r * cos(2 * PI * c / SR); z.A = 1 - z.B - z.C; }
      tiembla += (ruido() - tiembla) * .25;
    }
    const meta = S.hasta ? S.f * (S.hasta / S.f) ** min(1, max(0, (t - S.t) / S.d)) : S.f; f += (meta - f) * kf;
    voz += ((activo ? T.voz : 0) - voz) * kV; sop += ((activo && T.r ? T.r[0] : 0) - sop) * kV;
    const df = f * (1 + vibrato * min(1, max(0, t - S.t - .14) * 5) * sin(2 * PI * vf * t) + ronca * .035 * tiembla) / SR; fase = (fase + df) % 1; sub = (sub + df * .5) % 1;
    let y = (sierra(fase, df) * (1 - ronca * .55 * (sub < .5 ? 1 : 0)) + ruido() * (aire + ronca * .22) * (fase < .55 ? 1 : .25)) * voz;
    for (const z of res) { const o = z.A * y + z.B * z.a + z.C * z.b; z.b = z.a; z.a = o; y = o; }
    return limpia.paso(tanh(y * 1.1)) + rf.paso(ruido()) * sop * 1.6;
  });
};

/** Varias gargantas algo distintas a la vez. */
export const coro = (silabas, cuantas, op = {}) => suma(...Array.from({ length: cuantas }, (_, i) => { const des = 1 + (i - (cuantas - 1) / 2) * .008 + entre(-.004, .004); return [garganta(silabas.map(x => ({ ...x, f: x.f * des, hasta: x.hasta && x.hasta * des })), { ...op, talla: (op.talla ?? 1) * (1 + (i - (cuantas - 1) / 2) * .05) }), azar() * .02, 1 / Math.sqrt(cuantas)]; }));

/** «e cal kal» + «A4:1 A4:.5 …» → sílabas colocadas. reloj pasa de pulsos a segundos. */
export const letra = (texto, notas, reloj, { sube = 0, liga = .94, desde = 0 } = {}) => { const s = texto.trim().split(/\s+/), n = leer(notas); if (s.length !== n.length) throw Error(`${s.length} sílabas y ${n.length} notas: ${texto}`); return s.map((x, i) => { const a = reloj(desde + n[i].t); return { s: x, t: a, d: (reloj(desde + n[i].t + n[i].d) - a) * liga, f: hz(n[i].m[0] + sube) }; }); };

/** Risa: una sílaba repetida que va bajando (o subiendo) de tono. */
export const risa = (silabas, f0, { paso = .15, cae = .94, corta = .6, ...op } = {}) => { let t = .08, f = f0; return garganta(silabas.map(s => { const larga = s.endsWith('+'), limpia = s.replace('+', ''), d = larga ? paso * 2.6 : paso * corta, x = { s: limpia, t, d, f, hasta: f * (larga ? .72 : .9), v: entre(.85, 1) }; t += larga ? paso * 3 : paso * entre(.92, 1.08); f *= cae * entre(.98, 1.03); return x; }), op); };
