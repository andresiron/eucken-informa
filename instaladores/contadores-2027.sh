# Valores de 2027 en las calculadoras de Eucken Contadores. Uso: bash contadores-2027.sh COMMIT poner
(
. ~/.bash_profile >/dev/null 2>&1
B=${B:-https://raw.githubusercontent.com/andresiron/eucken-informa/$1/curso}; U=${U:-https://contadores.revistaeucken.com}; E=${E:-~/domains/revistaeucken.com/public_html/contadores}; M=${M:-~/eucken-development/contadores/engine}
R=~/respaldos-tesis/$(date +%Y%m%d-%H%M%S)-contadores2027; K=$E/wp-content/mu-plugins; D=$E/wp-content/eucken-contadores/datos.json
echo "=== EUCKEN CONTADORES: VALORES DE 2027"
[ -f "$E/wp-config.php" ] && [ -f "$M/config/interfaces.json" ] && [ -f "$D" ] || { echo "RESULTADO: falta una carpeta esperada y no se cambio nada"; exit; }
T=$(mktemp -d ~/curso-tmp.XXXXXX) || exit; trap 'rm -rf "$T"; echo "=== FIN"' EXIT
wpp() { (cd "$E" && command wp "$@" --allow-root --skip-plugins --skip-themes 2>/dev/null); }
limpia() { (cd "$E" && command wp cache flush --allow-root --skip-plugins --skip-themes; command wp litespeed-purge all --allow-root) >/dev/null 2>&1; }
( cd "$T" && curl -fsSL --retry 2 --max-time 120 -o v.tgz "$B/contadores-2027.tgz" && echo "05bf9328ff8335419cd8e003207439e7f9d8273d1c21f7160f560a622775cf04  v.tgz" | sha256sum -c --quiet && mkdir n && tar xzf v.tgz -C n ) || { echo "RESULTADO: la descarga no coincide y no se cambio nada"; exit; }
export RES=$R/textos.json
MODO=ver wpp eval-file "$T/n/textos.php" > "$T/ver"; grep -q 'problemas: 0' "$T/ver" || { cat "$T/ver"; echo "RESULTADO: los textos no son los esperados y no se cambio nada. Pegue esto en Claude"; exit; }
mkdir -p "$R" && cp "$M/config/tributario-ec.json" "$M/config/interfaces.json" "$K/eucken-calculadoras.php" "$K/eucken-seo-base.php" "$D" "$R/" || { echo "RESULTADO: no se pudo guardar el respaldo y no se cambio nada"; exit; }
volver() { cp "$R/tributario-ec.json" "$R/interfaces.json" "$M/config/"; cp "$R/eucken-calculadoras.php" "$R/eucken-seo-base.php" "$K/"; cp "$R/datos.json" "$D"; [ -f "$RES" ] && wpp eval-file "$T/n/volver.php"; limpia; }
php "$T/n/motor.php" "$M" "$K/eucken-calculadoras.php" "$K/eucken-seo-base.php" || { volver; echo "RESULTADO: el motor no es el esperado; se dejo todo como estaba. Pegue esto en Claude"; exit; }
for f in "$K/eucken-calculadoras.php" "$K/eucken-seo-base.php"; do php -l "$f" >/dev/null 2>&1 || { volver; echo "RESULTADO: un archivo no paso la revision; se dejo todo como estaba"; exit; }; done
MODO=poner wpp eval-file "$T/n/textos.php"; cp "$T/n/datos.json" "$D"; chmod 644 "$D"; limpia; sleep 2
mal=0; n=0
prueba() { n=$((n + 1)); r=$(curl -s -A "Mozilla/5.0" --max-time 60 --data "$2" "$U/calculadoras/$1/" | tr -d '\n' | grep -o '<section class="ec-results".*</section>' | grep -oE "<th scope=\"row\">$3</th><td>[^<]*" | sed 's/.*<td>//' | head -1); [ "$r" = "$4" ] && echo "  $5: $r, correcto" || { mal=$((mal + 1)); echo "  $5: salio '$r' y debia ser $4"; }; }
prueba impuesto-renta 'base=12452&ejercicio=2027&rebaja=0&creditos=0' 'Impuesto pagar' 0 'renta 2027 con base de 12.452'
prueba impuesto-renta 'base=30000&ejercicio=2027&rebaja=0&creditos=0' 'Impuesto pagar' 1855.9 'renta 2027 con base de 30.000'
prueba impuesto-renta 'base=30000&ejercicio=2026&rebaja=0&creditos=0' 'Impuesto pagar' 1907 'renta 2026 con base de 30.000'
prueba decimo-cuarto 'sbu=500&dias=180&pagado=0' 'Saldo' 250 'decimo cuarto de medio anio'
prueba gastos-personales 'gastos=9000&cargas=0&especial=0&galapagos=0' 'Rebaja estimada' 1035.47 'gastos personales sin cargas'
for x in 'decimo-tercero|Noviembre 2027' 'decimo-tercero|value="500"' 'decimo-cuarto|En 2027 el SBU es de $500' 'impuesto-renta|2025, 2026 y 2027' 'gastos-personales|marzo de 2027' 'sueldo-neto|sueldo neto Ecuador 2027' 'iva|IVA Ecuador 2027'; do
  n=$((n + 1)); curl -s -A "Mozilla/5.0" --max-time 60 "$U/calculadoras/${x%%|*}/?v=$(date +%s%N)" > "$T/p"; grep -qF "${x#*|}" "$T/p" && grep -q 'class="ce-' "$T/p" || { mal=$((mal + 1)); echo "  no aparece en ${x%%|*}: ${x#*|}"; }
done
echo "comprobaciones: $n | con problema: $mal"
if [ "$mal" = 0 ]; then echo "RESULTADO: TODO BIEN"; else volver; echo "RESULTADO: algo no cuadro; se dejo todo como estaba. Pegue esto en Claude"; fi
echo "Respaldo en $R"
)
