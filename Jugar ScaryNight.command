#!/bin/bash
# Doble clic para jugar en este Mac. Prepara el juego si hace falta, abre la mansión y el navegador.
cd "$(dirname "$0")" || exit 1
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
fin() { echo; echo "$1"; read -n 1 -s -r -p "Pulsa una tecla para cerrar."; exit 1; }
abre() { open -a "Google Chrome" "$1" 2>/dev/null || open "$1"; }

# Puede haber otra copia del juego abierta en este Mac. Solo sirve la de esta carpeta; si no, se busca otra puerta.
for PUERTA in 8140 8141 8142 8143 8144; do
  CASA="http://127.0.0.1:$PUERTA"
  QUIEN=$(lsof -nP -t -iTCP:$PUERTA -sTCP:LISTEN | head -1)
  [ -z "$QUIEN" ] && break
  if [ "$(lsof -a -p "$QUIEN" -d cwd -Fn | sed -n 's/^n//p')" = "$(pwd -P)" ]; then
    echo "La mansión ya estaba abierta en otra ventana. Uso esa."
    abre "$CASA"
    exit 0
  fi
  QUIEN=ocupada
done
[ "$QUIEN" = ocupada ] && fin "No queda ninguna puerta libre. Cierra otra mansión y prueba de nuevo."

command -v node >/dev/null || fin "Falta Node: se baja de https://nodejs.org"
if [ ! -f web/index.html ] || [ -n "$(find juego servidor/preparar.mjs project.godot export_presets.cfg arte/tarjeta.jpg -type f -newer web/index.html -print -quit)" ]; then
  echo "Hay cambios nuevos: preparo el juego. Tarda más o menos un minuto…"
  node servidor/preparar.mjs || fin "No se pudo preparar. Copia lo de arriba y pásaselo a Claude."
fi
( for _ in $(seq 50); do curl -fs "$CASA/salud" >/dev/null && break; sleep 0.2; done
  abre "$CASA" ) &
echo "Deja esta ventana abierta mientras juegas. Para cerrar la mansión: Control + C."
node servidor/servidor.mjs "$PUERTA" || fin "La mansión no se pudo abrir."
