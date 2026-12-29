# Amplia varios modulos del curso con un solo respaldo. Uso: bash ampliar-modulos.sh COMMIT DESDE HASTA CLAVE
(
. ~/.bash_profile >/dev/null 2>&1
W=${W:-~/domains/revistaeucken.com/public_html}; M=$W/capacitacioneseucken
B=${B:-https://raw.githubusercontent.com/andresiron/eucken-informa/$1/curso}
R=~/respaldos-tesis/$(date +%Y%m%d-%H%M%S)-modulos$2a$3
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
cat > todas.txt <<'SUMAS'
26e26184a2d5445058233f9c8aa6da3dd2aa4f058369a15b7d3d7fbfc78bfeb1  modulo2.enc
e56bf644fc28fcb474d1dda441c8516c5372fc0725dc5eeacdcb5bb5e5b0f5de  modulo3.enc
f92c26614de8fd6f76b08a55304cce96635937b450b9ccaa7c563cf152bce8fc  modulo4.enc
532201285955f052ed99330c0a56aee612b50afcbe27b0e4b35bae80bae1e053  modulo5.enc
a4d5b6e660ed25bd0a91bdfb41176165aa332efd733d09de63e4b5f5f1cd09c9  modulo6.enc
cdae3cf03ca8a49c1a0a229d8a4dbfa47696e42b865410b457b4f0f122af6a29  modulo7.enc
5d19b57ad7d567b2dfaf845a9b842d08cd9f16532c9f25b9d342b21b2af68e29  modulo8.enc
cef381afbc16c0cbd36afed0ae10ca1d79a3e6079cd57e6484ccd72a89c9743d  modulo9.enc
51cc13fe181c582f400754ae892e0b70bcffba7cff6ff01066a75b8c478ff470  modulo10.enc
SUMAS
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

echo "=== CURSO (puede tardar varios minutos)"
ok=0; mal=
for n in $(seq "$2" "$3"); do
  grep " modulo$n[.]" todas.txt > suma.txt || { echo "Modulo $n: no tiene ampliacion"; continue; }
  f=$(awk '{print $2}' suma.txt); d="$T/m$n"; mkdir -p "$d"
  if ! { curl -fsSL --retry 3 --max-time 900 -o "$f" "$B/$f" && sha256sum -c --quiet suma.txt; } 2>/dev/null; then echo "Modulo $n: la descarga no coincide, no se cambio"; mal="$mal $n"; rm -rf "$d" "$f"; continue; fi
  openssl enc -d -aes-256-cbc -pbkdf2 -pass "pass:$4" -in "$f" 2>/dev/null | tar xzf - -C "$d" 2>/dev/null; rm -f "$f"
  [ -s "$d/ampliar.php" ] && [ -s "$d/ampliacion.json" ] || { echo "Clave incorrecta: no se cambio nada mas"; mal="$mal $n"; break; }
  php -d memory_limit=512M "$d/ampliar.php" "$M" "$d" 2>&1 | grep -v '^PHP \|^$\|^CURSO AMPLIADO' > sal.txt; cat sal.txt
  if grep -q '^Certificado: ahora pide' sal.txt; then ok=$((ok + 1)); else mal="$mal $n"; fi
  rm -rf "$d"
done
php "$M/admin/cli/purge_caches.php" >/dev/null 2>&1
n=$(php "$M/admin/cli/cfg.php" --component=tool_task --name=lastcronstart 2>/dev/null | tail -n 1); n=$(( ($(date +%s) - ${n:-0}) / 60 ))
echo "tareas automaticas: ultima ejecucion hace $n minutos $([ $n -gt 15 ] && echo '(FALTA programarlas en hPanel)' || echo '(funcionan)')"
L=$W/euckentesis/cursos/redaccion-articulos-cientificos.php
if [ -z "$mal" ] && [ -f "$L" ]; then
  cp "$L" "$R/"; cp "$L" pag.txt
  sed -i 's#Avanzas con videos cortos, infografías para descargar, lecciones, prácticas y cuestionarios\.#Avanzas con más de 40 videos cortos, un artículo de ejemplo que crece módulo a módulo, 100 ejercicios resueltos y un cuaderno de trabajo en Word para cada módulo.#; s#<li>Los 11 módulos, con videos, infografías y prácticas</li>#<li>Los 11 módulos, con más de 40 videos, infografías y prácticas</li><li>100 ejercicios resueltos y 10 cuadernos de trabajo en Word</li>#' pag.txt
  if [ "$(grep -c 'más de 40 videos' pag.txt)" -ge 2 ] && php -l pag.txt >/dev/null 2>&1; then cat pag.txt > "$L"; echo "pagina de venta: actualizada"; else echo "pagina de venta: sin cambios"; fi
fi
if [ -z "$mal" ]; then echo "TODO LISTO: $ok modulos ampliados"; else echo "ATENCION: quedaron pendientes los modulos:$mal"; fi
echo "Respaldo en $R"
)
