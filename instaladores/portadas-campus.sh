# Pone las portadas de los cursos. Uso: bash portadas-campus.sh COMMIT
(
. ~/.bash_profile >/dev/null 2>&1
W=${W:-~/domains/revistaeucken.com/public_html}; M=$W/capacitacioneseucken
B=${B:-https://raw.githubusercontent.com/andresiron/eucken-informa/$1/curso}
export R=~/respaldos-tesis/$(date +%Y%m%d-%H%M%S)-portadas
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
( umask 077; mkdir -p "$R" ); cd "$T" || exit
cat > sumas.txt <<'SUMAS'
8f248477e0e6454d4a147385db1dcae76f68b3b017112a4fd6e5f8c2bd8ec0b3  portada-articulos.png
1f16e071daafd0cfab3ae41c996e7cbf3191d3b118c01d4e605e23226f70acc0  portada-contabilidad.png
SUMAS
for f in portada-articulos.png portada-contabilidad.png; do curl -fsSL --retry 2 --max-time 120 -o $f "$B/$f"; done
sha256sum -c --quiet sumas.txt 2>/dev/null || { echo "La descarga no coincide: no se cambio nada"; exit; }
cat > portadas.php <<'PHPC'
<?php
define('CLI_SCRIPT', true);
[$x, $raiz] = $argv; $aqui = getcwd();
require($raiz . '/config.php');
require_once($CFG->dirroot . '/course/lib.php');
\core\session\manager::set_user(get_admin());
$fs = get_file_storage();
foreach ([['shortname', 'ART-CIENTIFICO', 'portada-articulos.png'], ['fullname', 'Contabilidad', 'portada-contabilidad.png']] as [$campo, $valor, $img]) {
    $cs = $DB->get_records('course', [$campo => $valor]);
    if (count($cs) !== 1) { echo "$valor: se encontraron ", count($cs), " cursos, no se cambio\n"; continue; }
    $c = reset($cs); $cx = context_course::instance($c->id);
    foreach ($fs->get_area_files($cx->id, 'course', 'overviewfiles', 0, 'id', false) as $f) { $f->copy_content_to(getenv('R') . "/curso{$c->id}-" . clean_filename($f->get_filename())); }
    $fs->delete_area_files($cx->id, 'course', 'overviewfiles', 0);
    $fs->create_file_from_pathname(['contextid' => $cx->id, 'component' => 'course', 'filearea' => 'overviewfiles', 'itemid' => 0, 'filepath' => '/', 'filename' => $img], "$aqui/$img");
    $DB->set_field('course', 'timemodified', time(), ['id' => $c->id]);
    cache::make('core', 'course_image')->delete($c->id); rebuild_course_cache($c->id, true);
    $u = \core_course\external\course_summary_exporter::get_course_image($c);
    $act = $DB->count_records('course_modules', ['course' => $c->id, 'deletioninprogress' => 0]);
    echo $c->fullname, ': ', $u ? 'portada puesta' : 'NO se ve la portada', " | actividades: $act | inscritos: ", count_enrolled_users($cx), ' | ', $c->visible ? 'visible' : 'oculto', "\n";
}
PHPC
echo "=== PORTADAS"
php portadas.php "$M" 2>&1 | grep -v '^PHP \|^$'
php "$M/admin/cli/purge_caches.php" >/dev/null 2>&1
echo "Respaldo en $R"
)
