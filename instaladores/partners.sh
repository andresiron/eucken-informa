#!/bin/bash
# Portada nueva y condiciones de Eucken Partners. Uso: bash partners.sh COMMIT poner | bash partners.sh COMMIT quitar
set -u
c=${1:-main}; que=${2:-poner}
P=${W:-$HOME/domains/revistaeucken.com/public_html/partners}; A=${APP:-$HOME/domains/revistaeucken.com/eucken_partners_app}
U=${U:-https://partners.revistaeucken.com}; B=${BASE:-https://raw.githubusercontent.com/andresiron/eucken-informa/$c/curso}
R=$HOME/respaldos-tesis/$(date +%Y%m%d-%H%M%S)-partners; T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
echo "=== EUCKEN PARTNERS ($que) $(date '+%F %T') ==="
[ -f "$P/index.php" ] && [ -f "$A/app/bootstrap.php" ] || { echo "ERROR: no se encontro el programa de afiliados. No se cambio nada."; exit 1; }
mkdir -p "$R" && cp -p "$P/index.php" "$R/index.php" || { echo "ERROR: no se pudo respaldar. No se cambio nada."; exit 1; }
[ -d "$A/portada" ] && cp -rp "$A/portada" "$R/portada"
if [ "$que" = poner ]; then
  curl -fsSL -o "$T/p.tgz" "$B/partners.tgz" && (cd "$T" && echo "efa3a349642c1ff0840ccfe925b07eb1f6ed9ad5308cce92913be14a41362135  p.tgz" | sha256sum -c) || { echo "ERROR: la descarga no coincide. No se cambio nada."; exit 1; }
  mkdir -p "$T/n" && tar -xzf "$T/p.tgz" -C "$T/n" && php -l "$T/n/portada.php" >/dev/null || { echo "ERROR en el paquete. No se cambio nada."; exit 1; }
fi
cat > "$T/e.php" <<'X'
<?php
[$_, $f, $o, $que] = $argv; $t = file_get_contents($f);
$t = preg_replace('~/\* EUCKEN-PORTADA inicio \*/.*?/\* EUCKEN-PORTADA fin \*/\R?~s', '', $t);
$v = 'las condiciones del programa (deben publicarse antes del lanzamiento)';
$n = 'las <a href="/?page=terms" target="_blank" rel="noopener">condiciones del programa</a>';
if ($que === 'poner') {
  $l = "\$page=(string)(\$_GET['page']??'home');";
  if (substr_count($t, $l) !== 1) { fwrite(STDERR, "ERROR: index.php no es como se esperaba.\n"); exit(1); }
  $t = str_replace($l, $l . "\n/* EUCKEN-PORTADA inicio */ if(is_file(\$ep=dirname(__DIR__, 2).'/eucken_partners_app/portada/portada.php')&&(require \$ep)===true)exit; /* EUCKEN-PORTADA fin */", $t);
  $k = 0; $t = str_replace($v, $n, $t, $k);
  echo $k || strpos($t, $n) !== false ? "enlace a las condiciones en el registro: OK\n" : "AVISO: no se encontro el texto de las condiciones en el registro\n";
} else $t = str_replace($n, $v, $t);
file_put_contents($o, $t);
X
php "$T/e.php" "$P/index.php" "$T/i.php" "$que" && php -l "$T/i.php" >/dev/null || { echo "ERROR al preparar index.php. No se cambio nada."; exit 1; }
if [ "$que" = poner ]; then mkdir -p "$A/portada" && cp "$T"/n/* "$A/portada/" && chmod 644 "$A"/portada/*; fi
cat "$T/i.php" > "$P/index.php"
sleep "${ESPERA:-3}"; mal=0
ve(){ s=$(curl -sL -A Mozilla/5.0 --max-time 40 -o "$T/v.html" -w '%{http_code}' "$U$1"); if [ "$s" = 200 ] && grep -q "$2" "$T/v.html"; then echo "$3: OK"; else echo "$3: PROBLEMA (HTTP $s)"; mal=1; fi; }
if [ "$que" = poner ]; then ve "/?v=$RANDOM" 'id="calcula"' "portada nueva"; ve "/?page=terms" 'Condiciones del programa de afiliados' "condiciones"; ve "/?anterior=1" 'Solicitar afiliaci' "portada anterior guardada"
else ve "/?v=$RANDOM" 'Solicitar afiliaci' "portada anterior"; fi
ve "/?page=register" 'en afiliado' "registro"; ve "/?page=login" 'Acceso de afiliados' "ingreso"; ve "/?page=forgot_password" 'Recuperar contrase' "recuperar clave"
if [ $mal = 1 ]; then cat "$R/index.php" > "$P/index.php"; echo "RESULTADO: hubo un problema y se dejo el index.php como estaba."; exit 1; fi
echo "Respaldo en $R"; echo "RESULTADO: TODO BIEN"
