#!/bin/bash
# Bloque «Servicios de Eucken» en la portada de la revista. Uso: bash revista-servicios.sh COMMIT poner | bash revista-servicios.sh COMMIT quitar
set -u
c=${1:-main}; que=${2:-poner}
P=${P:-$HOME/domains/revistaeucken.com/public_html/indes}; U=${U:-https://revistaeucken.com/indes/index.php/home}
B=${B:-https://raw.githubusercontent.com/andresiron/eucken-informa/$c/curso}
R=$HOME/respaldos-tesis/$(date +%Y%m%d-%H%M%S)-revista; T=$(mktemp -d); trap 'rm -rf "$T"; echo "=== FIN"' EXIT
echo "=== PORTADA DE LA REVISTA ($que) $(date '+%F %T') ==="
[ -f "$P/config.inc.php" ] || { echo "ERROR: no se encontro la revista. No se cambio nada."; exit 1; }
curl -fsSL --max-time 60 -o "$T/r.tgz" "$B/revista-servicios.tgz" && (cd "$T" && echo "5af180638b2b5251d3b607fb8e1470b5a91a33582a18f32aa4816389ab4e6861  r.tgz" | sha256sum -c && tar -xzf r.tgz) || { echo "ERROR: la descarga no coincide. No se cambio nada."; exit 1; }
(umask 077; mkdir -p "$R")
mira() { s=$(curl -sL -A Mozilla/5.0 --max-time 60 -o "$T/v.html" -w '%{http_code}' "$1"); f=$(grep -c '</html>' "$T/v.html"); n=$(grep -o 'id="eucken-servicios"' "$T/v.html" | wc -l); t=$(wc -c < "$T/v.html"); }
mira "$U"; antes=$t; [ "$s" = 200 ] && [ "$f" -ge 1 ] || { echo "ERROR: la portada no responde bien (HTTP $s). No se cambio nada."; exit 1; }
php "$T/cambia.php" "$P/config.inc.php" "$T/bloque.json" "$R/portada.json" "$que" || { echo "No se cambio nada."; exit 1; }
sleep "${ESPERA:-3}"; q=1; [ "$que" = quitar ] && q=0; mal=0
mira "$U?v=$RANDOM"; echo "portada: HTTP $s | completa: $f | bloque: $n | tamano antes y ahora: $antes, $t"; [ "$s" = 200 ] && [ "$f" -ge 1 ] && [ "$n" = $q ] || mal=1
if [ "$que" = poner ]; then d=$(grep -o "@keyframes evab" "$T/v.html" | wc -l); g=$(grep -o 'class="ev-i"' "$T/v.html" | wc -l); k=$(grep -o 'id="eucken-curso"' "$T/v.html" | wc -l); z=$(grep -oE "class=\"[^\"]*(page_index_journal|pkp_structure_main)" "$T/v.html" | wc -l); echo "diseno: $d | dibujos: $g | aviso del curso: $k | lugar de arriba encontrado: $([ "$z" -ge 1 ] && echo si || echo no)"; [ "$k" = 1 ] && [ "$z" -ge 1 ] || mal=1; [ "$d" -ge 1 ] && [ "$g" -ge 2 ] || mal=1; fi
a=$(grep -oE 'https?://[^" ]+/article/view/[A-Za-z0-9._-]+' "$T/v.html" | head -1)
if [ -n "$a" ]; then mira "$a"; echo "un articulo: HTTP $s | bloque: $n (debe ser 0)"; [ "$s" = 200 ] && [ "$n" = 0 ] || mal=1; fi
if [ $mal = 1 ]; then php "$T/cambia.php" "$P/config.inc.php" "$T/bloque.json" "$R/portada.json" volver; echo "RESULTADO: hubo un problema y se dejo la portada como estaba."; exit 1; fi
echo "Respaldo en $R"; echo "RESULTADO: TODO BIEN"
