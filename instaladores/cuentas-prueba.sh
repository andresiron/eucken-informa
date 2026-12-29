# Muestra las cuentas del campus o borra las elegidas. Uso: bash cuentas-prueba.sh lista | borrar ID,ID
(
. ~/.bash_profile >/dev/null 2>&1
W=${W:-~/domains/revistaeucken.com/public_html}; M=$W/capacitacioneseucken
case "$1" in lista) ;; borrar) [[ "$2" =~ ^[0-9]+(,[0-9]+)*$ ]] || { echo "No se indicaron cuentas: no se borro nada"; exit; };; *) exit;; esac
R=~/respaldos-tesis/$(date +%Y%m%d-%H%M%S)-cuentas
T=$(mktemp -d ~/curso-tmp.XXXXXX) || exit
trap 'rm -rf "$T"' EXIT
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
cat > cuentas.php <<'PHPC'
<?php
define('CLI_SCRIPT', true);
[$x, $raiz, $modo] = $argv; $ids = array_filter(array_map('intval', explode(',', $argv[3] ?? '')));
require($raiz . '/config.php');
require_once($CFG->dirroot . '/user/lib.php');
\core\session\manager::set_user(get_admin());
$c = $DB->get_record('course', ['shortname' => 'ART-CIENTIFICO'], '*', MUST_EXIST);
$cx = context_course::instance($c->id);
$doc = array_keys(get_users_by_capability($cx, 'mod/assign:grade', 'u.id'));
$f = fn($t) => $t ? userdate($t, '%d/%m/%Y', 'America/Guayaquil') : 'nunca';
$dolar = fn($p) => '$' . number_format($p->monto / 100, 2);
$info = function ($u) use ($DB, $f, $dolar, $doc) {
    $ped = $DB->get_records('local_euckencurso_pedido', ['userid' => $u->id, 'estado' => 'pagado'], 'id');
    $no = is_siteadmin($u) ? 'ADMINISTRADOR' : (in_array($u->id, $doc) ? 'DOCENTE' : '');
    $e = $DB->count_records_select('assign_submission', "userid = ? AND status = 'submitted'", [$u->id]);
    return [$no, '[' . $u->id . '] ' . fullname($u) . ' | ' . preg_replace('/(?<=..).(?=[^@]*@)/u', '*', $u->email) . ' | creada ' . $f($u->timecreated) . ' | ultimo ingreso ' . $f($u->lastaccess) . ' | entregas ' . $e . ($ped ? ' | pagos ' . implode(', ', array_map($dolar, $ped)) : '')];
};
if ($modo === 'lista') {
    $k = 0;
    foreach ($DB->get_records_select('user', "deleted = 0 AND username <> 'guest'", null, 'id') as $u) { [$no, $l] = $info($u); if ($no) echo "PROTEGIDA ($no): $l\n"; else { echo "$l\n"; $k++; } }
    echo "CUENTAS QUE SE PUEDEN BORRAR: $k\n";
    exit;
}
foreach ($ids as $id) {
    $u = $DB->get_record('user', ['id' => $id, 'deleted' => 0]);
    if (!$u || $u->username === 'guest') { echo "[$id] no existe: no se hizo nada\n"; continue; }
    [$no, $l] = $info($u); $n = fullname($u);
    if ($no) { echo "[$id] $n esta protegida ($no): no se borro\n"; continue; }
    $q = $DB->count_records('customcert_issues', ['userid' => $id]);
    if (delete_user($u)) { $DB->delete_records('customcert_issues', ['userid' => $id]); echo "[$id] $n: borrada", $q ? " (tambien $q certificado de prueba)" : '', "\n"; } else echo "[$id] $n: no se pudo borrar\n";
}
echo 'Cuentas que quedan en el curso: ', count_enrolled_users($cx), "\n";
PHPC
if [ "$1" = lista ]; then echo "=== CUENTAS DEL CAMPUS"; php cuentas.php "$M" lista 2>/dev/null; exit; fi
umask 077; mkdir -p "$R"; umask 022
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

echo "=== BORRADO"
php cuentas.php "$M" borrar "$2" 2>&1 | grep -v '^PHP '
echo "Respaldo en $R"
echo "=== FIN"
)
