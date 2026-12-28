// Servidor de ScaryNight. Hace dos cosas:
//   1. Entrega el juego al navegador (la carpeta web/).
//   2. Junta a los jugadores de cada partida y pasa los mensajes de unos a otros.
// No conoce las reglas del juego ni guarda nada.
//
//   node servidor/servidor.mjs [puerto]
import crypto from 'node:crypto';
import fs from 'node:fs';
import fsp from 'node:fs/promises';
import http from 'node:http';
import path from 'node:path';
import { pipeline } from 'node:stream';
import { fileURLToPath } from 'node:url';

const WEB = fileURLToPath(new URL('../web/', import.meta.url));
const PUERTO = 8140;
const MAX_JUGADORES = 4;
const MAX_PARTIDAS = 100;
const MAX_ENTRADAS = 40; // intentos de entrar por minuto desde una misma casa
const MAX_MENSAJE = 65535; // el mayor largo que cabe en la cabecera de los que salen
const MAX_PENDIENTE = 512 * 1024; // lo que se acumula para un jugador que no lee
const CAUDAL = 32 * 1024; // bytes por segundo: un jugador normal no manda ni la décima parte
const RAFAGA = 512 * 1024;
const LATIDO = 10_000;
const LATIDOS_PERDIDOS = 2; // un tirón de la conexión no echa a nadie
const LETRAS = 'BCDFGHJKLMNPQRSTVWXZ'; // sin vocales, para que no salgan palabras

const TIPOS = {
  '.html': 'text/html; charset=utf-8', '.js': 'text/javascript', '.wasm': 'application/wasm',
  '.pck': 'application/octet-stream', '.png': 'image/png', '.jpg': 'image/jpeg', '.svg': 'image/svg+xml', '.ttf': 'font/ttf',
};

/** Doce letras que resumen el contenido de un archivo. */
export async function huellaDe(archivo) {
  const suma = crypto.createHash('sha256');
  for await (const trozo of fs.createReadStream(archivo)) suma.update(trozo);
  return suma.digest('hex').slice(0, 12);
}

// ---------- Conexión con un navegador (protocolo WebSocket, RFC 6455) ----------

class Canal {
  constructor(socket, alMensaje, alCerrar) {
    this.socket = socket;
    this.alMensaje = alMensaje;
    this.recibido = Buffer.alloc(0);
    this.trozos = [];
    this.largo = 0; // lo que suman los trozos
    this.tipo = 0;
    this.callado = 0;
    this.saldo = RAFAGA;
    this.visto = Date.now();
    this.cerrado = false;
    socket.setNoDelay(true);
    socket.on('data', datos => this.leer(datos));
    socket.on('error', () => socket.destroy());
    socket.on('end', () => socket.end());
    socket.on('close', () => { this.cerrado = true; alCerrar(); });
  }

  leer(datos) {
    if (this.cerrado) return;
    this.callado = 0;
    this.recibido = this.recibido.length ? Buffer.concat([this.recibido, datos]) : datos;
    while (!this.cerrado) {
      const b = this.recibido;
      if (b.length < 2) return;
      const fin = b[0] & 0x80, codigo = b[0] & 0x0f;
      let largo = b[1] & 0x7f, inicio = 2;
      if (!(b[1] & 0x80)) return this.cerrar(1002); // los navegadores siempre enmascaran
      if (largo === 126) {
        if (b.length < 4) return;
        largo = b.readUInt16BE(2); inicio = 4;
      } else if (largo === 127) {
        if (b.length < 10) return;
        largo = Number(b.readBigUInt64BE(2)); inicio = 10;
      }
      if (largo > MAX_MENSAJE) return this.cerrar(1009);
      if (b.length < inicio + 4 + largo) return;
      const clave = b.subarray(inicio, inicio + 4);
      const carga = Buffer.from(b.subarray(inicio + 4, inicio + 4 + largo));
      for (let i = 0; i < largo; i++) carga[i] ^= clave[i & 3];
      this.recibido = b.subarray(inicio + 4 + largo);
      this.trama(fin, codigo, carga);
    }
  }

  trama(fin, codigo, carga) {
    if (!this.gastar(carga.length + 60)) return this.cerrar(1008); // también cuentan los trozos vacíos
    if (codigo === 8) return this.cerrar(1000);
    if (codigo === 9) return this.enviar(carga, 10);
    if (codigo === 10) return;
    if (codigo > 2) return this.cerrar(1002);
    if (codigo) { this.trozos = []; this.largo = 0; this.tipo = codigo; }
    this.trozos.push(carga);
    this.largo += carga.length;
    if (this.largo > MAX_MENSAJE) return this.cerrar(1009);
    if (!fin) return;
    const mensaje = Buffer.concat(this.trozos);
    this.trozos = [];
    this.alMensaje(mensaje, this.tipo === 2);
  }

