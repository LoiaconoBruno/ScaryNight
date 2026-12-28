# ScaryNight

![Foto de grupo en el vestíbulo: los cuatro visitantes delante y los monstruos detrás](arte/diario/img/grupo.webp)

Juego web gratuito de terror cómico, en primera persona, para 1 a 4 amigos. Cada uno juega desde su navegador, sin instalar nada. El objetivo es que se rían. Se hace con Godot 4.8.

**Cómo va:** ya se puede jugar entero en tu ordenador, solo o en varias ventanas. Está preparado para ponerlo en internet, y falta publicarlo para que cada amigo entre desde su casa.

## Jugar en tu ordenador

En un Mac, haz doble clic en `Jugar ScaryNight.command`: prepara el juego si hay cambios, abre la mansión y el navegador. También se puede hacer a mano.

Hacen falta [Godot 4.8](https://godotengine.org/download) con sus plantillas de exportación para web y [Node](https://nodejs.org) 24. La primera vez, y después de cada cambio, se prepara la versión para el navegador:

```bash
node servidor/preparar.mjs
```

Después se abre la mansión:

```bash
node servidor/servidor.mjs
```

Y se entra en <http://127.0.0.1:8140>. Escribe tu nombre en «Te llamas». Con «Crear partida» sale un código y un enlace. Para hacer de varios amigos a la vez, abre ese enlace en otra ventana. Va mejor en Chrome.

| Tecla | Para qué |
|---|---|
| W A S D y ratón | Caminar y mirar |
| Espacio y C | Saltar y agacharse |
| E | Agarrar, pasar, buscar, acusar |
| Clic | Lanzar la pizza |
| Flechas | Cantar y bailar |
| F | Encender la linterna |
| M | Encender o apagar el micrófono para cantar, en la cocina |
| Intro | Empezar la noche y pasar la frase que están diciendo. Solo quien creó la partida |
| P | Pausa y ajustes. Quien creó la partida tiene ahí «Saltar esta sala» |

Al acabar la noche, Abelardo les saca una foto a todos. Se guarda con un botón.

## Ponerlo en internet

Los pasos para crear la web en Render, gratis, están en [poner-en-internet.md](poner-en-internet.md). Cada versión nueva se publica así:

```bash
node servidor/publicar.mjs --subir
```

Eso prepara el juego y lo manda a la rama `internet`, que lleva solo lo necesario para jugar y guarda una única versión. Sin `--subir`, la rama se queda en tu ordenador.

## La historia

A medianoche, alguien de la Mansión Malasombra pide una pizza. Beto la trae, Ramírez llega por el wifi, y Vane y Doña Pura entran por pura curiosidad. La puerta se cierra y nadie reconoce el pedido.

Cada monstruo guarda una puerta y solo la abre si se ríe. Hay una sala por hora, de doce a seis. Quien siga dentro al amanecer se queda de perchero.

## Los que entran

![Beto, Vane, Doña Pura y Ramírez](arte/diario/img/vivos-color.webp)

| Quién | Por qué entra |
|---|---|
| **Beto**, repartidor de pizza | Trae el pedido y necesita que le firmen el recibo |
| **Vane**, influencer cazafantasmas | Quiere grabar un fantasma de verdad |
| **Doña Pura**, la vecina de enfrente | Lleva cuarenta años queriendo ver la casa por dentro |
| **Ramírez**, técnico de internet | Viene a instalar el wifi que la casa encargó en 1987 |

## Los que ya estaban

![Tío Abelardo, Trasto, Remedios, Don Evaristo, Conde Colmillo, Paquito y la Condesa](arte/diario/img/casa-color.webp)

| Hora | Sala | Quién espera | Qué hay que hacer |
|---|---|---|---|
| 12:00 | Entrada | Tío Abelardo, el cuadro | Aguantar su bienvenida |
| 1:00 | Pasillo | Trasto, el poltergeist | Saltar los muebles que lanza |
| 2:00 | Cocina | Remedios, la bruja | Cantar en su coro de sapos |
| 3:00 | Salón de baile | Don Evaristo, el fantasma DJ | Bailar la Macabrena |
| 4:00 | Biblioteca | Conde Colmillo, el vampiro | No dejar de mirarlo |
| 5:00 | Dormitorio | Paquito, el monstruo miedoso | Encontrarlo a oscuras |
| 6:00 | Gran teatro | La Condesa Malasombra | Hacerla reír |

También hay un pato. Nadie sabe por qué.

## Uno es el malo

Es un modo opcional, para 2 a 4 jugadores. En la entrada, quien creó la partida pulsa **M** para cambiar de juego y **N** para decidir quién hace de malo.

Uno elige entre seis monstruos, cada uno con su poder, y persigue a los demás por el ala prohibida. Las visitas juntan las porciones de la pizza y escapan. A quien atrapa lo deja de perchero, hasta que un amigo lo descuelga.

## Qué hay en cada carpeta

| Dónde | Qué es |
|---|---|
| [idea-del-juego.md](idea-del-juego.md) | El diseño completo y el paso a paso. **Cuenta el final** |
| [arte/diario](arte/diario) | La página con la historia y las figuras que se pueden girar |
| [arte/fichas](arte/fichas) | Cada personaje de frente, de lado y por detrás |
| [arte/proceso](arte/proceso) | Cómo eran las primeras versiones |
| [arte/modelos](arte/modelos) | Los doce personajes en formato GLB |
| [arte/taller](arte/taller) | El código que modela las figuras |
| [arte/estudio](arte/estudio) | El estudio de fotos, un proyecto de Godot aparte |
| [arte/taller/sonido](arte/taller/sonido) | El código que compone la música, los efectos y las voces |
| [juego](juego) | El juego: salas, retos, jugadores, menús y sonidos |
| [juego/pruebas](juego/pruebas) | Los robots que juegan solos para encontrar fallos |
| [servidor](servidor) | El programa que entrega el juego y conecta a los jugadores |
| [poner-en-internet.md](poner-en-internet.md) | Los pasos para publicarlo en Render |
| [donaciones.md](donaciones.md) | Cómo poner el botón de donaciones, y otras ideas para ganar algo |
| [herramientas.md](herramientas.md) | Qué herramientas de fuera usamos y cuáles no |
| [proyecto-en-claude.md](proyecto-en-claude.md) | Lo que Claude tiene que saber para trabajar en ScaryNight |
| [prueba-con-amigos.md](prueba-con-amigos.md) | La hoja para apuntar qué tal fue la noche de prueba |
| [preguntas.md](preguntas.md) | Lo que queda por decidir |

## Ver el diario en tu ordenador

Con Python instalado, desde la carpeta del proyecto:

```bash
python3 -m http.server 8137 --directory arte/diario
```

Después abre <http://localhost:8137>.

## Cambiar un personaje

Cada uno está en `arte/taller/personajes`. Con Node instalado, este comando vuelve a crear su modelo:

```bash
node arte/taller/construir.mjs bruja
```

Para que el cambio llegue al juego, hay que crear también la versión ligera:

```bash
node arte/taller/construir.mjs --juego si bruja
```

## Comprobar que todo funciona

Un repaso rápido, sin abrir ninguna ventana. Comprueba que todos los programas se entienden, construye las ocho salas y prueba la música, los letreros, las teclas y los códigos de partida:

```bash
godot --headless res://juego/pruebas/revisar.tscn
```

Una partida entera jugada por dos robots, a seis veces la velocidad normal:

```bash
node juego/pruebas/probar.mjs --gente 2 --limite 1200 --espera 260
```

Y una de «Uno es el malo», con el conde persiguiendo a tres:

```bash
node juego/pruebas/probar.mjs --gente 4 --caza 1 --malo 2 --monstruo colmillo
```

Con `--retraso 150 --vaiven 60`, los mensajes tardan lo que tardarían por internet.

El servidor, el micrófono y los sonidos se comprueban aparte:

```bash
node --test servidor/prueba.mjs juego/pruebas/micro.mjs && node juego/pruebas/sonidos.mjs
```
