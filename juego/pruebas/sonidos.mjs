// Comprueba que todo sonido que pide el juego existe, y dice cuáles sobran.
import fs from 'node:fs'; import path from 'node:path'; import { fileURLToPath } from 'node:url';
const raiz = fileURLToPath(new URL('../', import.meta.url)), codigo = fs.readdirSync(raiz, { recursive: true }).filter(f => f.endsWith('.gd') && !f.startsWith('pruebas')).map(f => fs.readFileSync(path.join(raiz, f), 'utf8')).join('\n');
const hay = new Set(fs.readdirSync(path.join(raiz, 'sonido')).filter(f => f.endsWith('.wav')).map(f => f.slice(0, -4))), pide = new Set(['golpe_piano', 'golpe_mueble', ...['ba', 'la', 'de', 'se', 'gi', 'ti', 'mo', 'ro', 'nu', 'ku'].map(s => 'voz_' + s), ...['trasto', 'remedios', 'evaristo', 'colmillo', 'paquito', 'condesa'].map(s => 'risa_' + s)]);
const NO = new Set(['arriba', 'abajo', 'izquierda', 'derecha', 'vuelta', 'pato', 'sapo', 'piano', 'mueble', 'golpe_', 'risa_', 'voces', 'voz_', 'explota']);
for (const m of codigo.matchAll(/Sonido\.(?:efecto|en|musica|al_compas)\((.*)/g)) for (const n of m[1].matchAll(/"([a-z_]+)"/g)) if (!NO.has(n[1])) pide.add(n[1]);
for (const m of codigo.matchAll(/musica_previa :?= "([a-z_]+)"/g)) pide.add(m[1]);
const faltan = [...pide].filter(n => !hay.has(n)), sobran = [...hay].filter(n => !pide.has(n));
console.log(`${pide.size} sonidos pedidos · faltan: ${faltan.join(' ') || 'ninguno'} · sin usar: ${sobran.join(' ') || 'ninguno'}`); process.exit(faltan.length ? 1 : 0);
