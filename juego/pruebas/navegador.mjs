// Abre el juego en Chrome sin ventana, con un perfil nuevo y vacío, y hace fotos.
// node juego/pruebas/navegador.mjs --web carpeta --salida carpeta --fotos 4,9 "robot=solo&empieza=1" ["robot=…" …]
// Con --direccion https://… prueba un ScaryNight que ya está abierto en otro sitio.
// Con --hasta «texto» acaba en cuanto el juego lo escribe, o a los segundos de --tope.
// Pase lo que pase, a los segundos de --limite cierra Chrome y sale con error.
import { spawn } from 'node:child_process'; import fs from 'node:fs'; import os from 'node:os'; import path from 'node:path'; import { fileURLToPath } from 'node:url';
import { crearServidor } from '../../servidor/servidor.mjs';
const raiz = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..'), o = { web: path.join(raiz, 'web'), salida: '.', fotos: '6', ancho: 1280, alto: 720, nombre: 'foto', calidad: 80, limite: 600 }, paginas = [];
for (let i = 2; i < process.argv.length; i++) { const a = process.argv[i]; if (a.startsWith('--')) o[a.slice(2)] = process.argv[++i]; else paginas.push(a); }
if (!paginas.length) paginas.push('');
const servidor = crearServidor({ web: o.web }); await new Promise(r => servidor.listen(0, '127.0.0.1', r)); const puerto = servidor.address().port;
const perfil = fs.mkdtempSync(path.join(os.tmpdir(), 'scary-')), chrome = spawn('/Applications/Google Chrome.app/Contents/MacOS/Google Chrome', ['--headless=new', '--remote-debugging-port=0', `--user-data-dir=${perfil}`, '--no-first-run', '--no-default-browser-check', '--use-angle=metal', ...(o.chrome ? o.chrome.split(' ') : []), '--mute-audio', '--autoplay-policy=no-user-gesture-required', '--disable-background-timer-throttling', '--disable-renderer-backgrounding', '--disable-backgrounding-occluded-windows', '--use-fake-device-for-media-stream', '--use-fake-ui-for-media-stream', `--window-size=${o.ancho},${o.alto}`, 'about:blank'], { stdio: ['ignore', 'ignore', 'pipe'] });
const cierra = async c => { chrome.kill(); servidor.close(); servidor.closeAllConnections?.(); await new Promise(r => setTimeout(r, 400)); fs.rmSync(perfil, { recursive: true, force: true, maxRetries: 5 }); process.exit(c); };
setTimeout(() => { console.log(`FALLO Chrome sigue abierto a los ${o.limite} segundos y lo he cerrado.`); cierra(1); }, o.limite * 1000);
for (const corte of ['SIGTERM', 'SIGINT', 'SIGALRM', 'SIGHUP']) process.once(corte, () => cierra(1));
const dir = await new Promise((ok, mal) => { let t = ''; chrome.stderr.on('data', d => { t += d; const m = t.match(/ws:\/\/\S+/); if (m) ok(m[0]); }); setTimeout(() => mal(Error('Chrome no abre')), 15000); });
const ws = new WebSocket(dir); await new Promise(r => ws.onopen = r); let k = 0; const pend = new Map(), oyentes = [];
ws.onmessage = e => { const m = JSON.parse(e.data); if (m.id) { pend.get(m.id)?.(m); pend.delete(m.id); } else oyentes.forEach(f => f(m)); };
const pide = (method, params = {}, sessionId) => new Promise(r => { const id = ++k; pend.set(id, r); ws.send(JSON.stringify({ id, method, params, sessionId })); });
const pausa = s => new Promise(r => setTimeout(r, s * 1000)), T = Date.now(), seg = () => ((Date.now() - T) / 1000).toFixed(1);
const abre = async (q, i) => {
  const { result: { targetId } } = await pide('Target.createTarget', { url: 'about:blank', width: +o.ancho, height: +o.alto, newWindow: true }), { result: { sessionId: s } } = await pide('Target.attachToTarget', { targetId, flatten: true });
  oyentes.push(m => { if (m.sessionId !== s) return; if (m.method === 'Runtime.consoleAPICalled') { const t = m.params.args.map(a => a.value ?? a.description).join(' '), pedida = /\] FOTO (\S+)/.exec(t); if (o.hasta && t.includes(o.hasta)) acabado?.(); if (pedida) return foto(s, `${o.nombre}-${pedida[1]}`).then(() => evalua(s, 'window.FOTOS = (window.FOTOS || 0) + 1')); if (!/^Godot Engine|^OpenGL|^$/.test(t.trim()) || o.todo) console.log(`${i + 1} ${seg()}s ${m.params.type === 'log' ? '' : m.params.type + ' '}${t.slice(0, 400)}`); } if (m.method === 'Runtime.exceptionThrown') console.log(`${i + 1} EXCEPCION`, JSON.stringify(m.params.exceptionDetails).slice(0, 500)); });
  await pide('Runtime.enable', {}, s); await pide('Page.enable', {}, s); await pide('Emulation.setDeviceMetricsOverride', { width: +o.ancho, height: +o.alto, deviceScaleFactor: 1, mobile: false }, s); await pide('Emulation.setFocusEmulationEnabled', { enabled: true }, s);
  await pide('Page.navigate', { url: `${o.direccion ?? `http://127.0.0.1:${puerto}`}/?${q}` }, s); return s;
};
let acabado; const fin = new Promise(r => acabado = r), guion = o.guion ? (await import(path.resolve(o.guion))).default : null, S = [];
async function foto(s, nombre) { const { result } = await pide('Page.captureScreenshot', { format: 'jpeg', quality: +o.calidad }, s); if (result?.data) fs.writeFileSync(path.join(o.salida, nombre + '.jpg'), Buffer.from(result.data, 'base64')); }
const evalua = async (s, expression) => (await pide('Runtime.evaluate', { expression, awaitPromise: true, returnByValue: true, userGesture: true }, s)).result?.result?.value;
try {
  if (guion) await guion({ abre, foto, evalua, pide, pausa, seg, puerto, oyentes });
  else {
    for (const [i, q] of paginas.entries()) S.push(await abre(q, i));
    if (o.hasta) { await Promise.race([fin, pausa(+(o.tope ?? 60))]); await pausa(.3); }
    else for (const t of String(o.fotos).split(',').map(Number)) { await pausa(Math.max(0, t - +seg())); for (const [i, s] of S.entries()) await foto(s, `${o.nombre}${S.length > 1 ? '-' + (i + 1) : ''}-${t}`); }
  }
} catch (e) { console.log('FALLO', e.stack); await cierra(1); }
await cierra(0);
