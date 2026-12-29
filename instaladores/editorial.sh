# Portada nueva de Editorial Eucken. Uso: bash editorial.sh COMMIT poner | quitar
(
. ~/.bash_profile >/dev/null 2>&1
W=${W:-~/domains}; B=${B:-https://raw.githubusercontent.com/andresiron/eucken-informa/$1/curso}; H=${H:-editorial.revistaeucken.com}
R=~/respaldos-tesis/$(date +%Y%m%d-%H%M%S)-editorial
T=$(mktemp -d ~/curso-tmp.XXXXXX) || exit
trap 'rm -rf "$T"; echo "=== FIN"' EXIT
echo "=== EDITORIAL EUCKEN"
wp() { command wp "$@" --allow-root --skip-plugins --skip-themes 2>/dev/null; }
E=
find $W -maxdepth 5 -name wp-config.php -not -path '*/wp-content/*' 2>/dev/null > "$T/sitios.txt"
for c in $(tr ' ' '?' < "$T/sitios.txt"); do d=$(dirname "$c"); u=$(cd "$d" && wp option get home < /dev/null); case "$u" in *"//$H"|*"//$H/") E=$d; break;; esac; done
[ -n "$E" ] || { echo "No se encontro el WordPress de $H: no se cambio nada. Sitios vistos: $(wc -l < "$T/sitios.txt")"; sed "s#^$HOME/##" "$T/sitios.txt"; exit; }
echo "sitio: ${E#$HOME/} | WordPress $(cd "$E" && wp core version)"
P=$E/wp-content/mu-plugins/eucken-editorial.php; C=$E/wp-content/eucken-editorial
limpia() { (cd "$E" && wp transient delete eucken_libros; wp cache flush; command wp litespeed-purge all --allow-root) >/dev/null 2>&1; }
mkdir -p "$R"
if [ "$2" = quitar ]; then
  [ -f "$P" ] && cp "$P" "$R/" && rm -f "$P"; limpia; echo "Se volvio a la portada anterior"; exit
fi
[ "$2" = poner ] || { echo "Falta decir poner o quitar"; exit; }
cd "$T" && curl -fsSL --retry 2 --max-time 120 -o e.tgz "$B/editorial.tgz" && echo "bd47c68ab9b95c234fe1e118d852c7c4843e14a5f8f401bdf27d11f7718e6d01  e.tgz" | sha256sum -c --quiet && mkdir n && tar xzf e.tgz -C n || { echo "La descarga no coincide: no se cambio nada"; exit; }
php -l n/eucken-editorial.php >/dev/null 2>&1 || { echo "El archivo no paso la revision: no se cambio nada"; exit; }
curl -sL -A "Mozilla/5.0" --max-time 60 -o "$R/portada-anterior.html" "${U:-https://$H}/"
echo "la portada anterior tenia: Analytics $(grep -oE 'G-[A-Z0-9]{6,}' "$R/portada-anterior.html" | sort -u | wc -l) | AdSense $(grep -oE 'ca-pub-[0-9]+' "$R/portada-anterior.html" | sort -u | wc -l)"
[ -f "$P" ] && cp "$P" "$R/"; [ -d "$C" ] && cp -r "$C" "$R/"
g=$(cat ~/respaldos-tesis/*-editorial/portada-anterior.html 2>/dev/null | grep -oE 'G-[A-Z0-9]{8,12}' | sort | uniq -c | sort -rn | awk 'NR==1{print $2}')
k=$(cat ~/respaldos-tesis/*-editorial/portada-anterior.html 2>/dev/null | grep -oE 'ca-pub-[0-9]+' | sort | uniq -c | sort -rn | awk 'NR==1{print $2}')
printf '{"analytics":"%s","adsense":"%s"}\n' "$g" "$k" > n/medicion.json
mkdir -p "$C" "$(dirname "$P")" && cp n/pagina.html n/libros.json n/medicion.json "$C/" && cp n/eucken-editorial.php "$P" && chmod 755 "$C" "$(dirname "$P")" && chmod 644 "$C"/* "$P"
limpia
x=$(cd "$E" && wp eval '$o = eucken_libros(true); echo $o["origen"] === "revista" ? "leidos de la revista" : "de la copia fija (no se pudo leer la revista)", ": ", count($o["libros"]); foreach ($o["libros"] as $b) echo "\n  - ", $b["titulo"], " | ", count($b["autores"]), " autores | ISBN ", $b["isbn"] ?: "falta", " | portada ", $b["portada"] ? "si" : "NO";')
echo "libros $x"
sleep 2; c=$(curl -sL -A "Mozilla/5.0" --max-time 60 -o p.html -w '%{http_code}' "${U:-https://$H}/?v=$(date +%s)")
if [ "$c" = 200 ] && grep -q 'id="cotiza"' p.html && grep -q '</html>' p.html && [ "$(grep -o 'Leer el libro' p.html | wc -l)" -ge 1 ]; then echo "LISTO: la portada nueva ya esta en linea (HTTP $c)"; echo "medicion: Analytics $([ -n "$g" ] && grep -q "id=$g" p.html && echo 'puesto' || echo 'NO') | cuenta de AdSense $([ -n "$k" ] && grep -q "$k" p.html && echo 'puesta' || echo 'NO')"
else rm -f "$P"; limpia; echo "La portada nueva no cargo bien (HTTP $c): se dejo la anterior"; fi
echo "Respaldo en $R"
)