  enviar(carga, codigo = 2) {
    if (this.cerrado || this.socket.destroyed) return;
    if (this.socket.writableLength > MAX_PENDIENTE) return this.socket.destroy();
    const n = carga.length;
    const cabecera = n < 126 ? Buffer.from([0x80 | codigo, n]) : Buffer.from([0x80 | codigo, 126, n >> 8, n & 255]);
    this.socket.write(Buffer.concat([cabecera, carga]));
  }

  avisar(objeto) {
    this.enviar(Buffer.from(JSON.stringify(objeto)), 1);
  }

  cerrar(codigo = 1000) {
    if (this.cerrado) return;
    this.enviar(Buffer.from([codigo >> 8, codigo & 255]), 8);
    this.cerrado = true;
    this.socket.end();
  }

  latir() {
    if (this.callado++ > LATIDOS_PERDIDOS) return this.socket.destroy();
    this.enviar(Buffer.alloc(0), 9);
  }

  // Una ráfaga cabe. Mandar sin parar gastaría los datos de todos, y eso se corta.
  gastar(bytes) {
    const ahora = Date.now();
    this.saldo = Math.min(RAFAGA, this.saldo + (ahora - this.visto) * CAUDAL / 1000) - bytes;
    this.visto = ahora;
    return this.saldo >= 0;
  }
}

// ---------- Partidas ----------

