#!/bin/bash
# Solo lee: muestra como esta armado partners.revistaeucken.com. No cambia nada y oculta claves y correos.
D=~/domains/revistaeucken.com/public_html
P=${1:-$D/partners}
echo "=== EUCKEN PARTNERS (solo lectura) ==="
[ -d "$P" ] || { echo "No existe $P"; ls "$D"; exit 1; }
tapa(){ grep -viE 'pass(word|wd)?["'"'"' ]*(=>|=|,)|secret|api_?key|smtp|token *=> *|DB_|dsn|mysql:' | sed -E 's/[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[a-z]{2,}/(correo)/g; s/[A-Fa-f0-9]{24,}/(oculto)/g' | cut -c1-260; }
cd "$P" || exit 1
echo "carpeta: $(pwd -P)"
echo "--- archivos"; find -L . -type f -not -path './vendor/*' -not -path './node_modules/*' -printf '%s %TY-%Tm-%Td %p\n' 2>/dev/null | sort -k3 | head -90
echo "--- .htaccess"; [ -f .htaccess ] && tapa < .htaccess | head -40
echo "--- index.php"; [ -f index.php ] && tapa < index.php | head -170
echo "--- reglas de comision"; grep -rniE 'comisi|commission|0\.10' --include=*.php --exclude-dir=vendor . 2>/dev/null | tapa | head -40
echo "--- condiciones"; grep -rnilE 'condiciones|terms' --include=*.php --exclude-dir=vendor . 2>/dev/null | head
echo "=== FIN: no se cambio nada ==="
