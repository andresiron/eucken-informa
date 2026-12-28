# Instala la pagina de venta del curso. Uso: bash venta.sh COMMIT
(
. ~/.bash_profile >/dev/null 2>&1
W=${W:-~/domains/revistaeucken.com/public_html}; M=$W/capacitacioneseucken; E=$W/euckentesis
B=${B:-https://raw.githubusercontent.com/andresiron/eucken-informa/$1/curso}
U=${U:-https://euckentesis.revistaeucken.com}
export R=~/respaldos-tesis/$(date +%Y%m%d-%H%M%S)-venta
T=$(mktemp -d ~/curso-tmp.XXXXXX) || exit
trap 'rm -rf "$T"; echo "=== FIN"' EXIT
# PHP de la terminal con las extensiones que exige Moodle
sirve() { "$@" -r 'exit(PHP_VERSION_ID >= 80200 && extension_loaded("sodium") && extension_loaded("mysqli") && extension_loaded("intl") && extension_loaded("zip") && extension_loaded("gd") ? 0 : 1);' >/dev/null 2>&1; }
P0=$(command -v php); V=$("$P0" -r 'echo PHP_MAJOR_VERSION, PHP_MINOR_VERSION;' 2>/dev/null); PHP=
for b in "$P0" /opt/alt/php$V/usr/bin/php /opt/alt/php8[2-4]/usr/bin/php; do
  [ -x "$b" ] || continue
  so=$(ls "$("$b" -r 'echo ini_get("extension_dir");' 2>/dev/null)/sodium.so" 2>/dev/null)
  if sirve "$b"; then PHP=$b
  elif sirve "$b" -d extension=sodium; then PHP="$b -d extension=sodium"
  elif [ -n "$so" ] && sirve "$b" -d "extension=$so"; then PHP="$b -d extension=$so"; fi
  [ -n "$PHP" ] && break
done
if [ -z "$PHP" ]; then
  echo "=== FALTA LA EXTENSION SODIUM: no se instalo nada"; echo "PHP de la terminal: $P0 $V"; ls -d /opt/alt/php8*/usr/bin/php 2>/dev/null
  find /opt/alt /usr/lib64 /usr/local/lib -name 'sodium*.so' 2>/dev/null | head; php -m 2>/dev/null | tr '\n' ' '; echo; exit
fi
echo "PHP: $PHP"
php() { command $PHP "$@"; }
mkdir -p "$R"; cd "$T" || exit
curl -fsSL --max-time 300 -o venta.tgz "$B/venta.tgz" && echo "d4f75d02d19571a50c6a8f2c8fc632cee0a76682c304f6d8946c834856abd565  venta.tgz" | sha256sum -c --quiet && tar xzf venta.tgz || { echo "La descarga no coincide: no se cambio nada"; exit; }
[ -f "$E/config.php" ] && [ -f "$M/config.php" ] || { echo "No se encontraron los sitios: no se cambio nada"; exit; }
echo "=== PAGINA DE VENTA"
D=cursos/redaccion-articulos-cientificos.php
cp "$E/sitemap.xml" "$R/"; [ -f "$E/$D" ] && cp "$E/$D" "$R/"
mkdir -p "$E/cursos/redaccion-articulos" && cp redaccion-articulos/* "$E/cursos/redaccion-articulos/" && cp redaccion-articulos-cientificos.txt "$E/$D" && { [ -f "$E/cursos/index.php" ] || cp indice.txt "$E/cursos/index.php"; }
chmod 755 "$E/cursos" "$E/cursos/redaccion-articulos"; chmod 644 "$E/$D" "$E/cursos/index.php" "$E"/cursos/redaccion-articulos/*
sleep 3
c=$(curl -sL -A "Mozilla/5.0" --max-time 40 -o p.html -w '%{http_code}' "$U/$D?v=$(date +%s)")
echo "pagina: HTTP $c | completa: $(grep -c '</html>' p.html) | precio: $(grep -c 'IVA incluido' p.html) | WhatsApp: $(grep -oE 'wa.me/[0-9]{9,}' p.html | sort -u | wc -l) | enlace corto: $(curl -sL -A "Mozilla/5.0" --max-time 30 -o /dev/null -w '%{http_code}' "$U/cursos/") | video: $(curl -sI -A "Mozilla/5.0" --max-time 30 -o /dev/null -w '%{http_code}' "$U/cursos/redaccion-articulos/bienvenida.mp4")"
if [ "$c" != 200 ] || ! grep -q '</html>' p.html; then
  if [ -f "$R/redaccion-articulos-cientificos.php" ]; then cp "$R/redaccion-articulos-cientificos.php" "$E/$D"; else rm -f "$E/$D"; fi; echo "La pagina no cargo bien: se retiro y no se cambio nada mas"; exit
fi
grep -qF "$U/$D" "$E/sitemap.xml" || sed -i "s#</urlset>#<url><loc>$U/$D</loc><lastmod>$(date +%F)</lastmod></url>\n</urlset>#" "$E/sitemap.xml"
( cd "$E" && wp eval-file "$T/portada4.php" 2>&1 | grep -i 'tarjeta\|sin cambios' )
echo "=== CAMPUS"
php venta.php "$M" 2>&1 | grep -v '^PHP '
echo "=== TAREAS AUTOMATICAS"
n=$(php "$M/admin/cli/cfg.php" --component=tool_task --name=lastcronstart 2>/dev/null | tail -n 1)
echo "ultima ejecucion: hace $(( ($(date +%s) - ${n:-0}) / 60 )) minutos"
echo "Respaldo en $R"
)
