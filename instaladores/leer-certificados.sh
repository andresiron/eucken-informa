# Solo lee: muestra como esta hecha la pagina de certificados de la revista, sin claves ni datos de personas
cd ~/domains/revistaeucken.com/public_html/indes || exit
echo "=== ARCHIVOS"; grep -rlIiE "verificar-certificado|EUC-ACP" --include=*.php --include=*.tpl --include=*.js --include=*.inc . 2>/dev/null | grep -v "/cache/" | xargs -r ls -la
echo "=== PARECIDOS"; ls -la | grep -iE "cert|verif"
echo "=== PAGINA"; grep -viE "passw|clave|secret" verificar-certificado.php
T=$(mktemp); cat > "$T" <<'PHP'
<?php
$c = parse_ini_file('config.inc.php', true, INI_SCANNER_RAW)['database'];
$q = fn($v) => trim($v, "\"' ");
$d = new mysqli($q($c['host']), $q($c['username']), $q($c['password']), $q($c['name']));
$r = $d->query("SELECT TABLE_NAME t, COLUMN_NAME c, COLUMN_TYPE y, IS_NULLABLE n FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME LIKE '%cert%' ORDER BY 1, ORDINAL_POSITION");
$t = [];
foreach ($r as $f) { $t[$f['t']][] = "{$f['c']} {$f['y']} " . ($f['n'] === 'YES' ? 'null' : ''); }
foreach ($t as $n => $k) echo "$n: ", $d->query("SELECT COUNT(*) FROM `$n`")->fetch_row()[0], " registros\n   ", implode("\n   ", $k), "\n";
PHP
echo "=== TABLAS"; php "$T" 2>&1 | grep -v "Stack trace\|^#"; rm -f "$T"; echo "=== FIN DE LECTURA"
