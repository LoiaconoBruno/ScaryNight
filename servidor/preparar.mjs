// Saca la versión para navegador y la comprime, lista para jugar: node servidor/preparar.mjs
import { spawn } from 'node:child_process';
import fs from 'node:fs/promises';
import path from 'node:path';
import { promisify } from 'node:util';
import { fileURLToPath } from 'node:url';
import zlib from 'node:zlib';
import { huellaDe } from './servidor.mjs';

const raiz = fileURLToPath(new URL('..', import.meta.url)), web = path.join(raiz, 'web'), nueva = path.join(web, '.nueva');
const mega = n => (n / 1e6).toFixed(1).replace('.', ',') + ' MB', suyo = f => /^index\./.test(f);
const { BROTLI_PARAM_QUALITY: calidad, BROTLI_PARAM_LGWIN: ventana, BROTLI_PARAM_SIZE_HINT: peso } = zlib.constants;
// Casi todos los navegadores entienden br, que aprieta más. El gz es para quien no.
const FORMAS = {
  br: datos => promisify(zlib.brotliCompress)(datos, { params: { [calidad]: 9, [ventana]: 24, [peso]: datos.length } }),
  gz: datos => promisify(zlib.gzip)(datos, { level: 9 }),
};

// En Mac, un fallo grave de Godot abre un aviso que nadie ve y no termina nunca: a los cinco minutos se cierra.
const TOPE = +(process.env.TOPE ?? 300);
// Se prepara aparte y se cambia al final: mientras tanto se puede seguir jugando con la anterior.
await fs.rm(nueva, { recursive: true, force: true });
await fs.mkdir(nueva);
const texto = await new Promise((listo, mal) => {
  let t = '';
  const godot = spawn(process.env.GODOT ?? 'godot', ['--headless', '--path', raiz, '--export-release', 'Web', path.join(nueva, 'index.html')], { timeout: TOPE * 1000, killSignal: 'SIGKILL' });
  godot.stdout.on('data', d => { t += d; }); godot.stderr.on('data', d => { t += d; });
  godot.on('error', () => mal(Error('No encuentro Godot. Instálalo o di dónde está con GODOT=/ruta/al/programa.')));
  godot.on('close', (codigo, corte) => {
    if (codigo === 0) listo(t);
    else mal(Error(`${godot.killed ? `Godot no ha terminado en ${TOPE} segundos y lo he cerrado.` : `Godot ha fallado (${codigo ?? corte}).`} Lo último que dijo:\n${t.slice(-2000)}`));
  });
});
const fallos = texto.split('\n').filter(l => /SCRIPT ERROR|^ERROR/.test(l));
if (fallos.length) { console.error(fallos.join('\n')); process.exit(1); }

// La página de carga escribe con la misma letra que el juego. La tarjeta es la foto que sale al mandar el enlace.
await fs.copyFile(path.join(raiz, 'juego/interfaz/letra.ttf'), path.join(nueva, 'index.letra.ttf'));
await fs.copyFile(path.join(raiz, 'arte/tarjeta.jpg'), path.join(nueva, 'index.tarjeta.jpg'));

let antes = 0, ahora = 0;
await Promise.all((await fs.readdir(nueva)).filter(f => /\.(html|js|wasm|pck|svg|ttf)$/.test(f)).map(async f => {
  const archivo = path.join(nueva, f), datos = await fs.readFile(archivo), marca = await huellaDe(archivo), pesos = {};
  await Promise.all(Object.entries(FORMAS).map(async ([como, aprieta]) => {
    const corto = await aprieta(datos);
    if (corto.length > datos.length * 0.95) return; // no merece la pena guardar otra copia
    await fs.writeFile(`${archivo}.${marca}.${como}`, corto); pesos[como] = corto.length;
  }));
  antes += datos.length; ahora += pesos.br ?? datos.length;
  if (datos.length > 1e6) console.log(`${f}: ${mega(datos.length)}${pesos.br ? ' → ' + mega(pesos.br) : ''}`);
}));

for (const viejo of (await fs.readdir(web)).filter(suyo)) await fs.rm(path.join(web, viejo));
for (const f of (await fs.readdir(nueva)).filter(suyo)) await fs.rename(path.join(nueva, f), path.join(web, f));
await fs.rm(nueva, { recursive: true });
console.log(`La versión para navegador está en web/. Quien entre por primera vez descarga ${mega(ahora)} en vez de ${mega(antes)}.`);
