// Pruebas del servidor:  node --test servidor/prueba.mjs
import assert from 'node:assert/strict';
import fs from 'node:fs';
import http from 'node:http';
import net from 'node:net';
import os from 'node:os';
import path from 'node:path';
import { after, before, test } from 'node:test';
import zlib from 'node:zlib';
import { crearServidor, huellaDe } from './servidor.mjs';

const abrir = async opciones => { const s = crearServidor(opciones); await new Promise(listo => s.listen(0, '127.0.0.1', listo)); s.base = `127.0.0.1:${s.address().port}`; return s; };
let servidor;
before(async () => { servidor = await abrir(); });
after(() => servidor.cerrarTodo());

// Un jugador de mentira que guarda lo que recibe
async function jugador(codigo = '', { en = servidor, desde } = {}) {
  const ws = new WebSocket(`ws://${en.base}/partida${codigo && '/' + codigo}`, desde && { headers: { 'x-forwarded-for': desde } });
  ws.binaryType = 'arraybuffer';
  const cola = [], esperan = [];
  let cerrado;
  ws.onmessage = e => { const m = typeof e.data === 'string' ? JSON.parse(e.data) : Buffer.from(e.data); esperan.length ? esperan.shift()(m) : cola.push(m); };
  const fin = new Promise(listo => { ws.onclose = e => { cerrado = true; listo(e.code); }; });
  await new Promise((listo, mal) => { ws.onopen = listo; ws.onerror = mal; });
  return {
    ws, fin, cola, estaCerrado: () => cerrado,
    recibe: () => cola.length ? Promise.resolve(cola.shift()) : new Promise((listo, mal) => { esperan.push(listo); setTimeout(() => mal(Error('no llegó nada')), 2000).unref(); }),
    envia(para, texto) { const b = Buffer.alloc(4 + Buffer.byteLength(texto)); b.writeInt32LE(para); b.write(texto, 4); ws.send(b); },
  };
}
const leer = b => [b.readInt32LE(0), b.subarray(4).toString()];
const respiro = () => new Promise(r => setTimeout(r, 60));

test('crear, unirse y saber quién hay', async () => {
  const a = await jugador(), da = await a.recibe();
  assert.match(da.codigo, /^[BCDFGHJKLMNPQRSTVWXZ]{4}$/);
  assert.deepEqual([da.t, da.id, da.puesto, da.otros], ['dentro', 1, 0, []]);
  const b = await jugador(da.codigo.toLowerCase()), db = await b.recibe();
  assert.deepEqual([db.codigo, db.id, db.puesto, db.otros], [da.codigo, 2, 1, [{ id: 1, puesto: 0 }]]);
  assert.deepEqual(await a.recibe(), { t: 'entra', id: 2, puesto: 1 });
  a.ws.close(); await b.fin;
});

test('los mensajes llegan a quien toca y con el remitente verdadero', async () => {
  const a = await jugador(), { codigo } = await a.recibe();
  const b = await jugador(codigo); await b.recibe(); await a.recibe();
  const c = await jugador(codigo); await c.recibe(); await a.recibe(); await b.recibe();
  b.envia(0, 'a todos');
  assert.deepEqual(leer(await a.recibe()), [2, 'a todos']);
  assert.deepEqual(leer(await c.recibe()), [2, 'a todos']);
  c.envia(1, 'solo a uno');
  assert.deepEqual(leer(await a.recibe()), [3, 'solo a uno']);
  a.envia(-3, 'menos al tres');
  assert.deepEqual(leer(await b.recibe()), [1, 'menos al tres']);
  await respiro();
  assert.deepEqual([a.cola.length, b.cola.length, c.cola.length], [0, 0, 0]);
  a.ws.close(); await c.fin;
});

