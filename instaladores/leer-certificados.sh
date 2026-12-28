# Solo lee: muestra el codigo del validador de certificados de la revista, sin claves ni datos de personas
B=~/eucken-development/euckenCertificados
cd "$B/certificate-authenticity" || exit
echo "=== ARBOL"; find . -type f -not -path '*/vendor/*' -not -path '*/.git/*' -not -name '*.pdf' -printf '%s %TY-%Tm-%Td %p\n' | sort -k3 | head -80
echo "=== CARPETA SUPERIOR"; ls -la "$B" | head -40
echo "=== CODIGO"
find ./interface -type f \( -name '*.php' -o -name '*.css' -o -name '*.html' -o -name '*.tpl' \) -size -60k | sort | while read -r f; do echo "##### $f"; grep -viE "passw|clave_|secret" "$f"; done
echo "=== RECONOCIMIENTO"; grep -viE "passw|clave_|secret" ~/domains/revistaeucken.com/public_html/indes/verificar-reconocimiento.php | head -c 7500
echo; echo "=== FIN DE LECTURA"
