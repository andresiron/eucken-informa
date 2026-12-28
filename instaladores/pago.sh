# Instala la inscripcion con PayPhone en el campus. Uso: bash pago.sh COMMIT
(
. ~/.bash_profile >/dev/null 2>&1
W=${W:-~/domains/revistaeucken.com/public_html}; M=$W/capacitacioneseucken; E=$W/euckentesis
B=${B:-https://raw.githubusercontent.com/andresiron/eucken-informa/$1/curso}
U=${U:-https://capacitacioneseucken.revistaeucken.com}; V=${V:-https://euckentesis.revistaeucken.com}
R=~/respaldos-tesis/$(date +%Y%m%d-%H%M%S)-pago
T=$(mktemp -d ~/curso-tmp.XXXXXX) || exit
trap 'rm -rf "$T"; echo "=== FIN"' EXIT
# PHP de la terminal con las extensiones que exige Moodle
sirve() { "$@" -r 'exit(PHP_VERSION_ID >= 80200 && extension_loaded("sodium") && extension_loaded("mysqli") && extension_loaded("intl") && extension_loaded("zip") && extension_loaded("gd") ? 0 : 1);' >/dev/null 2>&1; }
P0=$(command -v php); VP=$("$P0" -r 'echo PHP_MAJOR_VERSION, PHP_MINOR_VERSION;' 2>/dev/null); PHP=
for b in "$P0" /opt/alt/php$VP/usr/bin/php /opt/alt/php8[2-4]/usr/bin/php; do
  [ -x "$b" ] || continue
  so=$(ls "$("$b" -r 'echo ini_get("extension_dir");' 2>/dev/null)/sodium.so" 2>/dev/null)
  if sirve "$b"; then PHP=$b
  elif sirve "$b" -d extension=sodium; then PHP="$b -d extension=sodium"
  elif [ -n "$so" ] && sirve "$b" -d "extension=$so"; then PHP="$b -d extension=$so"; fi
  [ -n "$PHP" ] && break
done
if [ -z "$PHP" ]; then
  echo "=== FALTA LA EXTENSION SODIUM: no se instalo nada"; echo "PHP de la terminal: $P0 $VP"; ls -d /opt/alt/php8*/usr/bin/php 2>/dev/null
  find /opt/alt /usr/lib64 /usr/local/lib -name 'sodium*.so' 2>/dev/null | head; php -m 2>/dev/null | tr '\n' ' '; echo; exit
fi
echo "PHP: $PHP"
php() { command $PHP "$@"; }
umask 077; mkdir -p "$R"; umask 022; cd "$T" || exit
curl -fsSL --max-time 300 -o pago.tgz "$B/pago.tgz" && echo "c191e31ccb02abb6e32bdb9638dce41916a4dcc1e562d4e5152d96ea333c66ed  pago.tgz" | sha256sum -c --quiet && tar xzf pago.tgz || { echo "La descarga no coincide: no se cambio nada"; exit; }
[ -d "$M/public/local" ] && [ -f "$E/cursos/redaccion-articulos-cientificos.php" ] || { echo "No se encontro el campus o la pagina de venta: no se cambio nada"; exit; }
echo "=== RESPALDO"
cat > cred.php <<'PHP'
<?php define('CLI_SCRIPT', true); define('ABORT_AFTER_CONFIG', true); require $argv[1];
$q = fn($v) => '"' . addcslashes($v, '"\\') . '"';
umask(077);
$o = $CFG->dboptions ?? [];
file_put_contents('my.cnf', "[client]\nhost=" . $q($CFG->dbhost) . "\nuser=" . $q($CFG->dbuser) . "\npassword=" . $q($CFG->dbpass) . "\n" . (!empty($o['dbport']) ? 'port=' . (int)$o['dbport'] . "\n" : ''));
echo $CFG->dbname;
PHP
N=$(php cred.php "$M/config.php" 2>/dev/null)
DUMP=$(command -v mysqldump || command -v mariadb-dump)
( umask 077; set -o pipefail; "$DUMP" --defaults-extra-file=my.cnf --no-tablespaces --single-transaction --quick "$N" 2> dump.err | gzip > "$R/moodle.sql.gz" ) && gzip -t "$R/moodle.sql.gz" && [ "$(zcat "$R/moodle.sql.gz" | tail -n 1 | grep -c 'Dump completed')" = 1 ] || { rm -f my.cnf; echo "No se pudo respaldar la base de datos: no se instalo nada"; head -n 3 dump.err; exit; }
rm -f my.cnf
echo "Base de datos respaldada: $(du -h "$R/moodle.sql.gz" | cut -f1)"

echo "=== INSCRIPCION Y PAGOS"
D=$M/public/local/euckencurso; nuevo=1
[ -d "$D" ] && { nuevo=0; cp -r "$D" "$R/"; }
mkdir -p "$D" && cp -r euckencurso/. "$D/" && find "$D" -type d -exec chmod 755 {} + && find "$D" -type f -exec chmod 644 {} +
if ! php -d max_input_vars=5000 -d memory_limit=512M "$M/admin/cli/upgrade.php" --non-interactive > upg.log 2>&1 && ! grep -qi 'no upgrade needed\|no es necesari\|no se necesita\|no requiere' upg.log; then
  echo "ERROR en el campus:"; grep -v '^$' upg.log | tail -n 8; rm -rf "$D"; [ $nuevo = 0 ] && cp -r "$R/euckencurso" "$D"; php "$M/admin/cli/purge_caches.php" >/dev/null 2>&1; exit
fi
w=$(cd "$E" && php -r 'ob_start(); @include $argv[1]; ob_end_clean(); echo defined("WHATSAPP_NUMBER") ? preg_replace("/[^0-9]/", "", WHATSAPP_NUMBER) : "";' config.php 2>/dev/null)
cfg() { php "$M/admin/cli/cfg.php" --component=local_euckencurso --name="$1" "${@:2}" 2>/dev/null; }
[ -n "$w" ] && cfg whatsapp --set="$w"
php "$M/admin/cli/purge_caches.php" >/dev/null 2>&1
c=$(curl -sL -A "Mozilla/5.0" --max-time 40 -o f.html -w '%{http_code}' "$U/local/euckencurso/inscripcion.php")
echo "formulario: HTTP $c | precio: $(grep -c '\$40' f.html) | WhatsApp: $(grep -c "wa.me/$w" f.html) | estado del pago: $(cfg estado | tail -n 1)"
echo "regreso de PayPhone: HTTP $(curl -s -A "Mozilla/5.0" --max-time 40 -o /dev/null -w '%{http_code}' "$U/local/euckencurso/respuesta.php")"
echo "panel sin sesion: HTTP $(curl -s -A "Mozilla/5.0" --max-time 40 -o /dev/null -w '%{http_code}' "$U/local/euckencurso/pedidos.php") (debe ser 303)"
echo "=== PAGINA DE VENTA"
G=redaccion-articulos-cientificos.php; cp "$E/cursos/$G" "$R/"
cp redaccion-articulos-cientificos.txt "$E/cursos/$G"; cp pago.txt "$E/cursos/pago.php"; chmod 644 "$E/cursos/$G" "$E/cursos/pago.php"; sleep 3
c=$(curl -sL -A "Mozilla/5.0" --max-time 40 -o v.html -w '%{http_code}' "$V/cursos/$G?v=$(date +%s)")
echo "pagina: HTTP $c | completa: $(grep -c '</html>' v.html) | boton: $(grep -oE 'Pagar e inscribirme|Inscribirme por WhatsApp' v.html | head -n 1)"
[ "$c" = 200 ] && grep -q '</html>' v.html || { cp "$R/$G" "$E/cursos/$G"; rm -f "$E/cursos/pago.php"; echo "Se dejo la pagina de venta como estaba"; }
n=$(php "$M/admin/cli/cfg.php" --component=tool_task --name=lastcronstart 2>/dev/null | tail -n 1)
echo "tareas automaticas: ultima ejecucion hace $(( ($(date +%s) - ${n:-0}) / 60 )) minutos"
echo "Respaldo en $R"
)
