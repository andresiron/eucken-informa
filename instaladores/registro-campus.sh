# Aviso de cuenta gratis y sin boton de invitado. Uso: bash registro-campus.sh poner | quitar
(
. ~/.bash_profile >/dev/null 2>&1
W=${W:-~/domains/revistaeucken.com/public_html}; M=$W/capacitacioneseucken
case "$1" in poner|quitar) ;; *) echo "Falta decir poner o quitar"; exit;; esac
export R=~/respaldos-tesis/$(date +%Y%m%d-%H%M%S)-registro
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
cat > aviso.html <<'HTMLA'
<!-- EUCKEN-REGISTRO inicio -->
<script>
(function(){
  if(document.body.id!=='page-login-signup')return;
  var f=document.querySelector('#region-main form.mform')||document.querySelector('form.mform');
  if(!f||document.getElementById('eucuenta'))return;
  var d=document.createElement('div');d.id='eucuenta';d.className='alert alert-info';
  d.innerHTML='<strong>Tu cuenta es gratis.</strong> Con ella pruebas los módulos 0 y 1. El curso completo, con las revisiones del docente y el certificado, es de pago. <a href="https://euckentesis.revistaeucken.com/cursos/redaccion-articulos-cientificos.php">Ver el curso y su precio</a><br><br><strong>¿Ya pagaste?</strong> No te registres aquí: tu cuenta se creó con el pago. Busca el correo que te enviamos o <a href="https://wa.me/593969702744?text=Hola%2C%20ya%20pagu%C3%A9%20el%20curso%20y%20necesito%20ayuda%20para%20entrar.">escríbenos por WhatsApp</a>.';
  f.parentNode.insertBefore(d,f);
})();
</script>
<!-- EUCKEN-REGISTRO fin -->
HTMLA
cat > registro.php <<'PHPC'
<?php
define('CLI_SCRIPT', true);
[$x, $raiz, $modo] = $argv; $aqui = getcwd();
require($raiz . '/config.php');
$pon = $modo === 'poner'; $k = 'additionalhtmlfooter'; $antes = (string)get_config('core', $k);
file_put_contents(getenv('R') . '/anterior.json', json_encode([$k => $antes, 'guestloginbutton' => $CFG->guestloginbutton ?? null, 'auth_instructions' => $CFG->auth_instructions ?? null]));
$s = rtrim(preg_replace('~<!-- EUCKEN-REGISTRO inicio -->.*?<!-- EUCKEN-REGISTRO fin -->~s', '', $antes));
if ($pon) $s = ltrim($s . "\n" . trim(file_get_contents("$aqui/aviso.html")));
set_config($k, $s);
set_config('guestloginbutton', $pon ? 0 : 1);
set_config('auth_instructions', $pon ? '<p>Crea una cuenta gratis y prueba los módulos 0 y 1. El curso completo es de pago. <a href="https://euckentesis.revistaeucken.com/cursos/redaccion-articulos-cientificos.php">Ver el curso y su precio</a></p>' : '');
echo 'boton de invitado: ', get_config('core', 'guestloginbutton') ? 'visible' : 'oculto', ' | aviso en el registro: ', strpos((string)get_config('core', $k), 'EUCKEN-REGISTRO inicio') !== false ? 'puesto' : 'quitado', ' | franja de servicios: ', strpos((string)get_config('core', $k), 'EUCKEN-FRANJA inicio') !== false ? 'sigue puesta' : 'NO esta', "\n";
PHPC
echo "=== REGISTRO EN EL CAMPUS"
php registro.php "$M" "$1" 2>&1 | grep -v '^PHP \|^$'
php "$M/admin/cli/purge_caches.php" >/dev/null 2>&1
u=$(php -r 'define("CLI_SCRIPT",true);define("ABORT_AFTER_CONFIG",true);require $argv[1];echo $CFG->wwwroot;' "$M/config.php" 2>/dev/null)
for p in login/index.php login/signup.php; do echo "$p: HTTP $(curl -sL -A "Mozilla/5.0" --max-time 60 -o p.html -w '%{http_code}' "$u/$p") | boton de invitado: $(grep -c 'loginguestbtn' p.html)"; done
echo "Respaldo en $R"
)
