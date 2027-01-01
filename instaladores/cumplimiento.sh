# Crea el taller para oficiales de cumplimiento, oculto, o agrega lo que falte. Uso: bash cumplimiento.sh COMMIT CLAVE
(
. ~/.bash_profile >/dev/null 2>&1
W=${W:-~/domains/revistaeucken.com/public_html}; M=$W/capacitacioneseucken
B=${B:-https://raw.githubusercontent.com/andresiron/eucken-informa/$1/curso}
R=~/respaldos-tesis/$(date +%Y%m%d-%H%M%S)-cumplimiento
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
echo "=== DESCARGA"
echo "efdab0ea9579a54b15ad73de9d516250c0399ac16c098edc2b8483c75fb942f7  p.enc" > suma.txt; mkdir d
curl -fsSL --retry 3 --max-time 900 -o p.enc "$B/cumplimiento-1.enc" && sha256sum -c --quiet suma.txt || { echo "RESULTADO: la descarga no coincide y no se cambio nada"; exit; }
openssl enc -d -aes-256-cbc -pbkdf2 -pass "pass:$2" -in p.enc 2>/dev/null | tar xzf - -C d 2>/dev/null
[ -s d/contenido.json ] && [ -s d/cargar.php ] && [ -f "$M/config.php" ] || { echo "RESULTADO: clave incorrecta o campus no encontrado; no se cambio nada"; exit; }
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

echo "=== CURSO"
php -d memory_limit=512M d/cargar.php "$M" "$T/d" 2>&1 | grep -v '^PHP \|^$' > sal.txt; cat sal.txt
php "$M/admin/cli/purge_caches.php" >/dev/null 2>&1
if grep -q '^CURSO CREADO\|^CURSO ACTUALIZADO' sal.txt && ! grep -q '^ERROR' sal.txt; then echo "RESULTADO: TODO BIEN. El curso esta oculto: solo lo ve usted"; else echo "RESULTADO: no se pudo crear. Pegue esto en Claude"; fi
echo "Respaldo en $R"
)
