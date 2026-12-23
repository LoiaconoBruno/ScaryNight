# ScaryNight

![Foto de grupo en el vestíbulo: los cuatro visitantes delante y los monstruos detrás](arte/diario/img/grupo.webp)

Juego web gratuito de terror cómico, en primera persona, para 1 a 4 amigos. Cada uno juega desde su navegador, sin instalar nada. El objetivo es que se rían. Se hace con Godot 4.8.

**Cómo va:** ya hay historia y doce personajes en 3D. Todavía no se puede jugar.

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
| [project.godot](project.godot) | El proyecto del juego, todavía vacío |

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
