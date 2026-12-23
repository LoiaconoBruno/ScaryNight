// node construir.mjs [--detalle 1] [--web carpeta] nombre...   → ../modelos/nombre.glb
import { construye, glb, web, cruda } from './malla.mjs';
import path from 'node:path'; import { fileURLToPath } from 'node:url'; import { Worker, isMainThread, workerData } from 'node:worker_threads';
const aqui = path.dirname(fileURLToPath(import.meta.url));
if (isMainThread) {
  const a = process.argv.slice(2), op = { detalle: 1, web: '', cruda: '', salida: path.join(aqui, '../modelos') }; const n = [];
  for (let i = 0; i < a.length; i++) a[i].startsWith('--') ? op[a[i].slice(2)] = a[++i] : n.push(a[i]);
  const cola = [...n]; let mal = 0; // de a dos para no llenar la memoria
  await Promise.all([0, 1].map(async () => { while (cola.length) { const x = cola.shift(); await new Promise(ok => { const w = new Worker(fileURLToPath(import.meta.url), { workerData: { x, op } }); w.on('error', e => { mal = 1; console.log(x, 'ERROR', e.stack?.split('\n').slice(0, 3).join(' | ')); }); w.on('exit', ok); }); } }));
  process.exit(mal);
} else {
  const { x, op } = workerData, t = Date.now(), m = (await import(`./personajes/${x}.mjs`)).default(), M = construye(m.partes, { ...m, detalle: +op.detalle });
  if (op.cruda) cruda(M, path.join(op.cruda, x + '.malla')); if (!op.cruda && !op.web) glb(M, path.join(op.salida, x + '.glb')); if (op.web) web(M, x, path.join(op.web, x + '.json'));
  console.log(`${x}: ${m.partes.length} piezas, ${M.nt} triángulos, ${M.nv} vértices, ${((Date.now() - t) / 1000).toFixed(1)} s`);
}
