# Despido en embarazo o lactancia en Eucken Contadores. Uso: bash contadores-lactancia.sh COMMIT poner
(
. ~/.bash_profile >/dev/null 2>&1
B=${B:-https://raw.githubusercontent.com/andresiron/eucken-informa/$1/curso}; U=${U:-https://contadores.revistaeucken.com}; E=${E:-~/domains/revistaeucken.com/public_html/contadores}; M=${M:-~/eucken-development/contadores/engine}
R=~/respaldos-tesis/$(date +%Y%m%d-%H%M%S)-contadoreslactancia; C=$E/wp-content/eucken-contadores; P=$E/wp-content/eucken-portada/pagina.html
echo "=== EUCKEN CONTADORES: DESPIDO EN EMBARAZO O LACTANCIA"
[ -f "$E/wp-config.php" ] && [ -f "$M/modules/laboral/Laboral.php" ] && [ -f "$C/datos.json" ] && [ -f "$P" ] || { echo "RESULTADO: falta un archivo esperado y no se cambio nada"; exit; }
T=$(mktemp -d ~/curso-tmp.XXXXXX) || exit; trap 'rm -rf "$T"; echo "=== FIN"' EXIT
wpp() { (cd "$E" && command wp "$@" --allow-root --skip-plugins --skip-themes 2>/dev/null); }
limpia() { (cd "$E" && command wp cache flush --allow-root --skip-plugins --skip-themes; command wp litespeed-purge all --allow-root) >/dev/null 2>&1; }
( cd "$T" && curl -fsSL --retry 2 --max-time 120 -o v.tgz "$B/contadores-lactancia.tgz" && echo "c174c4090088c62e17058870c093ea8eef960007f4f197de4d52a2aaf5b90e42  v.tgz" | sha256sum -c --quiet && mkdir n && tar xzf v.tgz -C n ) || { echo "RESULTADO: la descarga no coincide y no se cambio nada"; exit; }
export RES=$R/textos.json
MODO=ver wpp eval-file "$T/n/textos.php" > "$T/ver"; grep -q 'problemas: 0' "$T/ver" || { cat "$T/ver"; echo "RESULTADO: los textos no son los esperados y no se cambio nada. Pegue esto en Claude"; exit; }
mkdir -p "$R/c" && cp "$M/modules/laboral/Laboral.php" "$M/config/interfaces.json" "$P" "$R/" && cp "$C"/* "$R/c/" || { echo "RESULTADO: no se pudo guardar el respaldo y no se cambio nada"; exit; }
volver() { cp "$R/Laboral.php" "$M/modules/laboral/"; cp "$R/interfaces.json" "$M/config/"; cp "$R/pagina.html" "$P"; cp "$R/c/"* "$C/"; [ -f "$RES" ] && wpp eval-file "$T/n/volver.php"; limpia; }
php "$T/n/motor.php" "$M" && php -l "$M/modules/laboral/Laboral.php" >/dev/null 2>&1 || { volver; echo "RESULTADO: el motor no es el esperado; se dejo todo como estaba. Pegue esto en Claude"; exit; }
MODO=poner wpp eval-file "$T/n/textos.php"
cp "$T/n/datos.json" "$T/n/herramienta.js" "$T/n/asistente.js" "$T/n/estilo.css" "$C/"; cp "$T/n/portada.html" "$P"; chmod 644 "$C"/* "$P"; limpia; sleep 2
mal=0; n=0; S='&saldos%5Bsueldo_pendiente%5D=0&saldos%5Bdecimo_tercero%5D=0&saldos%5Bdecimo_cuarto%5D=0&saldos%5Bvacaciones%5D=0&saldos%5Bfondos_reserva%5D=0&saldos%5Botros_beneficios%5D=0&descuentos=0'
prueba() { n=$((n + 1)); r=$(curl -s -A "Mozilla/5.0" --max-time 60 --data "causal=$1&remuneracion=800&aniosServicio=5$S" "$U/calculadoras/liquidacion-laboral/" | tr -d '\n' | grep -oE '<th scope="row">Total neto</th><td>[^<]*' | sed 's/.*<td>//' | head -1); [ "$r" = "$2" ] && echo "  $1, sueldo 800 y 5 anios: $r, correcto" || { mal=$((mal + 1)); echo "  $1: salio '$r' y debia ser $2"; }; }
prueba despido_embarazo_lactancia 14600; prueba despido_intempestivo 5000; prueba desahucio 1000; prueba mutuo_acuerdo 1000; prueba otros 0
ver() { n=$((n + 1)); curl -s -A "Mozilla/5.0" --max-time 60 "$U$1?v=$(date +%s%N)" > "$T/p"; grep -qF "$2" "$T/p" || { mal=$((mal + 1)); echo "  no aparece en $1: $2"; }; }
ver /calculadoras/liquidacion-laboral/ 'value="despido_embarazo_lactancia"'; ver /calculadoras/liquidacion-laboral/ '607-24-EP/26'; ver /calculadoras/despido-intempestivo/ 'embarazo o lactancia'; ver / "id:'lactancia'"; ver / 'eucken-consent'; ver /calculadoras/sueldo-neto/ 'class="ce-calc"'
echo "comprobaciones: $n | con problema: $mal"
if [ "$mal" = 0 ]; then echo "RESULTADO: TODO BIEN"; else volver; echo "RESULTADO: algo no cuadro; se dejo todo como estaba. Pegue esto en Claude"; fi
echo "Respaldo en $R"
)
