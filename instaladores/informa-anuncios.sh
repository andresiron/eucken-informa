#!/bin/bash
# Anuncios propios en Eucken Informa. Uso: bash informa-anuncios.sh COMMIT poner | bash informa-anuncios.sh COMMIT quitar
set -u
c=${1:-main}; que=${2:-poner}
P=${P:-$HOME/domains/revistaeucken.com/public_html/informa}; U=${U:-https://revistaeucken.com/informa}
B=${B:-https://raw.githubusercontent.com/andresiron/eucken-informa/$c/curso}
R=$HOME/respaldos-tesis/$(date +%Y%m%d-%H%M%S)-informa; O=$HOME/respaldos-tesis/informa-antes-de-anuncios; T=$(mktemp -d); trap 'rm -rf "$T"; echo "=== FIN"' EXIT
echo "=== ANUNCIOS DE INFORMA ($que) $(date '+%F %T') ==="
[ -f "$P/index.php" ] && [ -f "$P/includes/anuncios.php" ] || { echo "ERROR: no se encontro Informa. No se cambio nada."; exit 1; }
mkdir -p "$R" && cp -p "$P/index.php" "$P/includes/anuncios.php" "$R/" || { echo "ERROR: no se pudo respaldar. No se cambio nada."; exit 1; }
[ -f "$P/includes/anuncios-propios.php" ] && cp -p "$P/includes/anuncios-propios.php" "$R/"
puestos() { grep -q 'anuncios-propios.php' "$P/includes/anuncios.php"; }
vuelve() { cat "$1/index.php" > "$P/index.php"; cat "$1/anuncios.php" > "$P/includes/anuncios.php"; [ -f "$1/anuncios-propios.php" ] && cat "$1/anuncios-propios.php" > "$P/includes/anuncios-propios.php"; return 0; }
if [ "$que" = quitar ]; then
  puestos && [ -f "$O/index.php" ] || { echo "Los anuncios no estan puestos. No se cambio nada."; exit; }
  vuelve "$O"
else
  curl -fsSL --max-time 60 -o "$T/a.tgz" "$B/informa-anuncios.tgz" && (cd "$T" && echo "8e84a6618d517d9295c15ff5f80f39a47af2dee464340ff520965796f51fdfa0  a.tgz" | sha256sum -c) || { echo "ERROR: la descarga no coincide. No se cambio nada."; exit 1; }
  mkdir "$T/n" "$T/o" && tar -xzf "$T/a.tgz" -C "$T/n" && php -l "$T/n/anuncios-propios.php" >/dev/null || { echo "ERROR en el paquete. No se cambio nada."; exit 1; }
  if ! puestos; then
    mkdir -p "$O" && cp "$R/index.php" "$R/anuncios.php" "$O/" || exit 1
    php "$T/n/cambios.php" "$P" "$T/o" && php -l "$T/o/index.php" >/dev/null && php -l "$T/o/anuncios.php" >/dev/null || { echo "No se cambio nada."; exit 1; }
  fi
  cat "$T/n/anuncios-propios.php" > "$P/includes/anuncios-propios.php"; chmod 644 "$P/includes/anuncios-propios.php"
  if [ -f "$T/o/index.php" ]; then cat "$T/o/anuncios.php" > "$P/includes/anuncios.php"; cat "$T/o/index.php" > "$P/index.php"; fi
fi
sleep "${ESPERA:-4}"; mal=0
baja() { curl -sL -A Mozilla/5.0 --max-time 40 -o "$T/v.html" -w '%{http_code}' "$U/$1"; }
s=$(baja "?v=$RANDOM"); n=$(grep -c 'ep-portada"\|ep-portada ' "$T/v.html"); f=$(grep -c '</html>' "$T/v.html"); echo "portada: HTTP $s | completa: $f | anuncio: $(grep -o 'data-lu="portada"' "$T/v.html" | wc -l)"
q=1; [ "$que" = quitar ] && q=0; [ "$s" = 200 ] && [ "$f" -ge 1 ] && [ "$(grep -o 'data-lu="portada"' "$T/v.html" | wc -l)" = $q ] || mal=1
ls=$(grep -oE '/informa/n/[a-z0-9-]+' "$T/v.html" | sort -u | sed 's#/informa/##'); t=0; con=0; err=0
for a in $ls; do s=$(baja "$a"); t=$((t + 1)); [ "$s" = 200 ] && grep -q '</html>' "$T/v.html" || { err=$((err + 1)); echo "  nota con problema: $a (HTTP $s)"; }; grep -q 'data-ep=' "$T/v.html" && con=$((con + 1)); done
echo "notas revisadas: $t | con anuncio: $con | con problema: $err"; [ $t -gt 0 ] && [ $err = 0 ] || mal=1
[ "$que" = poner ] && [ $con = 0 ] && mal=1
if [ $mal = 1 ]; then vuelve "$R"; echo "RESULTADO: hubo un problema y se dejo todo como estaba."; exit 1; fi
echo "bloques de AdSense guardados: $(cd "$P" && php -r '@require "includes/config.php"; foreach (["medio","final"] as $x) echo $x, "=", function_exists("setting") && preg_match("/^\d{6,20}$/D", (string)setting("adsense_$x")) ? "si " : "no ";' 2>/dev/null | tail -c 40)"
echo "Respaldo en $R"; echo "RESULTADO: TODO BIEN"
