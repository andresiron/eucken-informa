#!/bin/bash
# Boton del curso en el menu de la revista. Quita el aviso grande si estaba. Uso: bash revista-menu.sh COMMIT poner | bash revista-menu.sh COMMIT quitar
set -u
c=${1:-main}; que=${2:-poner}
P=${P:-$HOME/domains/revistaeucken.com/public_html/indes}; U=${U:-https://revistaeucken.com/indes/index.php/home}
B=${B:-https://raw.githubusercontent.com/andresiron/eucken-informa/$c/curso}
R=$HOME/respaldos-tesis/$(date +%Y%m%d-%H%M%S)-menu; T=$(mktemp -d); trap 'rm -rf "$T"; echo "=== FIN"' EXIT
echo "=== MENU DE LA REVISTA ($que) $(date '+%F %T') ==="
[ -f "$P/config.inc.php" ] || { echo "ERROR: no se encontro la revista. No se cambio nada."; exit 1; }
curl -fsSL --max-time 60 -o "$T/m.tgz" "$B/revista-menu.tgz" && (cd "$T" && echo "215bb8c9a8deaeda68a66ed645b03c05f5b1ada1ee549545b50a904fb713f2d9  m.tgz" | sha256sum -c && tar -xzf m.tgz) || { echo "ERROR: la descarga no coincide. No se cambio nada."; exit 1; }
(umask 077; mkdir -p "$R"); K=$P/config.inc.php
limpia() { find "$P/cache" -maxdepth 1 -type f \( -name 'fc-navigationMenu*' -o -name 'wc-*' \) -delete 2>/dev/null; }
php "$T/menu.php" "$K" "$R/menu.json" "$que" || { echo "No se cambio nada."; exit 1; }
b=0; if [ "$que" = poner ]; then php "$T/cambia.php" "$K" "$T/bloque.json" "$R/portada.json" poner >/dev/null 2>&1 && { b=1; echo "aviso grande de arriba: quitado"; }; fi
limpia; sleep "${ESPERA:-3}"; mal=0; q=1; [ "$que" = quitar ] && q=0
mira() { s=$(curl -sL -A Mozilla/5.0 --max-time 60 -o "$T/v.html" -w '%{http_code}' "$1"); f=$(grep -c '</html>' "$T/v.html"); n=$(tr '\n' ' ' < "$T/v.html" | grep -oE '<ul id="navigationPrimary".*' | sed 's#</nav>.*##' | grep -o 'cursos/redaccion-articulos-cientificos.php' | wc -l); a=$(grep -o 'EUCKEN-MENU inicio' "$T/v.html" | wc -l); g=$(grep -o 'id="eucken-curso"' "$T/v.html" | wc -l); }
mira "$U?v=$RANDOM"; echo "portada: HTTP $s | completa: $f | boton en el menu: $n | aspecto: $a | aviso grande: $g"
[ "$s" = 200 ] && [ "$f" -ge 1 ] && [ "$n" = $q ] && [ "$a" = $q ] && [ "$g" = 0 ] || mal=1
x=$(grep -oE 'https?://[^" ]+/article/view/[A-Za-z0-9._-]+' "$T/v.html" | head -1)
if [ -n "$x" ]; then mira "$x"; echo "un articulo: HTTP $s | completa: $f"; [ "$s" = 200 ] && [ "$f" -ge 1 ] || mal=1; fi
if [ $mal = 1 ]; then php "$T/menu.php" "$K" "$R/menu.json" volver; [ $b = 1 ] && php "$T/cambia.php" "$K" "$T/bloque.json" "$R/portada.json" volver; limpia; echo "RESULTADO: hubo un problema y se dejo todo como estaba."; exit 1; fi
echo "Respaldo en $R"; echo "RESULTADO: TODO BIEN"
