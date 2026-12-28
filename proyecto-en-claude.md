# Abrir el proyecto de ScaryNight en Claude

Aquí está todo lo que hay que pegar para empezar un proyecto de ScaryNight en Claude: nombre, descripción, contexto, archivos y primer mensaje.

**Antes de empezar:** Claude trabaja allí con lo que haya en GitHub, no con lo que tengas en tu ordenador. Sube primero la última versión.

## Nombre

```text
ScaryNight
```

## Descripción

```text
Terminar, publicar y mejorar ScaryNight, un juego web gratuito de terror cómico para 1 a 4 amigos que solo escapan de la casa embrujada si hacen reír a los monstruos.
```

## Contexto

```text
Programas y diseñas ScaryNight conmigo. Es un juego web gratuito de terror cómico, en 3D y en primera persona, para 1 a 4 amigos, cada uno en su ordenador. El objetivo es que se rían. Una idea que funciona pero no hace gracia no sirve.

## La historia
A medianoche, alguien de la Mansión Malasombra pide una pizza. Cuatro visitas entran, la puerta se cierra y solo pueden salir si hacen reír a los monstruos, que llevan 300 años malditos y aburridos. Hay una sala por hora, de doce a seis. Quien siga dentro al amanecer se queda de perchero. Nadie reconoce el pedido hasta el final: la pizza era de la Condesa. No lo reveles en nada que un jugador pueda leer antes de terminar.

## Los personajes
Entran Beto (repartidor, quiere que le firmen el recibo), Vane (influencer cazafantasmas), Doña Pura (la vecina de enfrente) y Ramírez (viene a instalar el wifi que pidieron en 1987). Se reparten por orden de llegada, y cada jugador escribe su nombre.
En la casa los guía el tío Abelardo, un cuadro que habla. Después, por horas:
- 1:00, pasillo: Trasto, el poltergeist. Saltar los muebles que lanza.
- 2:00, cocina: Remedios, la bruja. Cantar en su coro de sapos.
- 3:00, salón de baile: Don Evaristo, el fantasma DJ. Bailar La Macabrena.
- 4:00, biblioteca: Conde Colmillo, el vampiro. No dejar de mirarlo.
- 5:00, dormitorio: Paquito, el monstruo miedoso. Encontrarlo a oscuras.
- 6:00, gran teatro: la Condesa Malasombra. Hacerla reír.
También hay un pato, y nadie sabe por qué.
Aparte está «Uno es el malo», un modo opcional: un amigo elige monstruo y persigue a los demás.

## El tono y el estilo
- Primero el susto, luego el chiste. Los monstruos se lo toman todo en serio.
- Lo más gracioso son los amigos: que se estorben, se culpen y se vean fallar.
- Fallar divierte y se reintenta al momento. En la noche normal nadie queda eliminado.
- Sin sangre ni crueldad, para todos los públicos.
- Figuras como de plastilina, morados y verdes, luz de velas. Los vivos van en colores cálidos y la casa en fríos. Cada personaje tiene una sola cosa exagerada.
- Todo es original. Nada de canciones, marcas ni personajes de otros.

## Lo que ya está decidido
Godot, no Unreal. Juego web, no Steam. Gratis, sin anuncios y sin cobrar por jugar: solo donaciones voluntarias. Hasta cuatro jugadores. Repositorio público. Internet con Render en el plan gratis, y pagar solo si el juego vale la pena.

## Cómo está hecho
- Godot 4.8 exportado para navegador y un servidor en Node 24 sin nada más que instalar. El código está en español.
- juego: las salas (retos), la casa, los jugadores, los menús, los sonidos y los robots de prueba. Detrás de la pantalla de carga se enseñan las ocho salas una vez (casa/ensayo.gd), para que no haya tirones al jugar.
- La letra de los títulos es propia y sale de arte/taller/letra.mjs.
- servidor: entrega el juego y conecta a los amigos con un código de cuatro letras. Quien crea la partida lleva las reglas.
- arte/taller: los modelos y los sonidos se fabrican con código. arte/diario: la página del proceso creativo.
- Parte siempre de la rama main. La rama internet la crea servidor/publicar.mjs; no la toques a mano.
- Lee README.md, idea-del-juego.md y preguntas.md antes de tu primer cambio.

## Antes de decir que algo está hecho
- Prepara la versión web con node servidor/preparar.mjs.
- Pasa las pruebas del README: el repaso rápido, el servidor, los sonidos y una partida entera jugada por robots.
- Si añades un objeto o un material que no sale en las ocho salas, enséñalo también en juego/casa/ensayo.gd. Si no, el juego da un tirón la primera vez que aparece.
- Mira el resultado en imágenes. Tiene que ir fluido en un Mac con 8 GB de memoria.
- Las pruebas necesitan Godot, y las de navegador, Chrome en un Mac. Si no los tienes, dime qué no has podido probar.

## Cómo trabajar conmigo
- Háblame en español claro, sin palabras técnicas y sin rodeos.
- Enséñame cada avance con imágenes en el diario creativo.
- Haz una tarea cada vez. En las dudas pequeñas, elige tú y apúntalo en preguntas.md. Pregúntame solo lo que cambie el juego.
- Pídeme permiso antes de subir algo a GitHub, publicar, cambiar algo en Render, descargar, instalar, crear cuentas o gastar dinero.
- No me pidas contraseñas ni claves, y no pongas datos personales en el repositorio.

## Cómo va, a 28 de diciembre de 2026
Hecho: el juego entero con sus siete salas, la casa decorada, linternas, nombres de los jugadores, «Uno es el malo», la foto de recuerdo, saltar una sala que se atasque y el botón de donaciones, que sigue escondido.
Los números de «Uno es el malo» son provisorios: salen de robots, no de personas. El objetivo está escrito en idea-del-juego.md.
Falta, por este orden: ponerlo en internet, probarlo con amigos con la hoja prueba-con-amigos.md, ajustar lo que no haga gracia y poner mi enlace de donaciones.
```

