# Estilo nuevo para las calculadoras, la tabla y las paginas legales de Eucken Contadores. Uso: bash contadores-estilo.sh COMMIT poner | quitar
(
. ~/.bash_profile >/dev/null 2>&1
B=${B:-https://raw.githubusercontent.com/andresiron/eucken-informa/$1/curso}; U=${U:-https://contadores.revistaeucken.com}; E=${E:-~/domains/revistaeucken.com/public_html/contadores}
R=~/respaldos-tesis/$(date +%Y%m%d-%H%M%S)-contadoresestilo
echo "=== EUCKEN CONTADORES: ESTILO DE LAS PAGINAS"
[ -f "$E/wp-config.php" ] || { echo "RESULTADO: no se encontro Eucken Contadores y no se cambio nada"; exit; }
T=$(mktemp -d ~/curso-tmp.XXXXXX) || exit; trap 'rm -rf "$T"; echo "=== FIN"' EXIT
P=$E/wp-content/mu-plugins/eucken-contadores-estilo.php; C=$E/wp-content/eucken-contadores
limpia() { (cd "$E" && command wp cache flush --allow-root --skip-plugins --skip-themes; command wp litespeed-purge all --allow-root) >/dev/null 2>&1; }
baja() { curl -sL -A "Mozilla/5.0" --max-time 60 -o "$T/$2" -w '%{http_code}' "$1"; }
mkdir -p "$R"; [ -f "$P" ] && cp "$P" "$R/"; [ -d "$C" ] && cp -r "$C" "$R/carpeta-anterior"
if [ "$2" = quitar ]; then rm -f "$P"; rm -rf "$C"; limpia; echo "RESULTADO: se volvio al diseno anterior. Respaldo en $R"; exit; fi
[ "$2" = poner ] || { echo "Falta decir poner o quitar"; exit; }
( cd "$T" && curl -fsSL --retry 2 --max-time 120 -o e.tgz "$B/contadores-estilo.tgz" && echo "8acaae9ff631399c1dc954ec66c35f00834e540d9c870baa53aaaf4a67338ad5  e.tgz" | sha256sum -c --quiet && mkdir n && tar xzf e.tgz -C n ) || { echo "RESULTADO: la descarga no coincide y no se cambio nada"; exit; }
php -l "$T/n/eucken-contadores-estilo.php" >/dev/null 2>&1 || { echo "RESULTADO: el archivo no paso la revision y no se cambio nada"; exit; }
mkdir -p "$C" "$(dirname "$P")" && cp "$T/n/f/"* "$C/" && cp "$T/n/eucken-contadores-estilo.php" "$P" && chmod 755 "$C" && chmod 644 "$C"/* "$P"
limpia; sleep 2; mal=0; n=0; ig=0
for p in calculadoras calculadoras/decimo-tercero calculadoras/codigos-retencion politica-de-privacidad politica-de-cookies terminos-y-condiciones aviso-legal $(cut -d'|' -f1 "$T/n/pruebas.txt" | sed 's#^#calculadoras/#'); do
  n=$((n + 1)); c=$(baja "$U/$p/?v=$(date +%s%N)" p.html); h=$(grep -o '<h1' "$T/p.html" | wc -l)
  { [ "$c" = 200 ] && grep -q 'class="ce-' "$T/p.html" && grep -q '</html>' "$T/p.html" && [ "$h" = 1 ] && grep -q eucken-consent "$T/p.html" && grep -q 'rel="canonical"' "$T/p.html"; } || { mal=$((mal + 1)); echo "  revisar: $p (HTTP $c, titulos $h)"; }
done
for f in estilo.css asistente.js herramienta.js; do c=$(baja "$U/wp-content/eucken-contadores/$f" f); [ "$c" = 200 ] || { mal=$((mal + 1)); echo "  no carga $f (HTTP $c)"; }; done
while IFS='|' read -r s d <&3; do
  curl -s -A "Mozilla/5.0" --max-time 60 -o "$T/a" --data "$d" "$U/calculadoras/$s/"; curl -s -A "Mozilla/5.0" --max-time 60 -o "$T/b" --data "$d" "$U/calculadoras/$s/?anterior=1"
  if [ "$(php "$T/n/comparar.php" "$T/a" "$T/b")" = igual ]; then ig=$((ig + 1)); else mal=$((mal + 1)); echo "  resultado por revisar: $s"; fi
done 3< "$T/n/pruebas.txt"
h=$(baja "$U/?v=$(date +%s)" h.html)
echo "paginas revisadas: $n | calculadoras con el mismo resultado que antes: $ig de $(wc -l < "$T/n/pruebas.txt") | portada: HTTP $h"
if [ "$mal" = 0 ] && [ "$h" = 200 ]; then echo "RESULTADO: TODO BIEN"
else
  rm -f "$P"; rm -rf "$C"; [ -f "$R/eucken-contadores-estilo.php" ] && cp "$R/eucken-contadores-estilo.php" "$P" && cp -r "$R/carpeta-anterior" "$C"
  limpia; echo "RESULTADO: hubo $mal cosas por revisar; se dejo todo como estaba. Pegue esto en Claude"
fi
echo "Respaldo en $R"
)
