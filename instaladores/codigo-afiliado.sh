# Casilla del codigo de afiliado en el pago del curso y orden en la carpeta de Partners. Uso: bash codigo-afiliado.sh COMMIT
(
. ~/.bash_profile >/dev/null 2>&1
W=${W:-~/domains/revistaeucken.com/public_html}; M=$W/capacitacioneseucken; Q=$W/partners
B=${B:-https://raw.githubusercontent.com/andresiron/eucken-informa/$1/curso}
U=${U:-https://capacitacioneseucken.revistaeucken.com}; V=${V:-https://partners.revistaeucken.com}
R=~/respaldos-tesis/$(date +%Y%m%d-%H%M%S)-codigo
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
curl -fsSL --max-time 120 -o c.tgz "$B/codigo-afiliado.tgz" && echo "2cd895bf7c4119e8b50934bb3296644b1329edecfd3e1add4745022a26006a96  c.tgz" | sha256sum -c --quiet && tar xzf c.tgz || { echo "La descarga no coincide: no se cambio nada"; exit; }
D=$M/public/local/euckencurso
[ -f "$D/version.php" ] || { echo "No se encontro el pago del curso: no se cambio nada"; exit; }
v=$(cd "$D" && find . -type f | LC_ALL=C sort | xargs sha256sum | sha256sum | cut -c1-64)
case $v in 2c8418f24ab18d15d3862eb15cf3e872f524215e74c892132e577bcc0386f2d6|48fb3624a7e81c68c4c19eeb0eac4326f487f2b944e7582fd146e91ce9afe968) ;; *) echo "El pago instalado no es la version esperada ($v): no se cambio nada"; exit;; esac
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

echo "=== CASILLA EN EL PAGO"
cp -rp "$D" "$R/euckencurso"
cp -r euckencurso/. "$D/" && find "$D" -type d -exec chmod 755 {} + && find "$D" -type f -exec chmod 644 {} +
if ! php -d max_input_vars=5000 -d memory_limit=512M "$M/admin/cli/upgrade.php" --non-interactive > upg.log 2>&1 && ! grep -qi 'no upgrade needed\|no es necesari\|no se necesita\|no requiere' upg.log; then
  echo "ERROR en el campus, se deja como estaba:"; grep -v '^$' upg.log | tail -n 8; rm -rf "$D"; cp -rp "$R/euckencurso" "$D"; php "$M/admin/cli/purge_caches.php" >/dev/null 2>&1; exit
fi
php "$M/admin/cli/purge_caches.php" >/dev/null 2>&1; sleep 3
c=$(curl -sL -A "Mozilla/5.0" --max-time 60 -o f.html -w '%{http_code}' "$U/local/euckencurso/inscripcion.php?ref=PRUEBA")
echo "formulario: HTTP $c | casilla: $(grep -c 'id="codigo"' f.html) | precio: $(grep -c '\$40' f.html)"
echo "campus: HTTP $(curl -sL -A "Mozilla/5.0" --max-time 60 -o /dev/null -w '%{http_code}' "$U/login/index.php")"
echo "un codigo inventado responde: HTTP $(curl -s -A "Mozilla/5.0" --max-time 40 -o /dev/null -w '%{http_code}' "$V/?page=refer&ref=NOEXISTE999") (debe ser 404)"
echo "=== COPIAS VIEJAS DE PARTNERS"
mkdir -p "$R/partners-copias"; n=0
for f in "$Q"/index.php.ba* "$Q"/index_v1_0_backup.php "$Q"/.htaccess_backup "$Q"/assets/*_backup.css; do [ -f "$f" ] && mv "$f" "$R/partners-copias/" && n=$((n + 1)); done
echo "copias movidas a sus respaldos: $n | quedan: $(find "$Q" -type f \( -name '*backup*' -o -name '*.bak*' \) | wc -l)"
echo "Partners: HTTP $(curl -sL -A "Mozilla/5.0" --max-time 40 -o p.html -w '%{http_code}' "$V/") | portada nueva: $(grep -c 'id="calcula"' p.html)"
echo "Respaldo en $R"
)