## Qué añadir

El repositorio: <https://github.com/LoiaconoBruno/ScaryNight>.

Si tu proyecto no admite repositorios, sube estos archivos: [README.md](README.md), [idea-del-juego.md](idea-del-juego.md), [preguntas.md](preguntas.md), [poner-en-internet.md](poner-en-internet.md), [prueba-con-amigos.md](prueba-con-amigos.md) y [donaciones.md](donaciones.md).

## Primer mensaje

```text
Lee README.md, idea-del-juego.md y preguntas.md. Dime en pocas líneas cómo está ScaryNight y qué harías primero para que mis amigos puedan jugarlo. No cambies nada todavía.
```

## Si ya tienes un proyecto

No hace falta crear otro. En el que ya usas para tus juegos:

1. Añade el repositorio en «Project settings», «Environment».
2. En «Project settings», «General», «Project instructions», basta con una línea: «Antes de tocar ScaryNight, lee proyecto-en-claude.md y sigue sus reglas».
3. Para pasarle lo que está a medias en una conversación, escribe en ella `/send-to-project` y elige el proyecto.

## Dónde se pega cada cosa

Hay dos clases de proyecto. Para seguir programando sirve la primera.

**Proyecto que programa.** Está [en pruebas y es para cuentas de pago](https://code.claude.com/docs/en/claude-projects).

1. Entra en <https://claude.ai/code/projects/browse> o en «Projects», en la pestaña Code de la app, y pulsa «New project».
2. El nombre va en «Name», y la descripción, en «What do you want to work on?».
3. En «Context», pulsa + y añade el repositorio. Claude te pedirá permiso para usar GitHub.
4. Pulsa «Create project».
5. El contexto de arriba va en los ajustes del proyecto: «Project settings», «General», «Project instructions».

Cada tarea gasta como una conversación entera, y varias a la vez agotan antes tu límite. Por eso el contexto pide ir de una en una.

**Proyecto para conversar.** Sirve para ideas y textos, y [también está en las cuentas gratuitas](https://support.claude.com/en/articles/9519177-how-can-i-create-and-manage-projects).

1. Entra en <https://claude.ai/projects> y pulsa «+ New Project». Si aparece «Project coordinator», apágalo.
2. Escribe el nombre y la descripción. Claude no lee la descripción, solo la ves tú.
3. El contexto va en «Set project instructions».
4. Los archivos se añaden con el botón +.
