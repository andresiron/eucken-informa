# Agrega a la pagina de venta la pregunta sobre inscripciones desde otro pais. Uso: bash faq-exterior.sh
(
. ~/.bash_profile >/dev/null 2>&1
W=${W:-~/domains/revistaeucken.com/public_html}; U=${V:-https://euckentesis.revistaeucken.com}
L=$W/euckentesis/cursos/redaccion-articulos-cientificos.php
R=~/respaldos-tesis/$(date +%Y%m%d-%H%M%S)-faq
T=$(mktemp -d ~/curso-tmp.XXXXXX) || exit
trap 'rm -rf "$T"; echo "=== FIN"' EXIT
echo "=== PREGUNTA NUEVA"
[ -f "$L" ] || { echo "No se encontro la pagina de venta: no se cambio nada"; exit; }
if grep -q 'desde otro país' "$L"; then echo "Ya estaba puesta: no se cambio nada"; exit; fi
mkdir -p "$R" && cp "$L" "$R/" || { echo "No se pudo respaldar: no se cambio nada"; exit; }
cat > "$T/linea.txt" <<'X'
 ['¿Puedo inscribirme desde otro país?', $pago ? 'Sí. El curso es en línea y puedes pagar con una tarjeta Visa, Mastercard, Diners o Discover de tu país, habilitada para compras internacionales. El cobro se hace en dólares: si tu tarjeta es de otra moneda, tu banco hace el cambio y puede cobrarte una comisión. Si tu banco rechaza el pago, pídele que lo autorice o escríbenos por WhatsApp.' : 'Sí. El curso es en línea. Escríbenos por WhatsApp y te contamos cómo pagar desde tu país.'],
X
[ "$(grep -c "^ \['¿Cómo pago?'" "$L")" = 1 ] || { echo "La pagina es distinta a la esperada: no se cambio nada"; exit; }
sed "/^ \['¿Cómo pago?'/r $T/linea.txt" "$L" > "$T/n.php"
php -l "$T/n.php" >/dev/null 2>&1 || { echo "El cambio no paso la revision: no se cambio nada"; exit; }
cat "$T/n.php" > "$L"; sleep 3
c=$(curl -sL -A "Mozilla/5.0" --max-time 40 -o "$T/p.html" -w '%{http_code}' "$U/cursos/redaccion-articulos-cientificos.php?v=$(date +%s)")
if [ "$c" = 200 ] && grep -q '</html>' "$T/p.html" && grep -q '<summary>¿Puedo inscribirme desde otro país?' "$T/p.html"; then echo "LISTO: la pregunta ya se ve en la pagina (HTTP $c)"
elif [ "$c" = 200 ] && grep -q '</html>' "$T/p.html"; then echo "Guardada. La pagina abre bien, pero aun muestra la copia anterior: revise en unos minutos"
else cp "$R/redaccion-articulos-cientificos.php" "$L"; echo "La pagina no cargo bien (HTTP $c): se dejo como estaba"; fi
echo "Respaldo en $R"
)
