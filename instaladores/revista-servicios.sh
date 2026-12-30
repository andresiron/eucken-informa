#!/bin/bash
# Bloque «Servicios de Eucken» en la portada de la revista. Uso: bash revista-servicios.sh COMMIT poner | bash revista-servicios.sh COMMIT quitar
set -u
c=${1:-main}; que=${2:-poner}
P=${P:-$HOME/domains/revistaeucken.com/public_html/indes}; U=${U:-https://revistaeucken.com/indes/index.php/home}
B=${B:-https://raw.githubusercontent.com/andresiron/eucken-informa/$c/curso}
R=$HOME/respaldos-tesis/$(date +%Y%m%d-%H%M%S)-revista; T=$(mktemp -d); trap 'rm -rf "$T"; echo "=== FIN"' EXIT
echo "=== PORTADA DE LA REVISTA ($que) $(date '+%F %T') ==="
[ -f "$P/config.inc.php" ] || { echo "ERROR: no se encontro la revista. No se cambio nada."; exit 1; }
curl -fsSL --max-time 60 -o "$T/r.tgz" "$B/revista-servicios.tgz" && (cd "$T" && echo "403e2d965e97575d39a2d40fd2c37809158a369046d8930a9c10d5e0136be63c  r.tgz" | sha256sum -c && tar -xzf r.tgz) || { echo "ERROR: la descarga no coincide. No se cambio nada."; exit 1; }
(umask 077; mkdir -p "$R")
mira() { s=$(curl -sL -A Mozilla/5.0 --max-time 60 -o "$T/v.html" -w '%{http_code}' "$1"); f=$(grep -c '</html>' "$T/v.html"); n=$(grep -o 'id="eucken-servicios"' "$T/v.html" | wc -l); t=$(wc -c < "$T/v.html"); }
mira "$U"; antes=$t; [ "$s" = 200 ] && [ "$f" -ge 1 ] || { echo "ERROR: la portada no responde bien (HTTP $s). No se cambio nada."; exit 1; }
php "$T/cambia.php" "$P/config.inc.php" "$T/bloque.json" "$R/portada.json" "$que" || { echo "No se cambio nada."; exit 1; }
sleep "${ESPERA:-3}"; q=1; [ "$que" = quitar ] && q=0; mal=0
mira "$U?v=$RANDOM"; echo "portada: HTTP $s | completa: $f | bloque: $n | tamano antes y ahora: $antes, $t"; [ "$s" = 200 ] && [ "$f" -ge 1 ] && [ "$n" = $q ] || mal=1
a=$(grep -oE 'https?://[^" ]+/article/view/[A-Za-z0-9._-]+' "$T/v.html" | head -1)
if [ -n "$a" ]; then mira "$a"; echo "un articulo: HTTP $s | bloque: $n (debe ser 0)"; [ "$s" = 200 ] && [ "$n" = 0 ] || mal=1; fi
if [ $mal = 1 ]; then php "$T/cambia.php" "$P/config.inc.php" "$T/bloque.json" "$R/portada.json" volver; echo "RESULTADO: hubo un problema y se dejo la portada como estaba."; exit 1; fi
echo "Respaldo en $R"; echo "RESULTADO: TODO BIEN"