// alojado: el servidor está detrás de otro, que es quien sabe de dónde viene cada visita.
// direccion: la suya en internet, como https://scarynight.example. Hace falta para la tarjeta del enlace.
export function crearServidor({ web = WEB, alojado = false, latido = LATIDO, direccion = '' } = {}) {
  web = path.resolve(web);
  const partidas = new Map(); // código → { codigo, siguiente, jugadores: Map(id → { id, puesto, canal }) }
  const canales = new Set();
  const entradas = new Map(); // de dónde viene → veces que ha llamado en este minuto
  let version = ''; // la del juego que se entrega ahora: quien tenga abierta una página de antes se entera al entrar

  function insiste(pide) {
    const quien = (alojado && pide.headers['x-forwarded-for']?.split(',')[0].trim()) || pide.socket.remoteAddress;
    entradas.set(quien, (entradas.get(quien) ?? 0) + 1);
    return entradas.get(quien) > MAX_ENTRADAS;
  }

  function nuevaPartida() {
    let codigo;
    do codigo = Array.from({ length: 4 }, () => LETRAS[crypto.randomInt(LETRAS.length)]).join('');
    while (partidas.has(codigo));
    const partida = { codigo, siguiente: 1, jugadores: new Map() };
    partidas.set(codigo, partida);
    return partida;
  }

  function salir(partida, jugador) {
    if (!partida.jugadores.delete(jugador.id)) return;
    if (jugador.id === 1) { // se fue quien la creó: la partida se acaba
      partidas.delete(partida.codigo);
      for (const otro of partida.jugadores.values()) {
        otro.canal.avisar({ t: 'fin', motivo: 'se-fue-quien-la-creo' });
        otro.canal.cerrar();
      }
      partida.jugadores.clear();
      return;
    }
    for (const otro of partida.jugadores.values()) otro.canal.avisar({ t: 'sale', id: jugador.id });
  }

  // Los 4 primeros bytes dicen para quién es (0: todos, negativo: todos menos ese)
  // y salen cambiados por quién lo envía, así nadie puede hacerse pasar por otro.
  function repartir(partida, jugador, mensaje) {
    if (mensaje.length < 5) return;
    const para = mensaje.readInt32LE(0);
    mensaje.writeInt32LE(jugador.id, 0);
    if (para > 0) { if (para !== jugador.id) partida.jugadores.get(para)?.canal.enviar(mensaje); return; }
    for (const otro of partida.jugadores.values())
      if (otro !== jugador && otro.id !== -para) otro.canal.enviar(mensaje);
  }

  function entrar(socket, codigo, pesado) {
    let partida, jugador;
    const canal = new Canal(socket,
      (mensaje, binario) => { if (binario && jugador) repartir(partida, jugador, mensaje); },
      () => { canales.delete(canal); if (jugador) salir(partida, jugador); });
    canales.add(canal);

    const repleto = !codigo && partidas.size >= MAX_PARTIDAS;
    if (!pesado && !repleto) partida = codigo ? partidas.get(codigo) : nuevaPartida();
    const problema = pesado ? 'despacio' : repleto ? 'repleto' : !partida ? 'no-existe' : partida.jugadores.size >= MAX_JUGADORES ? 'llena' : '';
    if (problema) { canal.avisar({ t: 'error', motivo: problema }); return canal.cerrar(); }

    const ocupados = new Set([...partida.jugadores.values()].map(j => j.puesto));
    const puesto = [0, 1, 2, 3].find(p => !ocupados.has(p));
    const otros = [...partida.jugadores.values()];
    jugador = { id: partida.siguiente++, puesto, canal };
    partida.jugadores.set(jugador.id, jugador);
    canal.avisar({ t: 'dentro', codigo: partida.codigo, id: jugador.id, puesto, version, otros: otros.map(o => ({ id: o.id, puesto: o.puesto })) });
    for (const otro of otros) otro.canal.avisar({ t: 'entra', id: jugador.id, puesto });
  }

  // ---------- Archivos del juego ----------

  const huellas = new Map(); // archivo → { cuando, valor }

  // Cambia solo si cambia el contenido: así quien vuelve no descarga otra vez lo mismo.
  function huella(archivo, datos) {
    const cuando = `${datos.size}-${datos.mtimeMs}`, sabida = huellas.get(archivo);
    if (sabida?.cuando === cuando) return sabida.valor;
    const valor = huellaDe(archivo);
    huellas.set(archivo, { cuando, valor });
    valor.catch(() => huellas.delete(archivo));
    return valor;
  }

  // Al mandar el enlace por un chat sale una tarjeta con su imagen, y esos sitios solo entienden
  // direcciones enteras: la página las trae a medias y aquí se completan. Si el enlace es para
  // entrar en una partida, la tarjeta lo dice.
  async function portada(archivo, pide) {
    const sala = /[?&]sala=([A-Za-z]{4})(?:&|$)/.exec(pide.url)?.[1].toUpperCase();
    let texto = (await fsp.readFile(archivo, 'utf8')).replaceAll('content="/', `content="${direccion}/`);
    if (sala) texto = texto.replace(/(property="og:title" content=")[^"]*/, `$1Te esperan en la Mansión Malasombra. Partida ${sala}`);
    return Buffer.from(texto);
  }

  async function atender(pide, da) {
    const fallo = (estado, texto) => { da.writeHead(estado, { 'Content-Type': 'text/plain; charset=utf-8' }); da.end(texto); };
    if (pide.method !== 'GET' && pide.method !== 'HEAD') return fallo(405, 'No permitido');
    let ruta;
    try { ruta = decodeURIComponent(new URL(pide.url, 'http://x').pathname); } catch { return fallo(400, 'Dirección no válida'); }
    if (ruta.includes('\0')) return fallo(400, 'Dirección no válida');
    if (ruta === '/salud') return salud(da);
    const archivo = path.join(web, ruta.endsWith('/') ? ruta + 'index.html' : ruta);
    const tipo = TIPOS[path.extname(archivo)];
    if (!archivo.startsWith(web + path.sep) || !tipo) return fallo(404, 'No encontrado');
    const datos = await fsp.stat(archivo).catch(() => null);
    if (!datos?.isFile()) return fallo(404, 'No encontrado. ¿Falta sacar la versión para navegador? Se hace con: node servidor/preparar.mjs');
    const pagina = direccion && path.basename(archivo) === 'index.html' ? await portada(archivo, pide) : null;
    const marca = pagina ? crypto.createHash('sha256').update(pagina).digest('hex').slice(0, 12) : await huella(archivo, datos);
    const admite = pagina ? '' : pide.headers['accept-encoding'] ?? '';
    let cual = archivo, peso = pagina?.length ?? datos.size, forma = '';
    // Las copias comprimidas llevan en el nombre la huella de su original: una copia vieja no se manda nunca.
    for (const como of ['br', 'gz']) {
      if (!new RegExp(`\\b${como === 'gz' ? 'gzip' : como}\\b`).test(admite)) continue;
      const copia = await fsp.stat(`${archivo}.${marca}.${como}`).catch(() => null);
      if (copia) { cual = `${archivo}.${marca}.${como}`; peso = copia.size; forma = como; break; }
    }
    const etiqueta = `"${marca}${forma && '-' + forma}"`;
    const cabeceras = { 'Content-Type': tipo, 'Cache-Control': 'no-cache', ETag: etiqueta, Vary: 'Accept-Encoding', 'X-Content-Type-Options': 'nosniff' };
    // Un intermediario puede devolver la etiqueta con W/ delante. Vale igual.
    if ((pide.headers['if-none-match'] ?? '').split(',').some(e => e.trim().replace(/^W\//, '') === etiqueta)) { da.writeHead(304, cabeceras); return da.end(); }
    if (forma) cabeceras['Content-Encoding'] = forma === 'gz' ? 'gzip' : forma;
    da.writeHead(200, { ...cabeceras, 'Content-Length': peso });
    if (pide.method === 'HEAD' || pagina) return da.end(pide.method === 'HEAD' ? undefined : pagina);
    if (da.destroyed) return; // se ha ido antes de empezar
    pipeline(fs.createReadStream(cual), da, () => {}); // si alguien se va a mitad, el archivo se cierra
  }

  // Para el alojamiento: dice si todo está en su sitio, qué versión es y cuánta gente juega.
  async function salud(da) {
    const juego = path.join(web, 'index.pck'), datos = await fsp.stat(juego).catch(() => null);
    const jugadores = [...partidas.values()].reduce((n, p) => n + p.jugadores.size, 0);
    version = datos ? await huella(juego, datos) : '';
    da.writeHead(datos ? 200 : 503, { 'Content-Type': 'application/json', 'Cache-Control': 'no-store' });
    da.end(JSON.stringify({ bien: !!datos, version, partidas: partidas.size, jugadores }));
  }

  huellaDe(path.join(web, 'index.pck')).then(v => { version = v; }, () => {});
  const servidor = http.createServer((pide, da) => { atender(pide, da).catch(error => { console.error(error); da.destroy(); }); });
  // El alojamiento reutiliza las conexiones. Si se cierran antes que las suyas, alguna visita falla.
  servidor.keepAliveTimeout = 120_000;
  servidor.headersTimeout = 125_000;

  servidor.on('upgrade', (pide, socket, resto) => {
    socket.on('error', () => socket.destroy()); // sin esto, un corte aquí apagaría el servidor entero
    const ruta = /^\/partida(?:\/([^/?#]{1,40}))?$/.exec(pide.url);
    const clave = pide.headers['sec-websocket-key'];
    if (!ruta || !clave || pide.headers.upgrade?.toLowerCase() !== 'websocket') return socket.end('HTTP/1.1 400 Bad Request\r\nConnection: close\r\n\r\n', () => socket.destroy());
    const acepta = crypto.createHash('sha1').update(clave + '258EAFA5-E914-47DA-95CA-C5AB0DC85B11').digest('base64');
    socket.write(`HTTP/1.1 101 Switching Protocols\r\nUpgrade: websocket\r\nConnection: Upgrade\r\nSec-WebSocket-Accept: ${acepta}\r\n\r\n`);
    if (resto.length) socket.unshift(resto);
    entrar(socket, ruta[1]?.toUpperCase(), insiste(pide));
  });

  const pulso = setInterval(() => { for (const canal of canales) canal.latir(); }, latido);
  const minuto = setInterval(() => entradas.clear(), 60_000);
  servidor.on('close', () => { clearInterval(pulso); clearInterval(minuto); });
  servidor.partidas = partidas;
  // Antes de apagarse avisa a quien esté jugando.
  servidor.despedir = () => { for (const c of canales) { c.avisar({ t: 'fin', motivo: 'obras' }); c.cerrar(1001); } };
  servidor.cerrarTodo = () => new Promise(listo => { for (const c of canales) c.socket.destroy(); servidor.close(listo); servidor.closeAllConnections(); });
  return servidor;
}

if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  // Un alojamiento dice su puerto en PORT, y solo entonces se aceptan visitas de fuera.
  const alojado = Number(process.env.PORT), puerto = alojado || Number(process.argv[2]) || PUERTO;
  const direccion = (process.env.DIRECCION || process.env.RENDER_EXTERNAL_URL || '').replace(/\/+$/, '');
  const servidor = crearServidor({ alojado: !!alojado, direccion: /^https?:\/\/[\w.:-]+$/.test(direccion) ? direccion : '' });
  servidor.on('error', e => {
    console.error(e.code === 'EADDRINUSE' ? `El puerto ${puerto} ya está en uso. ¿Está abierto en otra ventana?` : e.message);
    process.exit(1);
  });
  servidor.listen(puerto, alojado ? '0.0.0.0' : '127.0.0.1', () => console.log(`ScaryNight está en ${alojado ? 'el puerto ' : 'http://localhost:'}${puerto}`));
  for (const aviso of ['SIGTERM', 'SIGINT']) process.once(aviso, () => { servidor.despedir(); setTimeout(() => process.exit(0), 400); });
}
