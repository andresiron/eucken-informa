# Portada nueva de Eucken Contadores. Uso: bash contadores-portada.sh COMMIT poner | quitar
(
. ~/.bash_profile >/dev/null 2>&1
W=${W:-~/domains}; B=${B:-https://raw.githubusercontent.com/andresiron/eucken-informa/$1/curso}; H=${H:-contadores.revistaeucken.com}
R=~/respaldos-tesis/$(date +%Y%m%d-%H%M%S)-contadoresportada
T=$(mktemp -d ~/curso-tmp.XXXXXX) || exit
trap 'rm -rf "$T"; echo "=== FIN"' EXIT
echo "=== EUCKEN CONTADORES: PORTADA"
wp() { command wp "$@" --allow-root --skip-plugins --skip-themes 2>/dev/null; }
E=
find $W -maxdepth 5 -name wp-config.php -not -path '*/wp-content/*' 2>/dev/null > "$T/sitios.txt"
for c in $(tr ' ' '?' < "$T/sitios.txt"); do d=$(dirname "$c"); u=$(cd "$d" && wp option get home < /dev/null); case "$u" in *"//$H"|*"//$H/") E=$d; break;; esac; done
[ -n "$E" ] || { echo "No se encontro el WordPress de $H: no se cambio nada. Sitios vistos: $(wc -l < "$T/sitios.txt")"; sed "s#^$HOME/##" "$T/sitios.txt"; exit; }
echo "sitio: ${E#$HOME/} | WordPress $(cd "$E" && wp core version)"
P=$E/wp-content/mu-plugins/eucken-contadores-portada.php; C=$E/wp-content/eucken-portada
limpia() { (cd "$E" && wp cache flush; command wp litespeed-purge all --allow-root) >/dev/null 2>&1; }
mkdir -p "$R"
if [ "$2" = quitar ]; then
  [ -f "$P" ] && cp "$P" "$R/" && rm -f "$P"; limpia; echo "Se volvio a la portada anterior"; exit
fi
[ "$2" = poner ] || { echo "Falta decir poner o quitar"; exit; }
cd "$T" && curl -fsSL --retry 2 --max-time 120 -o e.tgz "$B/contadores-portada.tgz" && echo "c9ecdf9227a3890d32021c21f814c64a543045346c2046e7209f1c7d6c513d58  e.tgz" | sha256sum -c --quiet && mkdir n && tar xzf e.tgz -C n || { echo "La descarga no coincide: no se cambio nada"; exit; }
php -l n/eucken-contadores-portada.php >/dev/null 2>&1 || { echo "El archivo no paso la revision: no se cambio nada"; exit; }
curl -sL -A "Mozilla/5.0" --max-time 60 -o "$R/portada-anterior.html" "${U:-https://$H}/"
echo "la portada anterior tenia: Analytics $(grep -oE 'G-[A-Z0-9]{6,}' "$R/portada-anterior.html" | sort -u | wc -l) | AdSense $(grep -oE 'ca-pub-[0-9]+' "$R/portada-anterior.html" | sort -u | wc -l) | anuncios $(grep -c adsbygoogle "$R/portada-anterior.html") | aviso de cookies: $(grep -oiE '(id|class)="[^"]*(cookie|consent)[^"]*"' "$R/portada-anterior.html" | sort -u | head -3 | tr "\n" " ")"
echo "archivos propios del sitio: $(ls "$E/wp-content/mu-plugins" 2>/dev/null | tr "\n" " ")"
[ -f "$P" ] && cp "$P" "$R/"; [ -d "$C" ] && cp -r "$C" "$R/"
g=$(cat ~/respaldos-tesis/*-contadoresportada/portada-anterior.html 2>/dev/null | grep -oE 'G-[A-Z0-9]{8,12}' | sort | uniq -c | sort -rn | awk 'NR==1{print $2}')
k=$(cat ~/respaldos-tesis/*-contadoresportada/portada-anterior.html 2>/dev/null | grep -oE 'ca-pub-[0-9]+' | sort | uniq -c | sort -rn | awk 'NR==1{print $2}')
printf '{"analytics":"%s","adsense":"%s"}\n' "$g" "$k" > n/medicion.json
mkdir -p "$C" "$(dirname "$P")" && cp n/pagina.html n/faq.json n/medicion.json "$C/" && cp n/eucken-contadores-portada.php "$P" && chmod 755 "$C" "$(dirname "$P")" && chmod 644 "$C"/* "$P"
limpia; ok=
sleep 2; c=$(curl -sL -A "Mozilla/5.0" --max-time 60 -o p.html -w '%{http_code}' "${U:-https://$H}/?v=$(date +%s)")
if [ "$c" = 200 ] && grep -q 'id="retencion"' p.html && grep -q '</html>' p.html; then ok=1; echo "LISTO: la portada nueva ya esta en linea (HTTP $c)"; echo "medicion: Analytics $([ -n "$g" ] && grep -q "id=$g" p.html && echo 'puesto' || echo 'NO') | cuenta de AdSense $([ -n "$k" ] && grep -q "$k" p.html && echo 'puesta' || echo 'NO')"
else rm -f "$P"; [ -f "$R/eucken-contadores-portada.php" ] && cp "$R/eucken-contadores-portada.php" "$P" && cp "$R/eucken-portada/"* "$C/"; limpia; echo "La portada nueva no cargo bien (HTTP $c): se dejo la anterior"; fi
mal=0; for p in $(grep -oE 'href="/[^"#]+"' p.html | cut -d'"' -f2 | sort -u); do s=$(curl -sL -A "Mozilla/5.0" --max-time 40 -o /dev/null -w '%{http_code}' "${U:-https://$H}$p"); [ "$s" = 200 ] || { echo "  enlace con problema: $p (HTTP $s)"; mal=$((mal + 1)); }; done
echo "enlaces internos revisados: $(grep -oE 'href="/[^"#]+"' p.html | sort -u | wc -l) | con problema: $mal"
r=$(curl -sL -A "Mozilla/5.0" --max-time 40 -o /dev/null -w "%{http_code}" "${U:-https://$H}/calculadoras/codigos-retencion/"); echo "tabla de retenciones: HTTP $r"
if [ -n "$ok" ] && [ "$mal" = 0 ]; then echo "RESULTADO: TODO BIEN"; elif [ -n "$ok" ]; then echo "RESULTADO: la portada esta en linea, pero hay enlaces por revisar"; else echo "RESULTADO: no se pudo poner; quedo la portada anterior"; fi
echo "Respaldo en $R"
)
