# Liquidacion laboral completa en Eucken Contadores. Uso: bash contadores-liquidacion.sh COMMIT poner
(
. ~/.bash_profile >/dev/null 2>&1
B=${B:-https://raw.githubusercontent.com/andresiron/eucken-informa/$1/curso}; U=${U:-https://contadores.revistaeucken.com}; E=${E:-~/domains/revistaeucken.com/public_html/contadores}; M=${M:-~/eucken-development/contadores/engine}
R=~/respaldos-tesis/$(date +%Y%m%d-%H%M%S)-contadoresliquidacion; C=$E/wp-content/eucken-contadores; P=$E/wp-content/mu-plugins/eucken-contadores-estilo.php
echo "=== EUCKEN CONTADORES: LIQUIDACION LABORAL COMPLETA"
[ -f "$E/wp-config.php" ] && [ -f "$M/modules/laboral/Laboral.php" ] && [ -f "$C/datos.json" ] && [ -f "$P" ] || { echo "RESULTADO: falta un archivo esperado y no se cambio nada"; exit; }
T=$(mktemp -d ~/curso-tmp.XXXXXX) || exit; trap 'rm -rf "$T"; echo "=== FIN"' EXIT
wpp() { (cd "$E" && command wp "$@" --allow-root --skip-plugins --skip-themes 2>/dev/null); }
limpia() { (cd "$E" && command wp cache flush --allow-root --skip-plugins --skip-themes; command wp litespeed-purge all --allow-root) >/dev/null 2>&1; }
( cd "$T" && curl -fsSL --retry 2 --max-time 120 -o v.tgz "$B/contadores-liquidacion.tgz" && echo "15d8a26ec1a94361d9152e67decd05dc832a6b8483ee3e5d698813d9ff0d1a5e  v.tgz" | sha256sum -c --quiet && mkdir n && tar xzf v.tgz -C n ) || { echo "RESULTADO: la descarga no coincide y no se cambio nada"; exit; }
export RES=$R/textos.json
MODO=ver wpp eval-file "$T/n/textos.php" > "$T/ver"; grep -q 'problemas: 0' "$T/ver" || { cat "$T/ver"; echo "RESULTADO: los textos no son los esperados y no se cambio nada. Pegue esto en Claude"; exit; }
mkdir -p "$R/c" && cp "$M/modules/laboral/Laboral.php" "$M/config/interfaces.json" "$M/config/laboral-ec.json" "$P" "$R/" && cp "$C"/* "$R/c/" || { echo "RESULTADO: no se pudo guardar el respaldo y no se cambio nada"; exit; }
volver() { cp "$R/Laboral.php" "$M/modules/laboral/"; cp "$R/interfaces.json" "$R/laboral-ec.json" "$M/config/"; cp "$R/eucken-contadores-estilo.php" "$P"; cp "$R/c/"* "$C/"; [ -f "$RES" ] && wpp eval-file "$T/n/volver.php"; limpia; }
php "$T/n/motor.php" "$M" "$T/n" && php -l "$M/modules/laboral/Laboral.php" >/dev/null 2>&1 || { volver; echo "RESULTADO: el motor no es el esperado; se dejo todo como estaba. Pegue esto en Claude"; exit; }
MODO=poner wpp eval-file "$T/n/textos.php"
cp "$T/n/datos.json" "$T/n/herramienta.js" "$T/n/asistente.js" "$T/n/estilo.css" "$C/"; cp "$T/n/eucken-contadores-estilo.php" "$P"; chmod 644 "$C"/* "$P"; limpia; sleep 2
mal=0; n=0
prueba() { n=$((n + 1)); r=$(curl -s -A "Mozilla/5.0" --max-time 60 --data "causal=$1&remuneracion=$2&fechaIngreso=$3&fechaSalida=$4&region=$5&decimos=acumulados&mesPagado=no&fondos=mensual&vacacionesAnteriores=0&vacacionesTomadas=0&otrosPendientes=0&descuentos=0" "$U/calculadoras/liquidacion-laboral/" | tr -d '\n' | grep -oE '<th scope="row">Total neto</th><td>[^<]*' | sed 's/.*<td>//' | head -1); [ "$r" = "$6" ] && echo "  $1, sueldo $2, del $3 al $4: $r, correcto" || { mal=$((mal + 1)); echo "  $1: salio '$r' y debia ser $6"; }; }
prueba mutuo_acuerdo 800 2022-01-01 2026-12-31 costa 2659.38
prueba despido_intempestivo 800 2022-01-01 2026-12-31 costa 6659.38
prueba despido_embarazo_lactancia 800 2022-01-01 2026-12-31 costa 16259.38
prueba desahucio 1000 2023-03-01 2026-11-15 costa 2898.32
prueba despido_intempestivo 1000 2023-03-01 2026-11-15 costa 6898.32
ver() { n=$((n + 1)); curl -s -A "Mozilla/5.0" --max-time 60 "$U$1?v=$(date +%s%N)" > "$T/p"; grep -qF "$2" "$T/p" || { mal=$((mal + 1)); echo "  no aparece en $1: $2"; }; }
ver /calculadoras/liquidacion-laboral/ 'type="date"'; ver /calculadoras/liquidacion-laboral/ '2.659,38'; ver /calculadoras/liquidacion-laboral/ '607-24-EP/26'; ver /calculadoras/desahucio/ 'liquidación completa'; ver /calculadoras/despido-intempestivo/ 'liquidación completa'; ver /calculadoras/sueldo-neto/ 'class="ce-calc"'; ver / 'eucken-consent'
echo "comprobaciones: $n | con problema: $mal"
if [ "$mal" = 0 ]; then echo "RESULTADO: TODO BIEN"; else volver; echo "RESULTADO: algo no cuadro; se dejo todo como estaba. Pegue esto en Claude"; fi
echo "Respaldo en $R"
)
