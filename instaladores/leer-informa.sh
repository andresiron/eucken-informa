#!/bin/bash
# Solo lee: muestra el codigo que arma las paginas de Eucken Informa. No cambia nada, no abre la base de datos y tapa claves y correos.
P=${P:-~/domains/revistaeucken.com/public_html/informa}
[ -d "$P" ] || { echo "No se encontro la carpeta de Informa"; exit 1; }
T=$(mktemp) || exit 1; trap 'rm -f "$T"' EXIT
cat > "$T" <<'X'
<?php
$t = str_replace("\r\n", "\n", (string)file_get_contents($argv[1]));
$t = preg_replace('/[\w.%+-]+@[A-Za-z0-9-]+\.[A-Za-z.]{2,}/', '(correo)', $t);
$t = preg_replace('/((?:pass(?:word|wd)?|secret|token|api_?key|apikey|clave|pepper|salt|dsn|user(?:name)?|dbname|db_[a-z]+|key)[\'"\]\)]*\s*(?:=>|=|,|:)\s*)([\'"])(?=[^\'"<>\s]{4,}\2)[^\'"<>\s]+\2/i', '$1$2(oculto)$2', $t);
$t = preg_replace('/\b(?:AIza|sk-|ghp_|github_pat_|xox)[\w-]{10,}/', '(oculto)', $t);
$t = preg_replace('/\b[A-Fa-f0-9]{24,}\b/', '(oculto)', $t);
$t = preg_replace('/data:[a-z\/+;-]+base64,[A-Za-z0-9+\/=]{60,}/', '(imagen)', $t);
echo rtrim($t), "\n";
X
echo "=== EUCKEN INFORMA (solo lectura) ==="
cd "$P" || exit 1; echo "carpeta: $(pwd -P)"
echo "##### archivos"; find -L . -type f \( -name '*.php' -o -name '*.css' -o -name '*.js' -o -name '.htaccess' -o -name '*.html' \) -not -path '*/vendor/*' -not -path '*/cache/*' -not -path '*/node_modules/*' -printf '%s %TY-%Tm-%Td %p\n' | sort -k3 | head -80
s=0
L=$(mktemp); find -L . -maxdepth 3 -type f \( -name '*.php' -o -name '*.css' -o -name '.htaccess' \) -not -path '*/vendor/*' -not -path '*/cache/*' | sort > "$L"
while IFS= read -r f <&3; do
  case $f in *config*|*credencial*|*secret*|*admin*|*login*|*instala*|*cron*|*import*|*backup*|*.bak*|*respaldo*|*old*) echo "##### $f (no se muestra)"; continue;; esac
  n=$(wc -c < "$f"); if [ $((s + n)) -gt 170000 ]; then echo "##### $f (muy largo, no se muestra: $n)"; continue; fi
  s=$((s + n)); echo "##### $f"; php "$T" "$f"
done 3< "$L"; rm -f "$L"
echo "=== FIN: no se cambio nada ==="
