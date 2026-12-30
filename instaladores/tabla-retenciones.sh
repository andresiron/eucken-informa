# Tabla de codigos de retencion en Eucken Contadores. Uso: bash tabla-retenciones.sh COMMIT poner | quitar
(
. ~/.bash_profile >/dev/null 2>&1
W=${W:-~/domains}; B=${B:-https://raw.githubusercontent.com/andresiron/eucken-informa/$1/curso}; H=${H:-contadores.revistaeucken.com}; U=${U:-https://$H}
R=~/respaldos-tesis/$(date +%Y%m%d-%H%M%S)-retenciones
T=$(mktemp -d ~/curso-tmp.XXXXXX) || exit
trap 'rm -rf "$T"; echo "=== FIN"' EXIT
echo "=== EUCKEN CONTADORES: TABLA DE RETENCIONES"
wp() { command wp "$@" --allow-root --skip-plugins --skip-themes 2>/dev/null; }
E=
find $W -maxdepth 5 -name wp-config.php -not -path '*/wp-content/*' 2>/dev/null > "$T/sitios.txt"
for c in $(tr ' ' '?' < "$T/sitios.txt"); do d=$(dirname "$c"); u=$(cd "$d" && wp option get home < /dev/null); case "$u" in *"//$H"|*"//$H/") E=$d; break;; esac; done
[ -n "$E" ] || { echo "RESULTADO: no se encontro el WordPress de $H y no se cambio nada. Sitios vistos: $(wc -l < "$T/sitios.txt")"; sed "s#^$HOME/##" "$T/sitios.txt"; exit; }
cd "$E" || exit
echo "sitio: ${E#$HOME/} | WordPress $(wp core version) | tema $(wp option get stylesheet) | complementos: $(command wp option get active_plugins --format=json --allow-root --skip-plugins --skip-themes 2>/dev/null | tr -d '[]"\\' | sed 's#/[^,]*##g' | cut -c1-300)"
P=$E/wp-content/mu-plugins/eucken-retenciones.php; C=$E/wp-content/eucken-retenciones
limpia() { (wp cache flush; command wp litespeed-purge all --allow-root) >/dev/null 2>&1; }
baja() { curl -sL -A "Mozilla/5.0" --max-time 60 -o "$T/$2" -w '%{http_code}' "$1?v=$(date +%s%N)"; }
viva() { [ -n "$1" ] && [ "$(wp post get "$1" --field=post_status)" = publish ]; }
mkdir -p "$R"; [ -f "$P" ] && cp "$P" "$R/"; [ -d "$C" ] && cp -r "$C" "$R/pagina-anterior"
I=$(wp option get eucken_retenciones_pagina)
sacar() { rm -f "$P"; rm -rf "$C"; [ -n "$I" ] && wp post delete "$I" >/dev/null; wp option delete eucken_retenciones_pagina >/dev/null; limpia; }
if [ "$2" = quitar ]; then sacar; echo "RESULTADO: se quito la tabla. El sitio quedo como antes. Respaldo en $R"; exit; fi
[ "$2" = poner ] || { echo "Falta decir poner o quitar"; exit; }
( cd "$T" && curl -fsSL --retry 2 --max-time 120 -o r.tgz "$B/tabla-retenciones.tgz" && echo "1d7c723cf2a281418faf643ddb8f0af740c3abefaf1e60f587fe86d7021fc384  r.tgz" | sha256sum -c --quiet && mkdir n && tar xzf r.tgz -C n ) || { echo "RESULTADO: la descarga no coincide y no se cambio nada"; exit; }
php -l "$T/n/eucken-retenciones.php" >/dev/null 2>&1 || { echo "RESULTADO: el archivo no paso la revision y no se cambio nada"; exit; }
antes=$(baja "$U/calculadoras/retenciones/" a.html); fa=$(grep -c '<input' "$T/a.html")
NUEVA=
if ! viva "$I"; then
  M=$(wp post list --post_type=page --name=calculadoras --post_parent=0 --post_status=publish --field=ID | head -1)
  I=$(wp post create --post_type=page --post_status=publish --post_parent="${M:-0}" --post_name=codigos-retencion --post_title="Tabla de retenciones del SRI" --post_content="Códigos de retención del SRI con el porcentaje vigente, el anterior y la norma que lo respalda." --comment_status=closed --ping_status=closed --porcelain)
  [ -n "$I" ] || { echo "RESULTADO: no se pudo crear la pagina y no se cambio nada"; exit; }
  wp option update eucken_retenciones_pagina "$I" >/dev/null; NUEVA=1
fi
mkdir -p "$C" "$(dirname "$P")" && cp "$T/n/pagina.html" "$C/" && cp "$T/n/eucken-retenciones.php" "$P" && chmod 755 "$C" "$(dirname "$P")" && chmod 644 "$C/pagina.html" "$P"
limpia; sleep 2
L=$(wp post list --post_type=page --include="$I" --field=url | head -1); L=${L#*://}; L=$U/${L#*/}
c=$(baja "$L" p.html); f=$(grep -oE 'class="f"><div class="c">[0-9]' "$T/p.html" | wc -l); d=$(baja "$U/calculadoras/retenciones/" d.html); fd=$(grep -c '<input' "$T/d.html"); h=$(baja "$U/" h.html)
echo "pagina: $L | HTTP $c | codigos: $f de 138"
echo "calculadora de retenciones: HTTP $antes antes, $d ahora | casillas: $fa antes, $fd ahora | inicio: HTTP $h"
if [ "$c" = 200 ] && [ "$f" = 138 ] && grep -q '</html>' "$T/p.html" && [ "$d" = "$antes" ] && [ "$fd" = "$fa" ] && [ "$h" = 200 ]; then
  baja "$U/calculadoras/" i.html >/dev/null
  echo "enlace desde la calculadora de retenciones: $(grep -q 'eucken-ret-enlace' "$T/d.html" && echo SI || echo NO) | desde la lista de calculadoras: $(grep -q 'eucken-ret-enlace' "$T/i.html" && echo SI || echo NO)"
  echo "encabezado y pie del sitio: $(grep -qi '<header' "$T/p.html" && grep -qi '<footer' "$T/p.html" && echo SI || echo REVISAR) | descripciones para Google: $(grep -oi 'name="description"' "$T/p.html" | wc -l) | bloqueada para Google: $(grep -qi 'name=.robots.[^>]*noindex' "$T/p.html" && echo SI || echo NO)"
  echo "RESULTADO: TODO BIEN"
elif [ -n "$NUEVA" ]; then sacar; echo "RESULTADO: la revision fallo; se quito todo y el sitio quedo como antes"
else rm -rf "$C"; cp -r "$R/pagina-anterior" "$C" 2>/dev/null; cp "$R/eucken-retenciones.php" "$P" 2>/dev/null || rm -f "$P"; limpia; echo "RESULTADO: la revision fallo; se dejo la version anterior"; fi
echo "Respaldo en $R"
)
