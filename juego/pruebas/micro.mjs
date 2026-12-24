// Comprueba el oído del juego sin navegador, con voces fabricadas: node juego/pruebas/micro.mjs
import fs from 'node:fs'; import vm from 'node:vm'; import assert from 'node:assert/strict'; import test from 'node:test';
const codigo = /const ABRIR := """([\s\S]*?)"""/.exec(fs.readFileSync(new URL('../retos/micro.gd', import.meta.url), 'utf8'))[1], RITMO = 44100;

// voz: lista de [empieza, dura, volumen eficaz]. cada: cada cuántos segundos puede escuchar el juego.
async function oye(voz, { cada = () => .025, dura = 10, fondo = .0008 } = {}) {
  let ahora = 0, bucle; const sitio = voz.map(([t, d, v]) => [t, t + d, v]);
  const muestra = t => { let v = 0; for (const [a, b, f] of sitio) if (t >= a && t < b) v = Math.max(v, f * Math.min(1, (t - a) / .02, (b - t) / .02)); return (v * Math.sin(t * 1200) + fondo * Math.sin(t * 7919 + Math.sin(t * 991) * 9)) * Math.SQRT2; };
  class AudioContext { sampleRate = RITMO; state = 'running'; get currentTime() { return ahora; } createMediaStreamSource() { return { connect() {} }; }
    createAnalyser() { return { getFloatTimeDomainData: d => { const fin = Math.floor(ahora * RITMO); for (let i = 0; i < d.length; i++) d[i] = muestra((fin - d.length + i) / RITMO); } }; } }
  const window = {}; vm.runInNewContext(codigo, { window, AudioContext, navigator: { mediaDevices: { getUserMedia: async () => ({}) } }, performance: { now: () => ahora * 1000 }, setInterval: f => { bucle = f; }, setTimeout, console });
  await new Promise(r => setImmediate(r)); const m = window.scaryMicro, golpes = [], fuerza = []; assert.equal(m.estado, 'listo');
  while (ahora < dura) { ahora += cada(); const antes = m.golpes; bucle(); if (m.golpes > antes) golpes.push(m.cuando / 1000); fuerza.push([ahora, m.fuerza, m.grita, m.susurra]); }
  return { golpes, total: m.golpes, en: t => fuerza.find(f => f[0] >= t) };
}
const PULSO = 60 / 112, CORO = [0, .5, 1, 3, 4, 4.5, 5, 7].map(p => 1 + p * PULSO);

for (const [nombre, volumen] of [['normal', .13], ['flojo', .03], ['fuerte', .5]]) for (const [ritmo, cada] of [['fluido', () => .025], ['a tirones', () => .05 + Math.random() * .2]])
  test(`un micrófono ${nombre} y un ordenador ${ritmo}: se oyen los ocho «croac», y a su hora`, async () => {
    const r = await oye(CORO.map(t => [t, .1, volumen]), { cada, dura: 7 });
    assert.equal(r.total, 8); if (ritmo === 'fluido') r.golpes.forEach((t, i) => assert.ok(Math.abs(t - CORO[i]) < .05, `golpe ${i}: ${(t - CORO[i]).toFixed(3)} s de error`));
  });
for (const [nombre, grito, susurro] of [['normal', .2, .015], ['flojo', .05, .006], ['fuerte', .6, .04]])
  test(`un micrófono ${nombre} distingue gritar de susurrar`, async () => {
    const r = await oye([[1, 1.5, susurro], [3, 1.5, grito], [5, 1.5, susurro], [7, 1.5, grito]]);
    for (const t of [1.8, 5.8]) assert.ok(r.en(t)[3], `susurro en ${t}: ${r.en(t)}`);
    assert.ok(!r.en(5.8)[2], 'después de un grito, susurrar ya no cuenta como gritar');
    for (const t of [3.8, 7.8]) assert.ok(r.en(t)[2] && !r.en(t)[3], `grito en ${t}: ${r.en(t)}`);
    for (const t of [.8, 2.9, 4.9]) assert.ok(r.en(t)[1] < .05, `silencio en ${t}: ${r.en(t)}`); // el eco del grito tarda medio segundo en irse
  });
test('un ventilador de fondo deja de contar como susurro', async () => { const r = await oye([], { fondo: .006 }); assert.equal(r.en(6)[1], 0); });
