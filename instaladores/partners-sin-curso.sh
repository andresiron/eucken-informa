# Quita el curso de Eucken Partners: portada, condiciones y casilla del pago. Uso: bash partners-sin-curso.sh COMMIT
(
. ~/.bash_profile >/dev/null 2>&1
W=${W:-~/domains/revistaeucken.com/public_html}; M=$W/capacitacioneseucken; Q=$W/partners
B=${B:-https://raw.githubusercontent.com/andresiron/eucken-informa/$1/curso}
U=${U:-https://capacitacioneseucken.revistaeucken.com}; V=${V:-https://partners.revistaeucken.com}
R=~/respaldos-tesis/$(date +%Y%m%d-%H%M%S)-sincurso
T=$(mktemp -d ~/curso-tmp.XXXXXX) || exit
trap 'rm -rf "$T"; echo "=== FIN"' EXIT
umask 077; mkdir -p "$R"; umask 022; cd "$T" || exit
curl -fsSL --max-time 60 -o partners.sh "${BI:-https://raw.githubusercontent.com/andresiron/eucken-informa/$1/instaladores}/partners.sh" && echo "976940e6feb695166a33e677f9776c5d055091e44ec8bae86cf6fb9c4af6bd39  partners.sh" | sha256sum -c --quiet || { echo "La descarga no coincide: no se cambio nada"; exit; }
bash partners.sh "$1" poner || exit
echo "la portada menciona el curso: $(curl -sL -A Mozilla/5.0 --max-time 40 "$V/?v=$RANDOM" | grep -c 'Curso de art') (debe ser 0)"
echo "=== COPIAS VIEJAS DE PARTNERS"
mkdir -p "$R/partners-copias"; n=0
for f in "$Q"/index.php.ba* "$Q"/index_v1_0_backup.php "$Q"/.htaccess_backup "$Q"/assets/*_backup.css; do [ -f "$f" ] && mv "$f" "$R/partners-copias/" && n=$((n + 1)); done
echo "copias movidas a sus respaldos: $n | quedan: $(find "$Q" -type f \( -name '*backup*' -o -name '*.bak*' \) | wc -l)"
echo "=== PAGO DEL CURSO"
D=$M/public/local/euckencurso
[ -f "$D/version.php" ] || { echo "No se encontro el pago del curso: la casilla no se toco"; exit; }
v=$(cd "$D" && find . -type f | LC_ALL=C sort | xargs sha256sum | sha256sum | cut -c1-64)
if [ "$v" = 2c8418f24ab18d15d3862eb15cf3e872f524215e74c892132e577bcc0386f2d6 ] || [ "$v" = 3bb15746057d084da9ea57546b4e286362d6d0ab0bea017285cc5c4431762206 ]; then echo "la casilla no esta instalada: el pago del curso queda como siempre"; echo "Respaldo en $R"; echo "RESULTADO: TODO BIEN"; exit; fi
[ "$v" = 48fb3624a7e81c68c4c19eeb0eac4326f487f2b944e7582fd146e91ce9afe968 ] || { echo "El pago instalado no es la version esperada ($v): la casilla no se toco"; exit; }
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
  echo "=== FALTA LA EXTENSION SODIUM: la casilla no se toco"; echo "PHP de la terminal: $P0 $VP"; ls -d /opt/alt/php8*/usr/bin/php 2>/dev/null
  find /opt/alt /usr/lib64 /usr/local/lib -name 'sodium*.so' 2>/dev/null | head; php -m 2>/dev/null | tr '\n' ' '; echo; exit
fi
echo "PHP: $PHP"
php() { command $PHP "$@"; }
curl -fsSL --max-time 120 -o c.tgz "$B/pago-sin-codigo.tgz" && echo "be00fdefb8d30ed96b721084e78a4b61f93b86f3011e3604e0b0be08b5fb0e29  c.tgz" | sha256sum -c --quiet && tar xzf c.tgz || { echo "La descarga no coincide: la casilla no se toco"; exit; }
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
( umask 077; set -o pipefail; "$DUMP" --defaults-extra-file=my.cnf --no-tablespaces --single-transaction --quick "$N" 2> dump.err | gzip > "$R/moodle.sql.gz" ) && gzip -t "$R/moodle.sql.gz" && [ "$(zcat "$R/moodle.sql.gz" | tail -n 1 | grep -c 'Dump completed')" = 1 ] || { rm -f my.cnf; echo "No se pudo respaldar la base de datos: la casilla no se toco"; head -n 3 dump.err; exit; }
rm -f my.cnf
echo "Base de datos respaldada: $(du -h "$R/moodle.sql.gz" | cut -f1)"

echo "=== QUITANDO LA CASILLA"
cp -rp "$D" "$R/euckencurso"
cp -r euckencurso/. "$D/" && find "$D" -type d -exec chmod 755 {} + && find "$D" -type f -exec chmod 644 {} +
if ! php -d max_input_vars=5000 -d memory_limit=512M "$M/admin/cli/upgrade.php" --non-interactive > upg.log 2>&1 && ! grep -qi 'no upgrade needed\|no es necesari\|no se necesita\|no requiere' upg.log; then
  echo "ERROR en el campus, se deja como estaba:"; grep -v '^$' upg.log | tail -n 8; rm -rf "$D"; cp -rp "$R/euckencurso" "$D"; php "$M/admin/cli/purge_caches.php" >/dev/null 2>&1; exit
fi
php "$M/admin/cli/purge_caches.php" >/dev/null 2>&1; sleep 3
c=$(curl -sL -A "Mozilla/5.0" --max-time 60 -o f.html -w '%{http_code}' "$U/local/euckencurso/inscripcion.php")
echo "formulario: HTTP $c | casillas de codigo: $(grep -c 'id="codigo"' f.html) | precio: $(grep -c '\$40' f.html)"
echo "campus: HTTP $(curl -sL -A "Mozilla/5.0" --max-time 60 -o /dev/null -w '%{http_code}' "$U/login/index.php")"
echo "Respaldo en $R"
echo "RESULTADO: TODO BIEN"
)
