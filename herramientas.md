# Herramientas

De los repositorios que salían en los vídeos, aquí está lo que usa ScaryNight, lo que no y por qué. Están todos bajados en este Mac, en `Documentos/Juegos`.

## Las que usamos

| Herramienta | Dónde está | Para qué |
|---|---|---|
| [godogen](https://github.com/htdt/godogen), solo su guía de motores | `.claude/skills/engine-guide` | Los fallos de Godot que no dan error y cuesta encontrar |
| [godot-mcp](https://github.com/Coding-Solo/godot-mcp) | `.mcp.json` | Que Claude abra Godot, ejecute el juego y lea los errores. Necesita Godot, así que sirve en este Mac. La primera vez, Claude Code pide permiso |

Si la guía y este proyecto se contradicen, manda el proyecto. Aquí las salas se construyen por código y la física es la de Godot.

## Las que no usamos

| Herramienta | Por qué no |
|---|---|
| Terrain3D, godot_voxel y Effekseer | Son extensiones de Godot, y la versión para navegador las tiene apagadas (`extensions_support=false`). Además, el juego pasa dentro de una casa |
| JoltPhysics y recastnavigation | Godot ya los trae. El juego no usa cuerpos físicos sueltos ni mapas de navegación |
| La parte de godogen que crea imágenes, 3D y sonido | Usa servicios de pago o una tarjeta NVIDIA. Aquí todo se fabrica con código |
| sprite-gen | Hace dibujos en 2D con una cuenta aparte. Quizá sirva para la publicidad |
| Claude-Code-Game-Studios | Es una plantilla para empezar de cero, y sus reglas chocarían con las nuestras |
| unity-mcp | Es para Unity |

## Los consejos del primer vídeo

- **Que se revise solo:** ya lo hacen los robots de prueba. Es lo primero que hay que pasar después de cada cambio.
- **Projects:** una tarea cada vez, porque varias a la vez gastan antes el límite.
- **Modo automático:** solo con todo guardado en Git, para poder volver atrás.
- **Tareas programadas:** todavía no hay ninguna.