test('caben cuatro, y el puesto libre se vuelve a usar', async () => {
  const a = await jugador(), { codigo } = await a.recibe(), resto = [];
  for (let i = 0; i < 3; i++) { const j = await jugador(codigo); assert.equal((await j.recibe()).puesto, i + 1); resto.push(j); }
  const quinto = await jugador(codigo);
  assert.deepEqual(await quinto.recibe(), { t: 'error', motivo: 'llena' });
  await quinto.fin;
  resto[0].ws.close(); await resto[0].fin; await respiro();
  assert.deepEqual(a.cola.at(-1), { t: 'sale', id: 2 });
  const nuevo = await jugador(codigo), d = await nuevo.recibe();
  assert.deepEqual([d.id, d.puesto], [5, 1]);
  a.ws.close(); await nuevo.fin;
});

test('código que no existe', async () => {
  const a = await jugador('ZZZZ');
  assert.deepEqual(await a.recibe(), { t: 'error', motivo: 'no-existe' });
  await a.fin;
});

test('si se va quien la creó, se acaba para todos', async () => {
  const a = await jugador(), { codigo } = await a.recibe();
  const b = await jugador(codigo); await b.recibe();
  a.ws.close(); await b.fin;
  assert.equal(b.cola.at(-1).t, 'fin');
  assert.equal(servidor.partidas.has(codigo), false);
});

test('un mensaje enorme corta a quien lo envía, no a los demás', async () => {
  const a = await jugador(), { codigo } = await a.recibe();
  const b = await jugador(codigo); await b.recibe(); await a.recibe();
  b.envia(0, 'x'.repeat(70_000)); await b.fin;
  assert.deepEqual(await a.recibe(), { t: 'sale', id: 2 });
  assert.equal(a.estaCerrado(), undefined);
  a.ws.close(); await a.fin;
});

test('datos sin sentido no tumban el servidor', async () => {
  for (const basura of ['GET /partida HTTP/1.1\r\nUpgrade: websocket\r\n\r\n', 'hola\r\n\r\n', 'GET /%zz HTTP/1.1\r\nHost: x\r\n\r\n']) {
    const s = net.connect(servidor.address().port, '127.0.0.1');
    s.on('error', () => {}); s.write(basura); await respiro(); s.destroy();
  }
  const a = await jugador(); assert.equal((await a.recibe()).t, 'dentro'); a.ws.close(); await a.fin;
});

test('una llamada rechazada que se corta de golpe no apaga el servidor', async () => {
  const [casa, puerto] = servidor.base.split(':');
  for (const ruta of ['/otra', '/partida/BCDF/x']) for (let i = 0; i < 5; i++) await new Promise(listo => {
    const s = net.connect(+puerto, casa, () => { s.write(`GET ${ruta} HTTP/1.1\r\nHost: x\r\nConnection: Upgrade\r\nUpgrade: websocket\r\nSec-WebSocket-Key: AAAAAAAAAAAAAAAAAAAAAA==\r\n\r\n`); setTimeout(() => { s.resetAndDestroy(); listo(); }, i); });
    s.on('error', () => {});
  });
  await respiro();
  assert.equal((await fetch(`http://${servidor.base}/salud`)).status < 600, true);
});

test('un código mal escrito se contesta como los que no existen', async () => {
  for (const raro of ['B4DF', '%C3%91BCD', 'BCD', 'BCDFGH']) {
    const j = await jugador(raro);
    assert.deepEqual(await j.recibe(), { t: 'error', motivo: 'no-existe' });
  }
});

test('no entrega archivos de fuera de la carpeta del juego', async () => {
  for (const ruta of ['/../project.godot', '/..%2f..%2fREADME.md', '/%2e%2e/servidor/servidor.mjs', '/.gdignore']) {
    const cuerpo = await new Promise((listo, mal) => {
      const s = net.connect(servidor.address().port, '127.0.0.1', () => s.write(`GET ${ruta} HTTP/1.1\r\nHost: x\r\nConnection: close\r\n\r\n`));
      let t = ''; s.on('data', d => { t += d; }); s.on('end', () => listo(t)); s.on('error', mal);
    });
    assert.match(cuerpo, /^HTTP\/1\.1 404/, ruta);
  }
});

test('quien manda datos sin parar queda fuera, y los demás siguen', async () => {
  const a = await jugador(), { codigo } = await a.recibe();
  const b = await jugador(codigo); await b.recibe(); await a.recibe();
  for (let i = 0; i < 40; i++) b.envia(0, 'x'.repeat(30_000));
  assert.equal(await b.fin, 1008);
  await respiro();
  assert.deepEqual(a.cola.at(-1), { t: 'sale', id: 2 });
  a.ws.close(); await a.fin;
});

