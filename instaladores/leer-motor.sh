#!/bin/bash
# Solo lee: junta el motor de calculo de Eucken Contadores para darle el estilo nuevo sin tocar las formulas. No cambia nada y tapa claves.
M=${M:-~/eucken-development/contadores/engine}
[ -d "$M/core" ] || { echo "No se encontro el motor de las calculadoras"; exit 1; }
T=$(mktemp -d ~/leer-tmp.XXXXXX) || exit 1; trap 'rm -rf "$T"' EXIT; mkdir "$T/d"
cat > "$T/tapa.php" <<'X'
<?php
$t = (string)file_get_contents($argv[1]);
$t = preg_replace('/((?:pass(?:word|wd)?|secret|token|api_?key|apikey|salt|dsn|db_[a-z]+)[\'"\]\)]*\s*(?:=>|=|,|:)\s*)([\'"])(?=[^\'"<>\s]{6,}\2)[^\'"<>\s]+\2/i', '$1$2(oculto)$2', $t);
$t = preg_replace('/\b(?:AIza|sk-|sk_|pk_|ghp_|github_pat_|xox)[\w-]{10,}/', '(oculto)', $t);
file_put_contents($argv[2], $t);
X
echo "=== MOTOR DE LAS CALCULADORAS: LECTURA (no cambia nada) ==="
cd "$M" || exit 1; php -v | head -1
echo "##### archivos"; find . -type f -not -path '*/.git/*' -not -path '*/vendor/*' -not -path '*/node_modules/*' -printf '%s %TY-%Tm-%Td %p\n' | sort -k3 | head -120
find . -type f \( -name '*.php' -o -name '*.json' -o -name '*.css' -o -name '*.js' \) -size -80k -not -path '*/.git/*' -not -path '*/vendor/*' -not -path '*/node_modules/*' -not -iname '*config*' -not -iname '*secret*' -not -iname '*credencial*' -not -iname '.env*' | sort | head -120 > "$T/l"
s=0; while IFS= read -r f <&3; do n=$(wc -c < "$f"); [ $((s + n)) -gt 600000 ] && { echo "no cabe: $f"; continue; }; s=$((s + n)); mkdir -p "$T/d/$(dirname "$f")"; php "$T/tapa.php" "$f" "$T/d/$f"; done 3< "$T/l"
(cd "$T/d" && tar cf - . | (xz -9 2>/dev/null || gzip -9) > "$T/p")
echo "leidos: $(find "$T/d" -type f | wc -l) archivos, $s letras"
echo "suma: $(sha256sum < "$T/p" | cut -c1-16) | paquete: $(wc -c < "$T/p")"
echo "INICIO-PAQUETE"; base64 -w 100 "$T/p"; echo "FIN-PAQUETE"
echo "=== FIN: no se cambio nada ==="
