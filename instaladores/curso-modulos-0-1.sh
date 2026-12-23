# Uso: bash curso-modulos-0-1.sh COMMIT CLAVE
(
W=~/domains/revistaeucken.com/public_html
B=https://raw.githubusercontent.com/andresiron/eucken-informa/$1/curso
export R=~/respaldos-tesis/$(date +%Y%m%d-%H%M%S)
T=$(mktemp -d ~/curso-tmp.XXXXXX) || exit
trap 'rm -rf "$T"' EXIT
mkdir -p "$R"; cd "$T" || exit
cat > sumas.txt <<'SUMAS'
b0fcd27e14bf7600a520f07242eb32bdab968d78f03b3c3cba320a09e95aea74  cargar.php
57ffcf74115a428307903298dd7776918192a87ca3cd881dbf3882bfa0fe80a4  contenido.enc
ae0c00f0081688c60cb74fc1c81fedf5a1f426a5f857a050146e58d84a58cf3d  delimitador-tema.txt
887bd935367158dcc9b035fafb7265a59377ceee724c4be0601a340904007b4c  portada.php
a2a8fb8248628a06c9840b7eea486b135c801d43b2d4ccf817279e0ff26f30a7  modulo-0.mp4
de6719a405458280eb63c058e11c66cf59eecbc67de736f401936748cd9aa2fa  modulo-1.mp4
7ebe5f30d4f1c402ff04d857daa96e293f4049bd3a1cf128662e685a06547032  modulo-0.vtt
646560fa7f13657b9ebc836ab5382ed84c8132ac266f58dca641bdbacb1ac67e  modulo-1.vtt
1d8c305e4730fbca6a4085f2b0ec464d8abc3acea71f35f5c920dbb81bf96937  infografia-modulo-1.png
5c2f7e2018317bc3de9234575debe09739ca5a744fd29088d23fff7e828fe9af  infografia-modulo-1.pdf
SUMAS
echo "=== DESCARGA"
for f in $(awk '{print $2}' sumas.txt); do curl -fsSL --max-time 200 -o "$f" "$B/$f" || { echo "No se pudo descargar $f"; exit; }; done
sha256sum -c --quiet sumas.txt || { echo "Un archivo no coincide: no se instalo nada"; exit; }
openssl enc -d -aes-256-cbc -pbkdf2 -pass "pass:$2" -in contenido.enc -out contenido.json 2>/dev/null || { echo "Clave incorrecta: no se instalo nada"; exit; }
echo "10 archivos correctos"
echo "=== DELIMITADOR DE TEMAS"
cd "$W/euckentesis" || exit
cp sitemap.xml "$R"/
cp "$T/delimitador-tema.txt" herramientas/delimitador-tema.php
if php -l herramientas/delimitador-tema.php >/dev/null; then
  u=https://euckentesis.revistaeucken.com/herramientas/delimitador-tema.php
  grep -qF "$u" sitemap.xml || sed -i "s#</urlset>#<url><loc>$u</loc><lastmod>$(date +%F)</lastmod></url>\n</urlset>#" sitemap.xml
  wp eval-file "$T/portada.php" 2>&1 | grep -v '^PHP ' | grep -i 'tarjeta\|sin cambios'
  sleep 3
  h=$(curl -sL -A "Mozilla/5.0" --max-time 30 -w '\nHTTP %{http_code}' "$u")
  echo "pagina: $(tail -n 1 <<<"$h") | $(grep -o '<h1>[^<]*' <<<"$h") | completa: $(grep -c '</html>' <<<"$h")"
  echo "permite insertarse en el campus: $(curl -sI --max-time 30 "$u" | grep -ciE '^x-frame-options|frame-ancestors') (debe ser 0)"
else rm -f herramientas/delimitador-tema.php; echo "Error de sintaxis: no se instalo"; fi
echo "=== CURSO EN MOODLE"
php -d memory_limit=512M "$T/cargar.php" "$W/capacitacioneseucken" "$T" 2>&1 | grep -v '^PHP ' | tail -n 25
echo "campus: $(curl -sL -o /dev/null -A 'Mozilla/5.0' --max-time 30 -w '%{http_code}' https://capacitacioneseucken.revistaeucken.com/)"
echo "=== FIN"
)
