# Uso: bash curso.sh COMMIT CLAVE
(
W=~/domains/revistaeucken.com/public_html
B=https://raw.githubusercontent.com/andresiron/eucken-informa/$1/curso
export R=~/respaldos-tesis/$(date +%Y%m%d-%H%M%S)
T=$(mktemp -d ~/curso-tmp.XXXXXX) || exit
trap 'rm -rf "$T"' EXIT
mkdir -p "$R"; cd "$T" || exit
cat > sumas.txt <<'SUMAS'
d5a26517d6fdcbea3ff7c8a5cbf0842ebee8b926a92316eee05db9c1b4cb4047  cargar.php
c81c168aeeb73cade941d5a41f08ffef642be9774e5a524d5304a6e805f622d3  contenido.enc
ae0c00f0081688c60cb74fc1c81fedf5a1f426a5f857a050146e58d84a58cf3d  delimitador-tema.txt
861912c4e6948887d65465859ea51df701badce029fa5646e7d64e28b3976bdf  referencias-apa.txt
887bd935367158dcc9b035fafb7265a59377ceee724c4be0601a340904007b4c  portada.php
1c0d4672687425b1d049fd8c80f3349f4bdb3c337638f408f4befff807a72efe  portada2.php
3ef70a5bfada3de21067eb282c016b134686f8939bade079278318fc5cb46cb5  plantilla-articulo-eucken.docx
6cb56019252f0ccacad14935ab17ae0c99a16afcc7e1219d277f511a47b66a13  modulo-0.mp4
7ebe5f30d4f1c402ff04d857daa96e293f4049bd3a1cf128662e685a06547032  modulo-0.vtt
de6719a405458280eb63c058e11c66cf59eecbc67de736f401936748cd9aa2fa  modulo-1.mp4
646560fa7f13657b9ebc836ab5382ed84c8132ac266f58dca641bdbacb1ac67e  modulo-1.vtt
b7207e96daa03bfcde2a702bd8a40548a33d86bc3caef60a4c3e9eb8e8500878  modulo-2.mp4
3c221489a42358081cb2b4d098438059cea39067765988c0beda3959d4388de9  modulo-2.vtt
1d8c305e4730fbca6a4085f2b0ec464d8abc3acea71f35f5c920dbb81bf96937  infografia-modulo-1.png
5c2f7e2018317bc3de9234575debe09739ca5a744fd29088d23fff7e828fe9af  infografia-modulo-1.pdf
bafc4f5d93c432539f05f71ea2425bc05de702222b66d607a991880f01bbac41  infografia-modulo-2.png
e4723aea59e1cdb87fd79d26134421d4857456f1966ab93cd7531e2d347f9143  infografia-modulo-2.pdf
SUMAS
echo "=== DESCARGA"
for f in $(awk '{print $2}' sumas.txt); do curl -fsSL --max-time 200 -o "$f" "$B/$f" || { echo "No se pudo descargar $f"; exit; }; done
sha256sum -c --quiet sumas.txt || { echo "Un archivo no coincide: no se instalo nada"; exit; }
openssl enc -d -aes-256-cbc -pbkdf2 -pass "pass:$2" -in contenido.enc -out contenido.json 2>/dev/null || { echo "Clave incorrecta: no se instalo nada"; exit; }
echo "17 archivos correctos"
echo "=== HERRAMIENTAS"
cd "$W/euckentesis" || exit
cp sitemap.xml "$R"/
for p in delimitador-tema referencias-apa; do
  D=herramientas/$p.php; [ -f "$D" ] && cp "$D" "$R"/
  cp "$T/$p.txt" "$D"
  if php -l "$D" >/dev/null; then
    u=https://euckentesis.revistaeucken.com/$D
    grep -qF "$u" sitemap.xml || sed -i "s#</urlset>#<url><loc>$u</loc><lastmod>$(date +%F)</lastmod></url>\n</urlset>#" sitemap.xml
    sleep 3
    h=$(curl -sL -A "Mozilla/5.0" --max-time 30 -w '\nHTTP %{http_code}' "$u?v=$(date +%s)")
    echo "$p: $(tail -n 1 <<<"$h") | $(grep -o '<h1>[^<]*' <<<"$h") | completa: $(grep -c '</html>' <<<"$h")"
  else [ -f "$R/$p.php" ] && cp "$R/$p.php" "$D" || rm -f "$D"; echo "$p: error de sintaxis, no se instalo"; fi
done
for q in portada portada2; do wp eval-file "$T/$q.php" 2>&1 | grep -i 'tarjeta\|sin cambios'; done
echo "bloqueo para el campus: $(curl -sI --max-time 30 "$u" | grep -ciE '^x-frame-options|frame-ancestors') (debe ser 0)"
echo "=== CURSO EN MOODLE"
php -d memory_limit=512M "$T/cargar.php" "$W/capacitacioneseucken" "$T" 2>&1 | grep -v '^PHP ' | tail -n 25
echo "campus: $(curl -sL -o /dev/null -A 'Mozilla/5.0' --max-time 30 -w '%{http_code}' https://capacitacioneseucken.revistaeucken.com/)"
echo "=== FIN"
)