test('un mensaje en miles de trozos vacíos no congela a los demás', async () => {
  const a = await jugador(); await a.recibe();
  const [casa, puerto] = servidor.base.split(':');
  const s = net.connect(+puerto, casa); s.on('error', () => {});
  const cortado = new Promise((listo, mal) => { s.on('close', listo); setTimeout(() => mal(Error('sigue dentro')), 2000).unref(); });
  s.write('GET /partida HTTP/1.1\r\nHost: x\r\nConnection: Upgrade\r\nUpgrade: websocket\r\nSec-WebSocket-Version: 13\r\nSec-WebSocket-Key: AAAAAAAAAAAAAAAAAAAAAA==\r\n\r\n');
  await new Promise(listo => s.once('data', listo));
  s.write(Buffer.concat(Array(60_000).fill(Buffer.from([0x00, 0x80, 0, 0, 0, 0]))));
  await cortado; assert.equal(a.estaCerrado(), undefined);
  a.ws.close(); await a.fin;
});

test('una descarga cortada a medias no deja el archivo abierto', async () => {
  const carpeta = fs.mkdtempSync(path.join(os.tmpdir(), 'scary-')); fs.writeFileSync(path.join(carpeta, 'gordo.wasm'), Buffer.alloc(20_000_000));
  const suyo = await abrir({ web: carpeta }), [casa, puerto] = suyo.base.split(':'), abiertos = () => fs.readdirSync('/dev/fd').length;
  try {
    const antes = abiertos();
    for (let i = 0; i < 12; i++) await new Promise(listo => {
      const s = net.connect(+puerto, casa, () => s.write('GET /gordo.wasm HTTP/1.1\r\nHost: x\r\n\r\n')); s.on('error', () => {});
      s.once('data', () => { s.destroy(); listo(); });
    });
    await respiro(); await respiro();
    assert.ok(abiertos() - antes < 4, `quedan ${abiertos() - antes} archivos abiertos`);
  } finally { suyo.cerrarTodo(); fs.rmSync(carpeta, { recursive: true }); }
});

test('quien se va justo antes de la descarga no deja el archivo abierto ni un error en el registro', async () => {
  const carpeta = fs.mkdtempSync(path.join(os.tmpdir(), 'scary-')); fs.writeFileSync(path.join(carpeta, 'gordo.wasm'), Buffer.alloc(5_000_000));
  const suyo = await abrir({ web: carpeta }), [casa, puerto] = suyo.base.split(':'), abiertos = () => fs.readdirSync('/dev/fd').length;
  const quejas = [], decir = console.error; console.error = (...q) => quejas.push(q);
  try {
    const antes = abiertos();
    for (let i = 0; i < 40; i++) await new Promise(listo => {
      const s = net.connect(+puerto, casa, () => { s.write('GET /gordo.wasm HTTP/1.1\r\nHost: x\r\n\r\n'); setTimeout(() => { s.resetAndDestroy(); listo(); }, i % 4); });
      s.on('error', () => {});
    });
    await respiro(); await respiro();
    assert.deepEqual(quejas.map(q => q[0]?.code), []);
    assert.ok(abiertos() - antes < 4, `quedan ${abiertos() - antes} archivos abiertos`);
  } finally { console.error = decir; suyo.cerrarTodo(); fs.rmSync(carpeta, { recursive: true }); }
});

test('una casa que llama sin parar espera, y las demás entran', async () => {
  const otro = await abrir({ alojado: true });
  let ultimo;
  for (let i = 0; i < 41; i++) { const j = await jugador('ZZZZ', { en: otro, desde: '10.0.0.1, 172.16.0.9' }); ultimo = await j.recibe(); await j.fin; }
  assert.deepEqual(ultimo, { t: 'error', motivo: 'despacio' });
  const vecino = await jugador('', { en: otro, desde: '10.0.0.2' });
  assert.equal((await vecino.recibe()).t, 'dentro');
  await otro.cerrarTodo();
});

