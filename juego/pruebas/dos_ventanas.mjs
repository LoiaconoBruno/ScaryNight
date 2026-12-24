// Dos personas de verdad, sin robots: una crea la partida y otra entra con el enlace, a base de clics y teclas.
// node juego/pruebas/navegador.mjs --salida carpeta --guion juego/pruebas/dos_ventanas.mjs
const ESPIA = `(() => { const W = WebSocket; window.WebSocket = class extends W { constructor(...a) { super(...a); this.addEventListener('message', e => { if (typeof e.data === 'string') { const m = JSON.parse(e.data); if (m.codigo) window.CODIGO = m.codigo; (window.AVISOS ??= []).push(m.t); } }); } }; })()`;
export default async ({ abre, foto, evalua, pide, pausa }) => {
  const raton = async (s, x, y) => { for (const type of ['mouseMoved', 'mousePressed', 'mouseReleased']) await pide('Input.dispatchMouseEvent', { type, x, y, button: type === 'mouseMoved' ? 'none' : 'left', clickCount: 1, buttons: type === 'mousePressed' ? 1 : 0 }, s); };
  const VK = { KeyW: ['w', 87], KeyA: ['a', 65], KeyD: ['d', 68], KeyE: ['e', 69], KeyC: ['c', 67], KeyP: ['p', 80], Space: [' ', 32], Enter: ['Enter', 13] };
  const tecla = async (s, code, seg = .1) => { const d = { code, key: VK[code][0], windowsVirtualKeyCode: VK[code][1], nativeVirtualKeyCode: VK[code][1] }; await pide('Input.dispatchKeyEvent', { type: 'keyDown', ...d }, s); await pausa(seg); await pide('Input.dispatchKeyEvent', { type: 'keyUp', ...d }, s); };
  const lista = async s => { for (let i = 0; i < 120; i++) { if (await evalua(s, `!document.getElementById('carga')`)) return; await pausa(.25); } throw Error('no termina de cargar'); };
  const prepara = async (q, i) => { const s = await abre(q, i); await pide('Page.addScriptToEvaluateOnNewDocument', { source: ESPIA }, s); await pide('Page.reload', {}, s); await pausa(1); await lista(s); await pausa(2.5); return s; };

  const a = await prepara('', 0); await raton(a, 312, 334);
  let codigo; for (let i = 0; i < 40 && !codigo; i++) { await pausa(.25); codigo = await evalua(a, 'window.CODIGO'); }
  console.log('código', codigo); if (!codigo) { await foto(a, 'dos-fallo'); throw Error('no se crea la partida'); }
  const b = await prepara('sala=' + codigo, 1); await foto(b, 'dos-1-invitacion'); await raton(b, 312, 462);
  for (let i = 0; i < 40; i++) { await pausa(.25); if ((await evalua(b, 'window.AVISOS') ?? []).includes('dentro')) break; }
  console.log('quien crea recibe', await evalua(a, 'window.AVISOS'), '· quien entra recibe', await evalua(b, 'window.AVISOS'));
  await pausa(4); await foto(a, 'dos-2-espera-a'); await foto(b, 'dos-2-espera-b');
  await raton(a, 900, 500); await raton(b, 900, 500); await pausa(.6);
  await tecla(b, 'KeyW', 1.2); await tecla(b, 'KeyA', .6); await pausa(1);
  await foto(a, 'dos-3-camina-a'); await foto(b, 'dos-3-camina-b');
  await tecla(a, 'Enter'); await pausa(7); await foto(a, 'dos-4-empieza-a'); await foto(b, 'dos-4-empieza-b');
  await tecla(b, 'KeyP'); await pausa(1.5); await foto(b, 'dos-5-pausa');
};
