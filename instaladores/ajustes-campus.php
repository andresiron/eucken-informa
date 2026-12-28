<?php
// Corrige el inicio de sesion sin sodium, la hora de Ecuador y el remitente de los correos del curso.
if (PHP_SAPI !== 'cli') exit;
define('CLI_SCRIPT', true);
$raiz = getenv('W') ?: getenv('HOME') . '/domains/revistaeucken.com/public_html';
require($raiz . '/capacitacioneseucken/config.php');
echo "=== AJUSTES\n";
if (array_key_exists('rememberusername', $CFG->config_php_settings ?? [])) echo "NOTA: rememberusername esta fijo en config.php\n";
set_config('rememberusername', 0);
echo 'inicio de sesion: ', (int)$DB->get_field('config', 'value', ['name' => 'rememberusername']) === 0 ? 'corregido' : 'ERROR', "\n";
set_config('timezone', 'America/Guayaquil');
core_date::set_default_server_timezone();
$otra = $DB->count_records_select('user', "deleted = 0 AND timezone <> '99'");
echo 'hora del campus: ', userdate(time(), '%H:%M', 'America/Guayaquil'), ' (Ecuador)', $otra ? " | cuentas con otra zona propia: $otra" : '', "\n";
$f = $CFG->dirroot . '/local/euckencurso/classes/pagos.php';
$s = (string)file_get_contents($f);
if (strpos($s, "'Revista Eucken', 'Tu acceso") !== false) echo "remitente: ya estaba corregido\n";
else {
    $n = str_replace('\core_user::get_noreply_user()', "'Revista Eucken'", $s, $c);
    $t = tempnam(sys_get_temp_dir(), 'e');
    file_put_contents($t, $n);
    exec(escapeshellarg(PHP_BINARY) . ' -n -l ' . escapeshellarg($t) . ' 2>&1', $x, $mal);
    if ($c === 2 && !$mal) { file_put_contents($f, $n); echo "remitente: Revista Eucken\n"; } else echo "remitente: no se cambio ($c)\n";
    unlink($t);
}
purge_all_caches();
echo "=== PAYPHONE\n";
$g = get_config('local_euckencurso');
echo 'estado: ', $g->estado ?? '-', ' | token: ', empty($g->token) ? 'falta' : 'guardado', ' | storeid: ', empty($g->storeid) ? 'falta' : 'guardado', "\n";
$c = new curl(['cache' => false]); $c->setopt(['CURLOPT_TIMEOUT' => 30]);
$c->get($CFG->wwwroot . '/login/index.php');
echo 'pagina de ingreso: HTTP ', $c->get_info()['http_code'] ?? '-', "\n";
$ult = (int)get_config('tool_task', 'lastcronstart');
echo 'tareas automaticas: ultima ejecucion hace ', $ult ? round((time() - $ult) / 60) : '?', " minutos\n=== FIN\n";