test('hay un tope de partidas a la vez, pero siempre se puede entrar en una que ya existe', async () => {
  const otro = await abrir({ alojado: true }), gente = [];
  for (let i = 0; i < 100; i++) gente.push(await jugador('', { en: otro, desde: `10.0.1.${i}` }));
  const { codigo } = await gente[0].recibe(), tarde = await jugador('', { en: otro, desde: '10.0.2.1' });
  assert.deepEqual(await tarde.recibe(), { t: 'error', motivo: 'repleto' });
  assert.equal((await (await jugador(codigo, { en: otro, desde: '10.0.2.1' })).recibe()).t, 'dentro');
  await otro.cerrarTodo();
});

test('un jugador que no da señales sale, pero no al primer silencio', async () => {
  const otro = await abrir({ latido: 100 }), a = await jugador('', { en: otro }), { codigo } = await a.recibe();
  const mudo = net.connect(otro.address().port, '127.0.0.1');
  mudo.on('error', () => {}); mudo.write(`GET /partida/${codigo} HTTP/1.1\r\nHost: x\r\nUpgrade: websocket\r\nConnection: Upgrade\r\nSec-WebSocket-Key: ${btoa('0123456789abcdef')}\r\n\r\n`);
  assert.equal((await a.recibe()).t, 'entra');
  await new Promise(r => setTimeout(r, 210));
  assert.equal(a.cola.length, 0);
  assert.deepEqual(await a.recibe(), { t: 'sale', id: 2 });
  assert.equal(a.estaCerrado(), undefined);
  mudo.destroy(); await otro.cerrarTodo();
});

test('al apagarse avisa a todos con el motivo', async () => {
  const otro = await abrir(), a = await jugador('', { en: otro }), { codigo } = await a.recibe(), b = await jugador(codigo, { en: otro });
  await b.recibe(); await a.recibe();
  otro.despedir(); await a.fin; await b.fin;
  for (const j of [a, b]) assert.deepEqual(j.cola, [{ t: 'fin', motivo: 'obras' }]);
  await otro.cerrarTodo();
});

const pide = (en, ruta, cabeceras = {}) => new Promise(listo => http.get({ port: en.address().port, host: '127.0.0.1', path: ruta, headers: cabeceras }, r => { const t = []; r.on('data', d => t.push(d)); r.on('end', () => listo({ estado: r.statusCode, como: r.headers['content-encoding'], etiqueta: r.headers.etag, cuerpo: Buffer.concat(t) })); }));

test('entrega la copia comprimida solo a quien la entiende y si es de este mismo archivo', async () => {
  const carpeta = fs.mkdtempSync(path.join(os.tmpdir(), 'scary-web-')), texto = 'hola '.repeat(500), otro = await abrir({ web: carpeta }), js = path.join(carpeta, 'index.js');
  fs.writeFileSync(js, texto);
  const marca = await huellaDe(js);
  fs.writeFileSync(`${js}.${marca}.br`, zlib.brotliCompressSync(texto)); fs.writeFileSync(`${js}.${marca}.gz`, zlib.gzipSync(texto));
  const br = await pide(otro, '/index.js', { 'accept-encoding': 'gzip, br' }), gz = await pide(otro, '/index.js', { 'accept-encoding': 'gzip' }), normal = await pide(otro, '/index.js');
  assert.deepEqual([br.como, gz.como, normal.como], ['br', 'gzip', undefined]);
  for (const cuerpo of [zlib.brotliDecompressSync(br.cuerpo), zlib.gunzipSync(gz.cuerpo), normal.cuerpo]) assert.equal(cuerpo.toString(), texto);
  assert.equal((await pide(otro, `/index.js.${marca}.br`)).estado, 404);
  fs.writeFileSync(js, 'cambiado ' + texto); // las copias se han quedado viejas
  const nuevo = await pide(otro, '/index.js', { 'accept-encoding': 'gzip, br' });
  assert.deepEqual([nuevo.como, nuevo.cuerpo.toString()], [undefined, 'cambiado ' + texto]);
  await otro.cerrarTodo(); fs.rmSync(carpeta, { recursive: true });
});

