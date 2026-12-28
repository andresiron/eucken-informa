# Uso: bash curso.sh COMMIT CLAVE
(
. ~/.bash_profile >/dev/null 2>&1
W=${W:-~/domains/revistaeucken.com/public_html}
M=$W/capacitacioneseucken
B=${B:-https://raw.githubusercontent.com/andresiron/eucken-informa/$1/curso}
export R=~/respaldos-tesis/$(date +%Y%m%d-%H%M%S)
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
umask 077; mkdir -p "$R"; umask 022; cd "$T" || exit
cat > sumas.txt <<'SUMAS'
d5595120760592ed2ca11d375c96c42fdaaeddb65891605671dca6fd4770cae3  alta-curso.txt
88e51a558963f39c87132e2efad13562cf230dc4615563c58c594a83f9137793  cargar.php
123bfdd2a57aff06cf4df5a03063cb01e67d5764054b7964bf322f41256930e0  conecta.tgz
0a69bd536e1c898233473ca202d2349d17107396183e12d02e3df0f3e191c956  customcert.tgz
ae0c00f0081688c60cb74fc1c81fedf5a1f426a5f857a050146e58d84a58cf3d  delimitador-tema.txt
5c2f7e2018317bc3de9234575debe09739ca5a744fd29088d23fff7e828fe9af  infografia-modulo-1.pdf
1d8c305e4730fbca6a4085f2b0ec464d8abc3acea71f35f5c920dbb81bf96937  infografia-modulo-1.png
e4723aea59e1cdb87fd79d26134421d4857456f1966ab93cd7531e2d347f9143  infografia-modulo-2.pdf
bafc4f5d93c432539f05f71ea2425bc05de702222b66d607a991880f01bbac41  infografia-modulo-2.png
9c02c85207ca3ec9b7f3498c3f233a1103529be5e216cdab41d52b303e8c639c  modulo-0.mp4
a91ff0ae4d31a608e015886baca659697fc5f27e5b25423d9466ae21e9ebd9c6  modulo-0.vtt
de6719a405458280eb63c058e11c66cf59eecbc67de736f401936748cd9aa2fa  modulo-1.mp4
646560fa7f13657b9ebc836ab5382ed84c8132ac266f58dca641bdbacb1ac67e  modulo-1.vtt
b7207e96daa03bfcde2a702bd8a40548a33d86bc3caef60a4c3e9eb8e8500878  modulo-2.mp4
3c221489a42358081cb2b4d098438059cea39067765988c0beda3959d4388de9  modulo-2.vtt
05241bd233a8912326c7cd084882ae4fc4927602ebb4a4ee568cbc404684963c  paquete-1.enc
7326804c28eccdc2aec761d0ea16955774edacb39acf00127e55679aa300112f  paquete-2.enc
3ef70a5bfada3de21067eb282c016b134686f8939bade079278318fc5cb46cb5  plantilla-articulo-eucken.docx
887bd935367158dcc9b035fafb7265a59377ceee724c4be0601a340904007b4c  portada.php
1c0d4672687425b1d049fd8c80f3349f4bdb3c337638f408f4befff807a72efe  portada2.php
3ed1cbce94ba2433c8fbadad701ca4eb12bf6c1df747f016ed8a352bf3e9995d  portada3.php
861912c4e6948887d65465859ea51df701badce029fa5646e7d64e28b3976bdf  referencias-apa.txt
6b51485c2f5abe1e42a7bd0d664eabd078bd3126417f299d60e372511783ad01  revisor-resumen.txt
SUMAS
echo "=== DESCARGA (puede tardar unos minutos)"
for f in $(awk '{print $2}' sumas.txt); do curl -fsSL --retry 2 --max-time 600 -o "$f" "$B/$f" || { echo "No se pudo descargar $f: no se instalo nada"; exit; }; done
sha256sum -c --quiet sumas.txt || { echo "Un archivo no coincide: no se instalo nada"; exit; }
for p in paquete-*.enc; do openssl enc -d -aes-256-cbc -pbkdf2 -pass "pass:$2" -in "$p" 2>/dev/null | tar xf - 2>/dev/null; done
[ -s contenido.json ] && [ -s modulo-10.mp4 ] && [ -s ajustes.php ] || { echo "Clave incorrecta: no se instalo nada"; exit; }
echo "$(wc -l < sumas.txt) archivos correctos"
[ -f "$M/config.php" ] && [ -d "$M/public/mod" ] || { echo "No se encontro Moodle en $M: no se instalo nada"; exit; }

echo "=== RESPALDO DEL CAMPUS"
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

echo "=== COMPLEMENTO DEL CERTIFICADO"
C=$M/public/mod/customcert
if [ -d "$C" ]; then echo "Ya estaba instalado"
else
  tar xzf customcert.tgz && mv moodle-mod_customcert-* "$C" && find "$C" -type d -exec chmod 755 {} + && find "$C" -type f -exec chmod 644 {} +
  if php -d max_input_vars=5000 -d memory_limit=512M "$M/admin/cli/upgrade.php" --non-interactive > upg.log 2>&1; then echo "Instalado"
  else echo "Fallo la instalacion; se retira el complemento:"; grep -v '^$' upg.log | tail -n 12; mv "$C" "$R/customcert"; php "$M/admin/cli/purge_caches.php" >/dev/null 2>&1; exit; fi
fi

echo "=== HERRAMIENTAS"
cd "$W/euckentesis" || exit
cp sitemap.xml "$R"/
for p in delimitador-tema referencias-apa revisor-resumen; do
  D=herramientas/$p.php; rm -f "$T/viejo.php"; [ -f "$D" ] && cp "$D" "$R"/ && cp "$D" "$T/viejo.php"
  cp "$T/$p.txt" "$D"
  if php -l "$D" >/dev/null 2>&1; then
    u=https://euckentesis.revistaeucken.com/$D
    grep -qF "$u" sitemap.xml || sed -i "s#</urlset>#<url><loc>$u</loc><lastmod>$(date +%F)</lastmod></url>\n</urlset>#" sitemap.xml
    sleep 3
    h=$(curl -sL -A "Mozilla/5.0" --max-time 30 -w '\nHTTP %{http_code}' "$u?v=$(date +%s)")
    echo "$p: $(tail -n 1 <<<"$h") | $(grep -o '<h1>[^<]*' <<<"$h") | completa: $(grep -c '</html>' <<<"$h")"
  else if [ -f "$T/viejo.php" ]; then cp "$T/viejo.php" "$D"; else rm -f "$D"; fi; echo "$p: error de sintaxis, no se instalo"; fi
done
for q in portada portada2 portada3; do wp eval-file "$T/$q.php" 2>&1 | grep -i 'tarjeta\|sin cambios'; done
export WA=$(php -r 'ob_start(); @include $argv[1]; ob_end_clean(); echo defined("WHATSAPP_NUMBER") ? WHATSAPP_NUMBER : "";' config.php 2>/dev/null)
echo "WhatsApp para inscripciones: $([ -n "$WA" ] && echo encontrado || echo 'no encontrado')"

echo "=== CURSO EN MOODLE"
php -d memory_limit=512M "$T/cargar.php" "$M" "$T" 2>&1 | grep -v '^PHP \|^  \|^$' | tail -n 30
php "$M/admin/cli/purge_caches.php" >/dev/null 2>&1

sed "s#@@MOODLE@@#$M#" "$T/alta-curso.txt" > ~/alta-curso.php && chmod 600 ~/alta-curso.php && php -l ~/alta-curso.php >/dev/null && echo "Comando para admitir estudiantes: listo"

echo "=== TAREAS AUTOMATICAS"
L="*/5 * * * * $PHP $M/admin/cli/cron.php --keep-alive=0 >/dev/null 2>&1"
if crontab -l 2>/dev/null | grep -qF "$M/admin/cli/cron.php"; then echo "Ya estaban programadas"
elif command -v crontab >/dev/null && { crontab -l 2>/dev/null; echo "$L"; } | crontab - 2>/dev/null && crontab -l 2>/dev/null | grep -qF "$M/admin/cli/cron.php"; then echo "Programadas cada 5 minutos"
else echo "FALTA UN PASO: el hosting no deja programarlas desde aqui. Comando para hPanel, cada 5 minutos:"; echo "$PHP $M/admin/cli/cron.php --keep-alive=0"; fi
timeout 240 $PHP -d memory_limit=512M "$M/admin/cli/cron.php" --keep-alive=0 > "$T/cron.log" 2>&1; k=$?
echo "Prueba: codigo $k | tareas con error: $(grep -ciE 'task failed' "$T/cron.log")"
echo "campus: $(curl -sL -o /dev/null -A 'Mozilla/5.0' --max-time 30 -w '%{http_code}' https://capacitacioneseucken.revistaeucken.com/)"
echo "Respaldo en $R"
)
