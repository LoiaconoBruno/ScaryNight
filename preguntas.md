# Preguntas para ti

El juego ya se puede jugar entero. En cada duda elegí una opción para no parar, y casi todas se cambian rápido. Contesta solo las que quieras: lo que no contestes se queda como está.

Para jugar en este Mac, ejecuta `node servidor/preparar.mjs`, que tarda más o menos un minuto y solo hace falta después de un cambio. Luego ejecuta `node servidor/servidor.mjs` y abre <http://127.0.0.1:8140> en Chrome.

## Para jugar con tus amigos

**1. ¿Lo ponemos en internet?**
Hace falta para que cada uno juegue desde su casa. Está todo preparado para Render, y recomiendo empezar gratis:

| | Gratis | De pago |
|---|---|---|
| Cuesta | 0 $ | [7 $ al mes](https://render.com/pricing) |
| La pega | Si nadie juega en 15 minutos se duerme, y tarda [cerca de un minuto](https://render.com/docs/free) en despertar | No se duerme |
| Personas nuevas al mes | Unas 150, por el límite de descarga | Las mismas, y a partir de ahí unos céntimos por cada tanda |

La cuenta la tienes que crear tú. Son unos cinco minutos, sin tarjeta, y los pasos están en [poner-en-internet.md](poner-en-internet.md). Yo pagaría solo si tus amigos piden otra partida.

**2. ¿Subo lo nuevo a GitHub y cambio también la copia que usará Render?**
En GitHub está el juego hasta el 27 de diciembre. Lo de esta última tanda todavía no: los arreglos, el equilibrio, la letra, la foto de recuerdo y lo demás.

Render no usa eso, sino una copia aparte, que es la del 24 de diciembre: sin decorar, sin linternas, sin nombres y sin «Uno es el malo». Cuando me digas que sí, pongo la nueva en los dos sitios. Hazlo antes de crear la web.

## Lo que solo puedes juzgar tú

**3. ¿Qué tal suena?**
La música, los efectos y las voces los fabriqué con código. He medido que estén afinados y a tiempo, pero no puedo oírlos. Es lo primero que me gustaría que probaras. De fluidez va bien en este Mac: 60 imágenes por segundo, también en la entrada, que era la sala más pesada.

**4. ¿Las voces se quedan inventadas?**
Ahora los personajes hablan en un idioma de balbuceos y se lee el subtítulo. También las pueden grabar tú y tus amigos, y seguro que hace más gracia.

**5. ¿Que digan «vosotros» o «ustedes»?**
Ahora hablan como en España, que le pega a una familia de hace trescientos años. Si prefieres que hablen como tú, lo cambio.

**6. ¿Más miedo o más risa?**
Ahora mandan las risas y solo la Condesa va en serio.

**7. ¿Dura lo justo?**
Los robots de prueba, que casi no fallan, acaban la noche en unos 16 minutos. Con personas calculo entre 20 y 25. En el diseño puse 40. Si se hace corto, lo alargo. Si una sala se atasca, en la pausa hay un «Saltar esta sala».

**8. ¿Está equilibrado «Uno es el malo»?**
De momento, solo para robots. Jugaron 120 partidas de cuatro y el monstruo ganaba 86. Bajé de cinco a tres los tirones que hacen falta para descolgar a un amigo, y en otras 120 ganó 70: 58 de cada 100. Lo que no sé es si pasa lo mismo con personas, ni si la persecución dura lo justo: con robots son unos 45 segundos y yo busco entre 1:30 y 4 minutos. Dime quién gana casi siempre y lo ajusto. La tabla está en [idea-del-juego.md](idea-del-juego.md).

## Cómo quieres que funcione

**9. ¿Elegir también el personaje?**
El nombre lo elige cada jugador. El personaje se reparte por orden de llegada: Beto, Vane, Doña Pura y Ramírez. Si juegas en solitario, siempre eres Beto.

**10. ¿Hablar dentro del juego o por Discord?**
Todavía no se puede hablar dentro. Mientras tanto hace falta una llamada aparte. Ponerlo dentro es posible, pero lleva su trabajo.

**11. ¿Hace falta afinar al cantar?**
Con el micrófono solo se mide si gritas, susurras o haces de sapo a tiempo. No importa la nota. Así canta cualquiera.

**12. ¿Está bien que se acabe si se va quien creó la partida?**
Si se va otro, la partida sigue, y puede volver a entrar con un botón. Si quien la creó cambia de pestaña, también sigue. Solo se acaba si cierra el juego o se corta su conexión.

## Detalles

**13. ¿Cuál es tu enlace para donaciones?**
El botón «Invítanos una pizza» está hecho y escondido. Cuando tengas cuenta en Ko-fi o Cafecito, pásame el enlace y lo enciendo. Los pasos están en [donaciones.md](donaciones.md).

**14. ¿Te gusta la letra?**
Los títulos, los botones y los carteles usan ahora una letra propia, redonda como la plastilina. La dibujé con código, así que no hubo que descargar nada. Las frases largas siguen con la letra que trae Godot, que cansa menos.

**15. ¿Dejas que otros copien el proyecto?**
El repositorio es público, pero no dice qué se puede hacer con él. Mientras no diga nada, los demás pueden mirarlo, pero no reutilizarlo.

**16. ¿Te gusta «Mansión Malasombra»?**
Ese nombre lo puse yo.

**17. ¿Te gusta la foto de recuerdo?**
Al acabar la noche, Abelardo les saca una foto delante de la mansión, y siempre se cuela el pato. Cada uno puede guardarla. No sale de su ordenador: el juego no la manda a ningún sitio.

**18. ¿Te gusta la imagen que sale al mandar el enlace?**
Lleva la foto de grupo y la frase «Hazlos reír o quédate de perchero». Solo se puede comprobar en WhatsApp o Discord cuando la web exista.
