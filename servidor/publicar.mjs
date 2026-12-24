// Prepara lo que se publica en internet: el servidor y el juego ya sacado, sin nada más.
//   node servidor/publicar.mjs           lo deja en la rama «internet» de este ordenador
//   node servidor/publicar.mjs --subir   además la sube a GitHub, y Render la pone en marcha
// La rama guarda una sola versión, la última: así el proyecto no engorda 50 MB con cada cambio.
// Con --sin-preparar se publica lo que ya hay en web/.
import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const raiz = fileURLToPath(new URL('..', import.meta.url)), RAMA = 'internet', quiere = o => process.argv.includes(o);
const LEEME = `# ScaryNight, versión para jugar

Esta rama la genera \`servidor/publicar.mjs\` y se sustituye entera en cada versión. No la edites a mano: el proyecto está en la rama \`main\`.
`;
// Dice qué Node tiene que usar Render: la línea 24, que es con la que está probado.
const PAQUETE = JSON.stringify({ name: 'scarynight', private: true, engines: { node: '>=24.10.0 <25.0.0' } }, null, 2) + '\n';

if (!quiere('--sin-preparar')) await import('./preparar.mjs');
const juego = fs.readdirSync(path.join(raiz, 'web')).filter(f => /^index\./.test(f)).sort();
for (const hace of ['index.html', 'index.js', 'index.wasm', 'index.pck']) if (!juego.includes(hace)) throw Error(`Falta web/${hace}. Se saca con: node servidor/preparar.mjs`);

const aparte = fs.mkdtempSync(path.join(os.tmpdir(), 'scary-publicar-')), env = { ...process.env, GIT_INDEX_FILE: path.join(aparte, 'indice') };
const git = (...que) => execFileSync('git', que, { cwd: raiz, env, encoding: 'utf8' }).trim();
const pregunta = (...que) => { try { return execFileSync('git', que, { cwd: raiz, encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'] }).trim(); } catch { return ''; } };
try {
  // Se arma con un índice aparte: no toca la rama en la que se trabaja ni sus cambios a medias.
  const poner = (ruta, archivo) => git('update-index', '--add', '--cacheinfo', `100644,${git('hash-object', '-w', '--no-filters', archivo)},${ruta}`);
  for (const [f, texto] of [['README.md', LEEME], ['package.json', PAQUETE]]) { fs.writeFileSync(path.join(aparte, f), texto); poner(f, path.join(aparte, f)); }
  for (const f of ['render.yaml', 'servidor/servidor.mjs', ...juego.map(f => 'web/' + f)]) poner(f, path.join(raiz, f));
  const contenido = git('write-tree');
  if (contenido === pregunta('rev-parse', `${RAMA}^{tree}`)) console.log(`La rama «${RAMA}» ya estaba al día.`);
  else {
    const firma = pregunta('config', '--type=bool', 'commit.gpgsign') === 'true' ? ['-S'] : [];
    const version = git('commit-tree', contenido, ...firma, '-m', `ScaryNight, versión del ${new Date().toLocaleDateString('es', { day: 'numeric', month: 'long', year: 'numeric' })}`, '-m', 'Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>');
    git('update-ref', `refs/heads/${RAMA}`, version);
    console.log(`Versión ${version.slice(0, 7)} en la rama «${RAMA}».`);
  }
} finally { fs.rmSync(aparte, { recursive: true }); }

if (!quiere('--subir')) console.log('Para subirla: node servidor/publicar.mjs --sin-preparar --subir');
else { execFileSync('git', ['push', '--force', 'origin', RAMA], { cwd: raiz, stdio: 'inherit' }); console.log('Subida. Render tarda un par de minutos en ponerla en marcha.'); }
