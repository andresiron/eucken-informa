#!/bin/bash
# Solo lee: junta el codigo y el texto de las paginas de Eucken Contadores. No cambia nada del sitio y tapa claves.
. ~/.bash_profile >/dev/null 2>&1
E=${E:-~/domains/revistaeucken.com/public_html/contadores}; U=${U:-https://contadores.revistaeucken.com}
[ -f "$E/wp-config.php" ] || { echo "No se encontro Eucken Contadores"; exit 1; }
T=$(mktemp -d ~/leer-tmp.XXXXXX) || exit 1; trap 'rm -rf "$T"' EXIT; mkdir "$T/d"
wp() { command wp "$@" --allow-root --skip-plugins --skip-themes 2>/dev/null; }
cat > "$T/tapa.php" <<'X'
<?php
$t = (string)file_get_contents($argv[1]);
$t = preg_replace('/((?:pass(?:word|wd)?|secret|token|api_?key|apikey|clave|salt|dsn|db_[a-z]+)[\'"\]\)]*\s*(?:=>|=|,|:)\s*)([\'"])(?=[^\'"<>\s]{6,}\2)[^\'"<>\s]+\2/i', '$1$2(oculto)$2', $t);
$t = preg_replace('/\b(?:AIza|sk-|sk_|pk_|ghp_|github_pat_|xox)[\w-]{10,}/', '(oculto)', $t);
$t = preg_replace('/data:[a-z\/+;-]+base64,[A-Za-z0-9+\/=]{200,}/', '(imagen)', $t);
file_put_contents($argv[2], $t);
X
cat > "$T/pag.php" <<'X'
<?php
$o = [];
foreach (get_posts(['post_type' => 'page', 'post_status' => 'publish', 'numberposts' => -1, 'orderby' => 'ID', 'order' => 'ASC']) as $p)
    $o[] = ['id' => $p->ID, 'ruta' => get_page_uri($p), 'titulo' => $p->post_title, 'plantilla' => get_post_meta($p->ID, '_wp_page_template', true), 'claves' => array_values(array_diff(array_keys(get_post_meta($p->ID)), ['_edit_lock', '_edit_last'])), 'texto' => $p->post_content];
file_put_contents(getenv('SAL'), json_encode($o, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES | JSON_INVALID_UTF8_SUBSTITUTE));
file_put_contents(getenv('SAL') . '.css', (string)wp_get_custom_css());
X
echo "=== EUCKEN CONTADORES: LECTURA (no cambia nada) ==="
cd "$E" || exit 1
for f in calculadoras cookies analytics adsense seo-base; do [ -f "wp-content/mu-plugins/eucken-$f.php" ] && php "$T/tapa.php" "wp-content/mu-plugins/eucken-$f.php" "$T/d/eucken-$f.php"; done
SAL="$T/pag.json" wp eval-file "$T/pag.php"
[ -s "$T/pag.json" ] && { php "$T/tapa.php" "$T/pag.json" "$T/d/paginas.json"; php "$T/tapa.php" "$T/pag.json.css" "$T/d/personal.css"; }
for p in calculadoras calculadoras/sueldo-neto calculadoras/decimo-tercero politica-de-privacidad; do
  c=$(curl -sL -A "Mozilla/5.0" --max-time 40 -o "$T/h" -w '%{http_code}' "$U/$p/"); n=vista-$(basename $p).html; php "$T/tapa.php" "$T/h" "$T/d/$n"; echo "$p: HTTP $c, $(wc -c < "$T/h") letras"
done
echo "paginas publicadas: $(grep -o '"ruta":' "$T/d/paginas.json" 2>/dev/null | wc -l)"
(cd "$T/d" && wc -c *; tar cf - * | (xz -9 2>/dev/null || gzip -9) > "$T/p")
echo "suma: $(sha256sum < "$T/p" | cut -c1-16) | paquete: $(wc -c < "$T/p")"
echo "INICIO-PAQUETE"; base64 -w 100 "$T/p"; echo "FIN-PAQUETE"
echo "=== FIN: no se cambio nada ==="
