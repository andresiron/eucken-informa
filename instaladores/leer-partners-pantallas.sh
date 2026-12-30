#!/bin/bash
# Solo lee: muestra el codigo de las pantallas de Eucken Partners. No cambia nada, no abre la base de datos y tapa claves y correos.
D=${D:-~/domains/revistaeucken.com}; P=$D/public_html/partners; A=$D/eucken_partners_app
[ -f "$P/index.php" ] && [ -d "$A/app" ] || { echo "No se encontro el programa de afiliados"; exit 1; }
T=$(mktemp) || exit 1; trap 'rm -f "$T"' EXIT
cat > "$T" <<'X'
<?php
[$_, $f, $solo] = $argv + [2 => ''];
$t = file_get_contents($f);
if ($solo !== '') { // solo las funciones pedidas, nunca el archivo entero
    $k = token_get_all($t); $o = ''; $n = count($k);
    $s = fn($x) => is_array($x) ? $x[1] : $x;
    for ($i = 0; $i < $n; $i++) {
        if (!is_array($k[$i]) || $k[$i][0] !== T_FUNCTION) continue;
        $j = $i + 1; while ($j < $n && is_array($k[$j]) && $k[$j][0] === T_WHITESPACE) $j++;
        if (!in_array($s($k[$j]), explode(',', $solo), true)) continue;
        $c = 0; for ($j = $i; $j < $n; $j++) { $x = $s($k[$j]); $o .= $x; if ($x === '{' || $x === '${' || (is_array($k[$j]) && $k[$j][0] === T_CURLY_OPEN)) $c++; if ($x === '}' && --$c === 0) break; }
        $o .= "\n";
    }
    $t = $o;
}
$t = preg_replace('/[\w.%+-]+@[A-Za-z0-9-]+\.[A-Za-z.]{2,}/', '(correo)', $t);
$t = preg_replace('/((?:pass(?:word|wd)?|secret|token|api_?key|clave|pepper|salt)[\'"\]]*\s*(?:=>|=|,)\s*)([\'"])(?=[^\'"<>]{6,}\2)[^\'"<>]+\2/i', '$1$2(oculto)$2', $t);
$t = preg_replace('/\b[A-Fa-f0-9]{24,}\b/', '(oculto)', $t);
echo rtrim($t), "\n";
X
ver(){ echo "##### $1"; php "$T" "$2" "${3:-}"; }
echo "=== PANTALLAS DE EUCKEN PARTNERS (solo lectura) ==="
echo "##### archivos"; (cd "$A" && find . -type f -name '*.php' -printf '%s %p\n' | sort -k2)
ver bootstrap-funciones "$A/app/bootstrap.php" layout,e,csrf,verify_csrf,redirect,require_user,require_admin
ver style.css "$P/assets/style.css"
ver index.php "$P/index.php"
for f in affiliate_profile affiliate_referrals admin_payments password_recovery_pages; do [ -f "$A/app/$f.php" ] && ver "$f.php" "$A/app/$f.php"; done
echo "=== FIN: no se cambio nada ==="
