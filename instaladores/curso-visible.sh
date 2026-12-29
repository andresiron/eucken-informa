# Oculta o muestra el curso Contabilidad. Uso: bash curso-visible.sh ocultar | mostrar
(
. ~/.bash_profile >/dev/null 2>&1
W=${W:-~/domains/revistaeucken.com/public_html}; M=$W/capacitacioneseucken
case "$1" in ocultar|mostrar) ;; *) echo "Falta decir ocultar o mostrar"; exit;; esac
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
php() { command $PHP "$@"; }
cd "$T" || exit
cat > v.php <<'PHPC'
<?php
define('CLI_SCRIPT', true);
[$x, $raiz, $modo] = $argv;
require($raiz . '/config.php');
require_once($CFG->dirroot . '/course/lib.php');
\core\session\manager::set_user(get_admin());
$cs = $DB->get_records('course', ['fullname' => 'Contabilidad']);
if (count($cs) !== 1) { echo 'Se encontraron ', count($cs), " cursos con ese nombre: no se cambio nada\n"; exit; }
$c = reset($cs); course_change_visibility($c->id, $modo === 'mostrar');
foreach ($DB->get_records_select('course', 'id <> ?', [SITEID], 'id') as $k) echo $k->fullname, ': ', $k->visible ? 'visible' : 'OCULTO', "\n";
PHPC
echo "=== CURSOS"
php v.php "$M" "$1" 2>&1 | grep -v '^PHP \|^$'
)
