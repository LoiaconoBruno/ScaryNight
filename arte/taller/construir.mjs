// node construir.mjs [--detalle 1] [--web carpeta] nombre...   → ../modelos/nombre.glb
// node construir.mjs --juego si [--detalle 1.7] nombre...       → ../../juego/modelos/nombre.glb, ligero y con huesos
import { construye, glb, web, cruda, fundir } from './malla.mjs'; import { aligera, FINO } from './aligerar.mjs';
import fs from 'node:fs'; import path from 'node:path'; import { fileURLToPath } from 'node:url'; import { Worker, isMainThread, workerData } from 'node:worker_threads';
const aqui = path.dirname(fileURLToPath(import.meta.url));
if (isMainThread) {
  const a = process.argv.slice(2), op = { detalle: 0, web: '', cruda: '', juego: '', salida: '' }; const n = [];
  for (let i = 0; i < a.length; i++) a[i].startsWith('--') ? op[a[i].slice(2)] = a[++i] : n.push(a[i]);
  op.salida ||= path.join(aqui, op.juego ? '../../juego/modelos' : '../modelos'); op.detalle ||= op.juego ? 1.7 : 1; const cola = [...n]; let mal = 0; // de a dos para no llenar la memoria
  await Promise.all([0, 1].map(async () => { while (cola.length) { const x = cola.shift(); await new Promise(ok => { const w = new Worker(fileURLToPath(import.meta.url), { workerData: { x, op } }); w.on('error', e => { mal = 1; console.log(x, 'ERROR', e.stack?.split('\n').slice(0, 3).join(' | ')); }); w.on('exit', ok); }); } }));
  process.exit(mal);
} else {
  const { x, op } = workerData, t = Date.now(), figura = fs.existsSync(path.join(aqui, 'personajes', x + '.mjs')) ? (await import(`./personajes/${x}.mjs`)).default : (await import('./muebles.mjs'))[x] ?? (await import('./adornos.mjs'))[x] ?? (await import('./objetos.mjs'))[x] ?? (await import('./juguetes.mjs'))[x] ?? (await import('./persecucion.mjs'))[x], m = figura({ juego: !!op.juego }), M = construye(m.partes, { ...m, detalle: +op.detalle * (op.juego ? m.ligero ?? 1 : 1) });
  if (op.juego) { M.grupos = (M.separado ? M.grupos : fundir(M.grupos)).map(g => aligera(g, { fino: FINO[x] ?? .004 })); M.nt = M.grupos.reduce((s, g) => s + g.idx.length / 3, 0); M.nv = M.grupos.reduce((s, g) => s + g.pos.length, 0); }
  if (op.cruda) cruda(M, path.join(op.cruda, x + '.malla')); if (!op.cruda && !op.web) glb(M, path.join(op.salida, (op.juego && m.nombre || x) + '.glb'), !!op.juego); if (op.web) web(M, x, path.join(op.web, x + '.json'));
  console.log(`${x}: ${m.partes.length} piezas, ${M.nt} triángulos, ${M.nv} vértices, ${((Date.now() - t) / 1000).toFixed(1)} s`);
}
