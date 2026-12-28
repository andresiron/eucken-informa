# Conecta los certificados del curso con el validador de la revista. Uso: bash conecta.sh COMMIT
(
. ~/.bash_profile >/dev/null 2>&1
W=${W:-~/domains/revistaeucken.com/public_html}
M=$W/capacitacioneseucken; O=$W/indes; C=$M/public/mod/customcert
B=${B:-https://raw.githubusercontent.com/andresiron/eucken-informa/$1/curso}
U=${U:-https://revistaeucken.com/indes/verificar-certificado.php}
R=~/respaldos-tesis/$(date +%Y%m%d-%H%M%S)-certificados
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
echo "=== CONEXION DE CERTIFICADOS"
curl -fsSL --max-time 120 -o conecta.tgz "$B/conecta.tgz" && echo "123bfdd2a57aff06cf4df5a03063cb01e67d5764054b7964bf322f41256930e0  conecta.tgz" | sha256sum -c --quiet && tar xzf conecta.tgz || { echo "La descarga no coincide: no se cambio nada"; exit; }
[ -d "$C/element" ] && [ -f "$O/verificar-certificado.php" ] || { echo "No se encontro el campus o la pagina de la revista: no se cambio nada"; exit; }

# 1. Pagina de la revista
cp -p "$O/verificar-certificado.php" "$R/"; [ -f "$O/verificar-curso.php" ] && cp -p "$O/verificar-curso.php" "$R/"
volver() { cp -p "$R/verificar-certificado.php" "$O/"; if [ -f "$R/verificar-curso.php" ]; then cp -p "$R/verificar-curso.php" "$O/"; else rm -f "$O/verificar-curso.php"; fi; echo "Se dejo la pagina de la revista como estaba"; }
pedir() { curl -s -A "Mozilla/5.0" --max-time 40 -o "$T/r.html" -w '%{http_code}' "$@"; }
a=$(pedir "$U")
cp verificar-curso.php "$O/" && chmod 644 "$O/verificar-curso.php"
php -l "$O/verificar-curso.php" >/dev/null 2>&1 && php parche.php "$O/verificar-certificado.php" && php -l "$O/verificar-certificado.php" >/dev/null 2>&1 || { volver; exit; }
for i in 1 2 3 4 5 6; do sleep 8; b=$(pedir "$U"); f=$(grep -c 'Código del curso o token' r.html); [ "$f" = 1 ] && break; done
z=$(pedir "$U?token=$(printf 'a%.0s' $(seq 64))"); y=$(grep -c 'Certificado no encontrado' r.html)
x=$(pedir "$U?codigo=EUC-CUR-2026-PRUEBA0000"); w=$(grep -c 'no corresponde a un certificado de curso' r.html)
echo "Pagina: antes $a, ahora $b | acepta codigo de curso: $f | token de revista inexistente: $z ($y) | codigo de curso inexistente: $x ($w)"
[ "$a" = "$b" ] && [ "$f" = 1 ] && [ "$y" = 1 ] && [ "$x" = 404 ] && [ "$w" = 1 ] || { volver; exit; }

# 2. Certificado del campus
mkdir -p "$C/element/euckencurso" && cp -r euckencurso/. "$C/element/euckencurso/" && find "$C/element/euckencurso" -type d -exec chmod 755 {} + && find "$C/element/euckencurso" -type f -exec chmod 644 {} +
if php -d max_input_vars=5000 -d memory_limit=512M "$M/admin/cli/upgrade.php" --non-interactive > upg.log 2>&1 || grep -qi 'no upgrade needed\|No es necesario\|no se necesita' upg.log; then php elementos.php "$M" 2>&1 | grep -v '^PHP '
else echo "ERROR en el campus:"; grep -v '^$' upg.log | tail -n 8; mv "$C/element/euckencurso" "$R/"; fi
php "$M/admin/cli/purge_caches.php" >/dev/null 2>&1

echo "=== TAREAS AUTOMATICAS"
cat > u.php <<'PHP'
<?php define('CLI_SCRIPT', true); require $argv[1] . '/config.php'; $t = (int)$DB->get_field_sql('SELECT MAX(lastruntime) FROM {task_scheduled}');
echo $t ? 'Ultima ejecucion: hace ' . round((time() - $t) / 60) . " min\n" : "Nunca se han ejecutado\n";
PHP
php u.php "$M" 2>/dev/null
echo "Respaldo en $R"
)
