(
cd ~/domains/revistaeucken.com/public_html/euckentesis || exit
export R=~/respaldos-tesis/$(date +%Y%m%d-%H%M%S)
mkdir -p "$R" || exit
cat > /tmp/eucken_p.php <<'PHP'
<?php
// Agrega la tarjeta de la matriz de consistencia despues de la de coherencia, en la portada.
$id = (int) get_option('page_on_front');
$n = 0;
$poner = function ($t) use (&$n) {
  if (strpos($t, 'matriz-consistencia.php') !== false) return $t;
  return preg_replace_callback('~<a\b[^>]*coherencia-investigacion\.php[^>]*>(?:(?!</a>).)*</a>~s', function ($m) use (&$n) {
    if ($n > 0 || strpos($m[0], '<h3') === false) return $m[0];
    $n++;
    $c = str_replace('coherencia-investigacion.php', 'matriz-consistencia.php', $m[0]);
    $c = preg_replace('~(<h3[^>]*>).*?(</h3>)~s', '${1}Matriz de consistencia${2}', $c);
    $c = preg_replace('~(<p[^>]*>).*?(</p>)~s', '${1}Arma la tabla de tu investigación y cópiala.${2}', $c);
    return $m[0] . $c;
  }, $t);
};
$recorrer = function ($x) use (&$recorrer, $poner) {
  if (is_array($x)) return array_map($recorrer, $x);
  return is_string($x) ? $poner($x) : $x;
};
$dir = getenv('R');
$post = get_post($id);
$el = get_post_meta($id, '_elementor_data', true);
file_put_contents("$dir/portada-$id.json", json_encode(['content' => $post->post_content, 'elementor' => $el]));
$cont = $poner($post->post_content);
if ($n > 0) {
  global $wpdb;
  $wpdb->update($wpdb->posts, ['post_content' => $cont], ['ID' => $id]);
  clean_post_cache($id);
  echo "Tarjeta agregada en el contenido de la pagina\n";
}
$n1 = $n; $n = 0;
$d = is_string($el) ? json_decode($el, true) : null;
if (is_array($d)) {
  $d2 = $recorrer($d);
  if ($n > 0) {
    update_post_meta($id, '_elementor_data', wp_slash(wp_json_encode($d2)));
    delete_post_meta($id, '_elementor_element_cache');
    echo "Tarjeta agregada en Elementor\n";
  }
}
if ($n1 + $n === 0) {
  global $wpdb;
  echo "Sin cambios. Lugares donde aparece:\n";
  foreach ($wpdb->get_results("SELECT m.post_id, m.meta_key, p.post_type FROM $wpdb->postmeta m JOIN $wpdb->posts p ON p.ID = m.post_id WHERE m.meta_value LIKE '%coherencia-investigacion%' AND p.post_type <> 'revision'") as $r) echo "  meta $r->post_id $r->post_type $r->meta_key\n";
  foreach ($wpdb->get_results("SELECT ID, post_type, post_status FROM $wpdb->posts WHERE post_content LIKE '%coherencia-investigacion%' AND post_type <> 'revision'") as $r) echo "  post $r->ID $r->post_type $r->post_status\n";
  foreach ($wpdb->get_col("SELECT option_name FROM $wpdb->options WHERE option_value LIKE '%coherencia-investigacion%'") as $r) echo "  opcion $r\n";
}
do_action('litespeed_purge_all');
PHP
wp eval-file /tmp/eucken_p.php 2>&1 | grep -v '^PHP ' | tail -n 20
rm -f /tmp/eucken_p.php
sleep 3
h=$(curl -sL -A "Mozilla/5.0" --max-time 30 -w '\nHTTP %{http_code}' "https://euckentesis.revistaeucken.com/?v=$(date +%s)")
echo "--- portada: $(tail -n 1 <<<"$h") | tarjetas: $(grep -o 'class="resource-card"' <<<"$h" | wc -l) | matriz: $(grep -o 'herramientas/matriz-consistencia.php' <<<"$h" | wc -l) | completa: $(grep -c '</html>' <<<"$h")"
echo "Respaldo: $R"
echo "=== REVISTA (solo lectura)"
cd ../indes/plugins/generic/euckenCertificados || exit
sed -n '1,170p' classes/editorial/EditorialPublicDisplay.php
echo "=== DONDE SE USA"
grep -rn 'EditorialPublicDisplay\|Templates::Article' --include='*.php' . | cut -c1-220 | head -n 20
echo "=== FIN"
)
