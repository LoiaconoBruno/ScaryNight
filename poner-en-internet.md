# Poner ScaryNight en internet

Render recoge el juego de una copia que hay en GitHub y lo pone en internet en su plan gratis. Falta un paso, y te toca a ti.

**Antes de empezar:** esa copia es la del 24 de diciembre, sin la casa decorada ni «Uno es el malo». Pídeme que ponga la nueva y sigue cuando te diga que está.

## Crear la web en Render

Son unos cinco minutos, y solo hay que hacerlo una vez.

1. Abre [la página de Render con ScaryNight ya elegido](https://render.com/deploy?repo=https://github.com/LoiaconoBruno/ScaryNight/tree/internet).
2. Entra con tu cuenta de GitHub.
3. Verás un servicio llamado **scarynight** en el plan **Free**. Si te pide un nombre para el «Blueprint», escribe `scarynight`.
4. Pulsa el botón para crearlo. Se llama «Deploy Blueprint» o «Apply».
5. Espera unos minutos, hasta que ponga **Live**.
6. Arriba verás tu dirección, parecida a `https://scarynight.onrender.com`. Ábrela en Chrome y dímela, y compruebo que todo funciona.

**No pongas ninguna tarjeta.** Render dice que [el plan gratis no la necesita](https://render.com/articles/platforms-with-a-real-free-tier-for-developers-in-2026). Sin tarjeta no te pueden cobrar: si se gastan los datos del mes, la web se apaga [hasta el mes siguiente](https://render.com/docs/outbound-bandwidth). Si te la pide de todas formas, para ahí y dímelo.

## Jugar con tus amigos

1. Pulsa «Crear partida», y luego la tecla **L** para copiar el enlace. Mándaselo a tus amigos. En el chat sale una tarjeta con la imagen del juego y el código de la partida.
2. Que cree la partida quien tenga la mejor conexión. Si se corta la suya, se acaba para todos y hay que crear otra. Si se corta la de otro, la partida sigue y le sale un botón para volver.
3. Hablen por una llamada aparte, y con auriculares.

## Qué esperar del plan gratis

- Si nadie juega en 15 minutos, se duerme. El primero que entra espera [cerca de un minuto](https://render.com/docs/free). Con la página abierta no se duerme.
- Caben unas 150 personas nuevas al mes. Quien ya lo jugó no vuelve a descargarlo, salvo que haya una versión nueva.
- Si se queda corto, el siguiente plan cuesta [7 $ al mes](https://render.com/pricing) y no se duerme. Se cambia desde la propia página de Render.

## Cuando haya una versión nueva

La preparo y la subo yo, con `node servidor/publicar.mjs --subir`. Si Render no la pone sola, entra en el servicio y pulsa «Manual Deploy» y luego «Deploy latest commit».
