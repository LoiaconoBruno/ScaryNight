# Estudio de fotos

Aquí se hacen las imágenes del diario. Es un proyecto de Godot aparte y el juego no lo usa.

1. Prepara las figuras que vayas a fotografiar:

   ```bash
   mkdir -p mallas && node ../taller/construir.mjs --cruda mallas bruja pato
   ```

2. Abre el estudio. Se cierra solo tras 25 minutos sin uso:

   ```bash
   godot --path .
   ```

3. En otra terminal, pide las fotos:

   | Comando | Qué hace |
   |---|---|
   | `node fotos.mjs hoja:bruja:2.55` | Ficha con cuatro vistas. El número es la altura del personaje |
   | `node grupo.mjs borrador` | Foto de grupo rápida. Con `final` sale en grande |
   | `node retratos.mjs =bruja` y luego `python3 recorta.py bruja` | Retrato sin fondo |