test('quien vuelve no descarga otra vez lo mismo, ni aunque cambie la fecha o haya un intermediario', async () => {
  const carpeta = fs.mkdtempSync(path.join(os.tmpdir(), 'scary-web-')), otro = await abrir({ web: carpeta }), js = path.join(carpeta, 'index.js');
  fs.writeFileSync(js, 'uno');
  const { etiqueta } = await pide(otro, '/index.js');
  fs.utimesSync(js, 1, 1);
  for (const vuelve of [etiqueta, 'W/' + etiqueta, `"otra", W/${etiqueta}`]) { const r = await pide(otro, '/index.js', { 'if-none-match': vuelve }); assert.deepEqual([r.estado, r.cuerpo.length], [304, 0], vuelve); }
  fs.writeFileSync(js, 'dos');
  assert.equal((await pide(otro, '/index.js', { 'if-none-match': etiqueta })).cuerpo.toString(), 'dos');
  await otro.cerrarTodo(); fs.rmSync(carpeta, { recursive: true });
});

test('la tarjeta del enlace lleva la dirección entera, y dice a qué partida se entra', async () => {
  const carpeta = fs.mkdtempSync(path.join(os.tmpdir(), 'scary-web-')), hoja = path.join(carpeta, 'index.html');
  const texto = '<meta property="og:title" content="ScaryNight"><meta property="og:image" content="/index.tarjeta.jpg">';
  fs.writeFileSync(hoja, texto); fs.writeFileSync(`${hoja}.${await huellaDe(hoja)}.gz`, zlib.gzipSync(texto));
  const casa = await abrir({ web: carpeta }), fuera = await abrir({ web: carpeta, direccion: 'https://casa.example' }), leido = async (en, ruta, c) => { const r = await pide(en, ruta, c); return { ...r, texto: String(r.como ? zlib.gunzipSync(r.cuerpo) : r.cuerpo) }; };
  assert.equal((await leido(casa, '/?sala=BCDF', { 'accept-encoding': 'gzip' })).texto, texto);
  const normal = await leido(fuera, '/', { 'accept-encoding': 'gzip' }), invita = await leido(fuera, '/?sala=bcdf');
  assert.equal(normal.texto, texto.replace('"/index', '"https://casa.example/index'));
  assert.match(invita.texto, /og:title" content="Te esperan en la Mansión Malasombra\. Partida BCDF"/);
  assert.notEqual(normal.etiqueta, invita.etiqueta);
  assert.equal((await pide(fuera, '/', { 'if-none-match': normal.etiqueta })).estado, 304);
  for (const rara of ['/?sala=%22%3E%3Cb', '/?sala=BCDFG', '/?sala=']) assert.equal((await leido(fuera, rara)).texto, normal.texto, rara);
  await casa.cerrarTodo(); await fuera.cerrarTodo(); fs.rmSync(carpeta, { recursive: true });
});

test('dice si está sano, y si le falta el juego', async () => {
  const carpeta = fs.mkdtempSync(path.join(os.tmpdir(), 'scary-web-')), otro = await abrir({ web: carpeta });
  assert.equal((await pide(otro, '/salud')).estado, 503);
  fs.writeFileSync(path.join(carpeta, 'index.pck'), 'juego');
  const a = await jugador('', { en: otro }); await a.recibe();
  const r = await pide(otro, '/salud'), dice = JSON.parse(r.cuerpo);
  assert.deepEqual([r.estado, dice.bien, dice.partidas, dice.jugadores, dice.version], [200, true, 1, 1, await huellaDe(path.join(carpeta, 'index.pck'))]);
  // Si el juego cambia, quien entra lo sabe, y su página compara.
  fs.writeFileSync(path.join(carpeta, 'index.pck'), 'juego nuevo'); await pide(otro, '/salud');
  const b = await jugador('', { en: otro }), dentro = await b.recibe();
  assert.equal(dentro.version, await huellaDe(path.join(carpeta, 'index.pck'))); assert.notEqual(dentro.version, dice.version);
  await otro.cerrarTodo(); fs.rmSync(carpeta, { recursive: true });
});
