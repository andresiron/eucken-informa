#!/bin/bash
# Pantallas nuevas de Eucken Partners. Uso: bash partners-pantallas.sh COMMIT poner | bash partners-pantallas.sh COMMIT quitar
set -u
c=${1:-main}; que=${2:-poner}
D=${D:-$HOME/domains/revistaeucken.com}; P=$D/public_html/partners; A=$D/eucken_partners_app; O=$A/portada/original
U=${U:-https://partners.revistaeucken.com}; B=${B:-https://raw.githubusercontent.com/andresiron/eucken-informa/$c/curso}
R=$HOME/respaldos-tesis/$(date +%Y%m%d-%H%M%S)-pantallas; T=$(mktemp -d); trap 'rm -rf "$T"; echo "=== FIN"' EXIT
echo "=== PANTALLAS DE PARTNERS ($que) $(date '+%F %T') ==="
[ -f "$P/index.php" ] && [ -f "$A/app/bootstrap.php" ] && [ -f "$A/portada/portada.php" ] || { echo "ERROR: no se encontro el programa de afiliados. No se cambio nada."; exit 1; }
L="bootstrap.php affiliate_profile.php affiliate_referrals.php admin_payments.php"
umask 077; mkdir -p "$R" && cp -p "$P/index.php" "$R/" && for f in $L; do cp -p "$A/app/$f" "$R/" || exit 1; done
for f in vistas.php pagina.html; do [ -f "$A/portada/$f" ] && cp -p "$A/portada/$f" "$R/"; done; [ -f "$P/.htaccess" ] && cp -p "$P/.htaccess" "$R/htaccess"
for f in partners.css partners.js; do [ -f "$P/assets/$f" ] && cp -p "$P/assets/$f" "$R/"; done; umask 022
puesta() { grep -q 'ep_layout(' "$A/app/bootstrap.php"; }
junta() { mkdir -p "$1/w" "$1/a/app"; cp "$2/index.php" "$1/w/"; for f in $L; do cp "$2/$f" "$1/a/app/"; done; }
pon() { for f in $L; do cat "$1/$f" > "$A/app/$f" || return 1; done; cat "$1/index.php" > "$P/index.php"; }
# enlace corto: partners.revistaeucken.com/CODIGO
corto() {
  touch "$P/.htaccess"; sed '/^# EUCKEN-CORTO inicio/,/^# EUCKEN-CORTO fin/d' "$P/.htaccess" > "$T/ht"
  [ "$1" = si ] && printf '%s\n' '# EUCKEN-CORTO inicio' '<IfModule mod_rewrite.c>' 'RewriteEngine On' 'RewriteCond %{REQUEST_FILENAME} !-f' 'RewriteCond %{REQUEST_FILENAME} !-d' 'RewriteRule ^([A-Za-z0-9]{8,24})/?$ index.php?page=refer&ref=$1 [L]' '</IfModule>' '# EUCKEN-CORTO fin' >> "$T/ht"
  cat "$T/ht" > "$P/.htaccess"
}
vuelve() { pon "$R"; for f in vistas.php pagina.html; do [ -f "$R/$f" ] && cat "$R/$f" > "$A/portada/$f"; done; for f in partners.css partners.js; do [ -f "$R/$f" ] && cat "$R/$f" > "$P/assets/$f"; done; [ -f "$R/htaccess" ] && cat "$R/htaccess" > "$P/.htaccess"; }
if [ "$que" = quitar ]; then
  puesta && [ -f "$O/index.php" ] || { echo "Las pantallas nuevas no estan puestas. No se cambio nada."; exit; }
  pon "$O"; corto no
else
  curl -fsSL --max-time 60 -o "$T/p.tgz" "$B/partners-pantallas.tgz" && (cd "$T" && echo "22aad2b39c52974018af0062e5b7ab007b371295481ffa4f580cfda0523db6b6  p.tgz" | sha256sum -c) || { echo "ERROR: la descarga no coincide. No se cambio nada."; exit 1; }
  mkdir "$T/n" "$T/o" && tar -xzf "$T/p.tgz" -C "$T/n" || exit 1
  if puesta; then [ -f "$O/index.php" ] || { echo "ERROR: falta la copia original. No se cambio nada."; exit 1; }; junta "$T/f" "$O"
  else mkdir -p "$O" && chmod 700 "$O" && cp "$R/index.php" "$O/" && for f in $L; do cp "$R/$f" "$O/" || exit 1; done; junta "$T/f" "$R"; fi
  php "$T/n/cambios.php" "$T/f/w" "$T/f/a" "$T/o" || { echo "No se cambio nada."; exit 1; }
  for f in "$T"/o/*.php "$T/n/vistas.php"; do php -l "$f" >/dev/null 2>&1 || { echo "ERROR al preparar $(basename "$f"). No se cambio nada."; exit 1; }; done
  cat "$T/n/vistas.php" > "$A/portada/vistas.php"; for f in partners.css partners.js; do cat "$T/n/$f" > "$P/assets/$f"; chmod 644 "$P/assets/$f"; done
  cat "$T/n/pagina.html" > "$A/portada/pagina.html"; chmod 644 "$A/portada/vistas.php"; [ -s "$P/.htaccess" ] && [ -n "$(tail -c1 "$P/.htaccess")" ] && echo >> "$P/.htaccess"; corto si; pon "$T/o"
fi
sleep "${ESPERA:-4}"; mal=0; J=$T/j
ve() { s=$(curl -s -b "$J" -c "$J" -A Mozilla/5.0 --max-time 40 -o "$T/v.html" -w '%{http_code}' "$U$1"); if [ "$s" = "$4" ] && grep -q "$2" "$T/v.html"; then echo "$3: OK"; else echo "$3: PROBLEMA (HTTP $s)"; mal=1; fi; }
ve "/?v=$RANDOM" 'id="calcula"' "portada" 200
if [ "$que" = quitar ]; then ve "/?page=login" 'Acceso de afiliados' "ingreso anterior" 200
else
  ve "/?page=login" 'Entra a tu cuenta' "ingreso" 200; ve "/?page=register" 'Pide tu cuenta' "registro" 200; ve "/?page=forgot_password" 'Recuperar contrase' "recuperar clave" 200
  ve "/?page=refer&ref=NOEXISTE999" 'no disponible' "enlace inventado" 404
  ve "/NOEXISTE99" 'no disponible' "enlace corto" 404
  ve "/assets/partners.css" 'color-scheme' "estilos" 200; ve "/assets/partners.js" 'data-copia' "movimiento" 200
  k=$(curl -s -b "$J" -c "$J" -A Mozilla/5.0 "$U/?page=login" | grep -oE 'name="csrf" value="[a-f0-9]+"' | head -1 | cut -d'"' -f4)
  curl -s -b "$J" -c "$J" -A Mozilla/5.0 --max-time 40 -o "$T/l.html" --data-urlencode "csrf=$k" --data-urlencode 'email=nadie@example.com' --data-urlencode 'password=no-es-una-clave' "$U/?page=login"
  grep -q 'no coinciden' "$T/l.html" && echo "ingreso con clave falsa, rechazado: OK" || { echo "ingreso con clave falsa: PROBLEMA"; mal=1; }
  for p in dashboard referrals profile admin admin_payments; do s=$(curl -s -A Mozilla/5.0 --max-time 40 -o /dev/null -w '%{http_code}' "$U/?page=$p"); [ "$s" = 302 ] || { echo "pantalla $p sin ingresar: PROBLEMA (HTTP $s)"; mal=1; }; done; [ $mal = 0 ] && echo "pantallas privadas cerradas: OK"
fi
if [ $mal = 1 ]; then vuelve; echo "RESULTADO: hubo un problema y se dejo todo como estaba."; exit 1; fi
echo "Respaldo en $R"; echo "RESULTADO: TODO BIEN"
