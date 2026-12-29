# Pone en el curso la franja de servicios. Uso: bash franja-campus.sh poner | quitar
(
. ~/.bash_profile >/dev/null 2>&1
W=${W:-~/domains/revistaeucken.com/public_html}; M=$W/capacitacioneseucken
case "$1" in poner|quitar) ;; *) echo "Falta decir poner o quitar"; exit;; esac
export R=~/respaldos-tesis/$(date +%Y%m%d-%H%M%S)-franja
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
cat > franja.html <<'HTMLF'
<!-- EUCKEN-FRANJA inicio -->
<style>
#eub{display:grid;grid-template-columns:1fr 1fr;margin:14px auto 0;border-radius:5px;overflow:hidden}
#eub a{display:flex;align-items:center;gap:9px;height:52px;padding:0 12px;box-sizing:border-box;font-size:15px;font-weight:700;line-height:1.2;text-decoration:none!important}
#eub svg{width:42px;flex:none}#eub span{flex:1;min-width:0}
#eub em{flex:none;font-style:normal;font-size:13px;padding:5px 12px;border-radius:4px}
#eub .az{background:#12384d;color:#fff}#eub .az em{background:#08bfe8;color:#0c2a3b}
#eub .ce{background:#08bfe8;color:#0c2a3b}#eub .ce em{background:#12384d;color:#fff}
#eub a:hover em,#eub a:focus-visible em{text-decoration:underline}#eub a:focus-visible{outline:3px solid #F2A65A;outline-offset:-3px}
#eub+.main-inner{margin-top:12px!important}
#eua{margin:26px 0 0;text-align:center;font-size:12.5px;color:#4b6573}
@media(max-width:767px){#eub{grid-template-columns:1fr;margin-top:6px;border-radius:0}#eub a{height:38px;font-size:14px}#eub svg{width:40px}#eub em{padding:4px 12px}}
@media print{#eub,#eua{display:none}}
</style>
<script>
(function(){
  var b=document.body,m=document.querySelector('.main-inner');
  if(!m||document.getElementById('eub')||!/^page-(course-view|course-section|mod-page-view)/.test(b.id))return;
  var f=document.createElement('aside');f.id='eub';f.setAttribute('aria-label','Servicios de Eucken');
  f.innerHTML='<a class="az" target="_blank" rel="noopener" href="https://wa.me/593969702744?text=Hola%2C%20quiero%20informaci%C3%B3n%20sobre%20el%20acompa%C3%B1amiento%20para%20mi%20tesis."><svg viewBox="40 4 106 90" height="36" aria-hidden="true"><rect x="46" y="8" width="66" height="84" rx="3" fill="#fff"/><path d="M56 22h34M56 32h46M56 42h40" stroke="#12384d" stroke-width="4"/><path d="M58 80V66M70 80V58M82 80V62M94 80V52" stroke="#08bfe8" stroke-width="7"/><circle cx="122" cy="58" r="20" fill="none" stroke="#F2A65A" stroke-width="6"/><path d="M136 72l8 8" stroke="#F2A65A" stroke-width="8" stroke-linecap="round"/></svg><span>Acompañamiento para tu tesis</span><em>Consultar</em></a>'
  +'<a class="ce" target="_blank" rel="noopener" href="https://editorial.revistaeucken.com/"><svg viewBox="22 4 136 86" height="32" aria-hidden="true"><path d="M90 24C74 12 48 12 26 18v62c22-6 48-6 64 6z" fill="#fff"/><path d="M90 24c16-12 42-12 64-6v62c-22-6-48-6-64 6z" fill="#fff"/><path d="M90 24v62" stroke="#0089B0" stroke-width="3"/><path d="M38 34c14-3 27-2 40 3M38 48c14-3 27-2 40 3M102 37c13-5 26-6 40-3M102 51c13-5 26-6 40-3" stroke="#0089B0" stroke-width="4" fill="none"/><path d="M128 8v30l8-7 8 7V10z" fill="#F2A65A"/></svg><span>Publica tu libro con Eucken</span><em>Publicar</em></a>';
  m.parentNode.insertBefore(f,m);
  var p=document.createElement('p');p.id='eua';p.textContent='Contratar los servicios de tesis o de libros de Eucken no influye en tu calificación.';m.appendChild(p);
  function a(){f.style.width=m.offsetWidth+'px'}
  a();if(window.ResizeObserver)new ResizeObserver(a).observe(m);else addEventListener('resize',a);
})();
</script>
<!-- EUCKEN-FRANJA fin -->
HTMLF
cat > franja.php <<'PHPC'
<?php
define('CLI_SCRIPT', true);
[$x, $raiz, $modo] = $argv; $aqui = getcwd();
require($raiz . '/config.php');
$k = 'additionalhtmlfooter'; $antes = (string)get_config('core', $k);
file_put_contents(getenv('R') . '/pie-anterior.html', $antes);
$s = rtrim(preg_replace('~<!-- EUCKEN-FRANJA inicio -->.*?<!-- EUCKEN-FRANJA fin -->~s', '', $antes));
if ($modo === 'poner') $s = ltrim($s . "\n" . trim(file_get_contents("$aqui/franja.html")));
set_config($k, $s);
$ok = strpos((string)get_config('core', $k), 'wa.me/593969702744') !== false;
echo $ok === ($modo === 'poner') ? ($modo === 'poner' ? "FRANJA PUESTA\n" : "FRANJA QUITADA\n") : "ERROR: no se guardo\n";
PHPC
echo "=== FRANJA DE SERVICIOS"
php franja.php "$M" "$1" 2>&1 | grep -v '^PHP \|^$'
php "$M/admin/cli/purge_caches.php" >/dev/null 2>&1
u=$(php -r 'define("CLI_SCRIPT",true);define("ABORT_AFTER_CONFIG",true);require $argv[1];echo $CFG->wwwroot;' "$M/config.php" 2>/dev/null)
c=$(curl -sL -A "Mozilla/5.0" --max-time 60 -o p.html -w '%{http_code}' "$u/login/index.php")
echo "campus: HTTP $c | franja en el codigo: $(grep -c 'EUCKEN-FRANJA inicio' p.html)"
echo "Respaldo en $R"
)
