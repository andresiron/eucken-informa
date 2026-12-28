<?php
// Guarda el Token de PayPhone (llega por la entrada, nunca se muestra), activa el modo Prueba y comprueba la conexion.
if (PHP_SAPI !== 'cli') exit;
define('CLI_SCRIPT', true);
$raiz = getenv('W') ?: getenv('HOME') . '/domains/revistaeucken.com/public_html';
require($raiz . '/capacitacioneseucken/config.php');
require_once($CFG->libdir . '/filelib.php');
$P = 'local_euckencurso';
$t = trim(preg_replace('/^\xEF\xBB\xBF/', '', (string)stream_get_contents(STDIN)));
$t = trim(preg_replace('/^bearer\s+/i', '', $t), "\"' \t\r\n");
echo "=== PAYPHONE\n";
if ($t === '') {
    echo 'no se escribio un Token: se usa el que esta guardado (', get_config($P, 'token') ? 'si hay' : 'no hay', ")\n";
} else if (strlen($t) < 40 || !preg_match('/^[\x21-\x7E]+$/', $t)) {
    echo 'lo que se pego no parece un Token (', strlen($t), " caracteres): no se guardo\n=== FIN\n"; exit(1);
}
$t = $t !== '' ? $t : (string)get_config($P, 'token');
if ($t === '') { echo "=== FIN\n"; exit(1); }
$c = new curl();
$c->setHeader(['Authorization: Bearer ' . $t, 'Content-Type: application/json', 'Accept: application/json']);
$b = (int)round(4000 / 1.15);
$d = ['amount' => 4000, 'amountWithoutTax' => 0, 'amountWithTax' => $b, 'tax' => 4000 - $b, 'currency' => 'USD', 'clientTransactionId' => 'PRB-' . date('ymdHis'), 'reference' => 'Comprobacion de conexion', 'lang' => 'es', 'responseUrl' => $CFG->wwwroot . '/local/euckencurso/respuesta.php'];
if ($s = get_config($P, 'storeid')) $d['storeId'] = $s;
$r = $c->post((get_config($P, 'api') ?: 'https://pay.payphonetodoesposible.com/api') . '/button/Prepare', json_encode($d), ['CURLOPT_TIMEOUT' => 30]);
$j = json_decode((string)$r); $h = $c->get_info()['http_code'] ?? 0;
if (is_object($j) && !empty($j->payWithCard)) {
    set_config('token', $t, $P); set_config('estado', 'prueba', $P);
    echo "PayPhone acepto el Token\nguardado en el campus, en modo Prueba\n";
} else {
    $m = is_object($j) ? ($j->message ?? '') . ' ' . ($j->errors[0]->errorDescriptions[0] ?? '') : ($c->get_errno() ? $c->error : substr(strip_tags((string)$r), 0, 200));
    echo "PayPhone NO acepto la conexion: HTTP $h ", trim(str_replace($t, '***', $m)), "\nno se guardo nada\n";
}
// En modo Prueba, el formulario ofrece entrar a quien administra.
$f = $CFG->dirroot . '/local/euckencurso/inscripcion.php'; $s = (string)file_get_contents($f);
if (strpos($s, 'euckenadmin') === false) {
    $n = str_replace("if (!pagos::abierto()) {\n", "if (!pagos::abierto()) {\n    if (pagos::conf('estado') === 'prueba' && !isloggedin()) { // euckenadmin\n        \$SESSION->wantsurl = \$PAGE->url->out(false);\n        \$resumen .= '<p class=\"av\">El pago con tarjeta está en prueba. <a href=\"' . new moodle_url('/login/index.php') . '\">Entrar como administrador</a></p>';\n    }\n", $s, $k);
    try { token_get_all($n, TOKEN_PARSE); if ($k === 1) file_put_contents($f, $n); } catch (ParseError $e) {}
}
purge_all_caches();
$g = get_config($P);
echo 'estado: ', $g->estado, ' | token: ', empty($g->token) ? 'falta' : 'guardado', "\n=== FIN\n";
