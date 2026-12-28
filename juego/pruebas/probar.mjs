// Partidas de prueba con robots, cada uno en su propio proceso, como en ordenadores distintos.
// node juego/pruebas/probar.mjs --gente 2 --empieza 0 --hasta 0 --velocidad 6 [--torpe 0.2] [--limite 300]
// Con --caza 1 --malo 2 --monstruo colmillo se juega a «Uno es el malo»; --mas "cebo=1,-3&acecha=1" pasa más opciones al robot.
// Con --seva 2:45 el segundo robot se marcha a los 45 segundos; con --seva malo:45, el que hace de malo.
// Con --tarde 0.1 --mas llega=cubos, quien se une lo hace justo en esa ronda del dormitorio; con llega=reto, al empezar el de la sala; con llega=calle, en el final, y con llega=foto, tras la caza; --mas salta=20 se salta cada sala a los 20 segundos.
// Con --nombres "Ana,Ana,,Zoë" cada robot escribe el suyo antes de entrar.
// Con --retraso 150 --vaiven 40, cada mensaje tarda en llegar esos milisegundos, como por internet.
import { spawn } from 'node:child_process'; import fs from 'node:fs'; import net from 'node:net'; import os from 'node:os'; import path from 'node:path'; import { fileURLToPath } from 'node:url';
import { crearServidor } from '../../servidor/servidor.mjs';
const raiz = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..'), o = { gente: 1, empieza: 0, hasta: 6, velocidad: 6, torpe: .12, limite: 400, espera: 90, semilla: 1, noches: 1, retraso: 0, vaiven: 0 };
process.argv.slice(2).forEach((a, i, t) => { if (a.startsWith('--')) o[a.slice(2)] = t[i + 1]; });
const servidor = crearServidor({ web: path.join(raiz, 'web') }); await new Promise(r => servidor.listen(0, '127.0.0.1', r));
// Un cable largo entre los robots y el servidor. A más velocidad de juego, menos tarda de verdad.
let enviado = 0; const tramo = +o.retraso / 2 / +o.velocidad, vaiven = +o.vaiven / 2 / +o.velocidad, tiron = 250 / +o.velocidad;
const alargar = (de, a, medir) => {
  const cola = []; let sale = 0;
  const vaciar = () => { const ahora = performance.now(); while (cola.length && cola[0][0] <= ahora) { const d = cola.shift()[1]; d ? a.write(d) : a.destroy(); } if (cola.length) setTimeout(vaciar, cola[0][0] - ahora); };
  const poner = d => { const ahora = performance.now(); sale = Math.max(sale, ahora + tramo + Math.random() * vaiven + (vaiven && Math.random() < .004 ? tiron : 0)); cola.push([sale, d]); if (cola.length === 1) setTimeout(vaciar, sale - ahora); };
  de.on('data', d => { if (medir) enviado += d.length; poner(d); }); de.on('close', () => poner(null)); de.on('error', () => {});
};
const cable = net.createServer({ noDelay: true }, robot => { const casa = net.connect({ port: servidor.address().port, host: '127.0.0.1', noDelay: true }); alargar(robot, casa); alargar(casa, robot, true); });
await new Promise(r => cable.listen(0, '127.0.0.1', r));
const url = `ws://127.0.0.1:${cable.address().port}`, fichero = path.join(os.tmpdir(), `sala-${process.pid}.txt`), procesos = [], errores = new Map();
let fin = 0, fallos = 0; const n = +o.gente;
const lanzar = i => new Promise(ok => {
  const args = ['--headless', '--path', raiz, '--', `--robot=${n === 1 ? 'solo' : i ? 'unir' : 'crear'}`, `--servidor=${url}`, `--fichero=${fichero}`, `--gente=${o.tarde ? (o.caza ? n - 1 : 1) : n}`, `--semilla=${+o.semilla + i}`, ...['empieza', 'hasta', 'velocidad', 'torpe', 'limite', 'noches'].map(k => `--${k}=${o[k]}`), ...(o.pizza ? ['--pizza=1'] : []), ...(o.nombres ? [`--nombre=${encodeURIComponent(o.nombres.split(',')[i] ?? '')}`] : []), ...(o.mas ? o.mas.split('&').map(x => '--' + x) : []), ...(o.caza ? ['--caza=1', `--malo=${o.malo ?? 0}`, `--monstruo=${(o.monstruo ?? '').split(',')[0]}`] : []), ...(o.tarde && i && (!o.caza || i === n - 1) ? [`--tarde=${o.tarde}`] : []), ...(o.seva?.startsWith('malo') ? [`--seva=${o.seva.split(':')[1]}`] : []), ...(o.seva && +o.seva.split(':')[0] === i + 1 ? [`--limite=${o.seva.split(':')[1]}`] : [])];
  const p = spawn('godot', args, { stdio: ['ignore', 'pipe', 'pipe'] }); procesos.push(p); let previa = '';
  const lee = d => { for (const l of (previa + d).split('\n')) { if (/^\[(solo|crear|unir) /.test(l)) { if (/ FALLO /.test(l)) fallos++; if (!i || /SALIDO|LIMITE|FIN|FALLO|DENTRO|SITIOS|ACABADA|PODER|SE LLAMAN/.test(l) || o.todo) console.log(`${i + 1} ${l}`); } else if (/ERROR|WARNING/.test(l) && !/at exit/.test(l)) { const k = l.replace(/0x[0-9a-f]+/g, '').trim(); errores.set(k, (errores.get(k) ?? 0) + 1); ultimo = k; if (/Parse Error|Failed to load script/.test(l)) setTimeout(() => procesos.forEach(p => p.kill()), 600); } else if (ultimo && /^\s+(at:|\[\d\])/.test(l) && (detalle.get(ultimo) ?? []).length < 4) detalle.set(ultimo, [...(detalle.get(ultimo) ?? []), l.trim()]); } };
  let ultimo = ''; p.stdout.on('data', d => lee(String(d))); p.stderr.on('data', d => lee(String(d))); p.on('exit', c => { fin++; ok(c); });
});
const detalle = new Map(), corte = setTimeout(() => { console.log('TIEMPO AGOTADO'); procesos.forEach(p => p.kill()); }, +o.espera * 1000);
const codigos = await Promise.all(Array.from({ length: n }, (_, i) => lanzar(i))); clearTimeout(corte);
cable.close(); servidor.close(); servidor.closeAllConnections?.(); [fichero, `${fichero}.ya`].forEach(f => fs.rmSync(f, { force: true }));
console.log('salidas', codigos.join(' '), '· avisos distintos', errores.size, '· fallos', fallos, '· el servidor envió', (enviado / 1e6).toFixed(2), 'MB');
for (const [k, v] of [...errores].slice(0, +(o.avisos ?? 12))) console.log(`  ×${v} ${k.slice(0, 230)}\n      ${(detalle.get(k) ?? []).slice(0, 3).join('\n      ')}`);
process.exit(codigos.every(c => c === 0) && !fallos ? 0 : 1);
