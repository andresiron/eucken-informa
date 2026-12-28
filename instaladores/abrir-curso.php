<?php
// Aviso antes de pagar, precio de $40 y apertura del pago con tarjeta al publico.
if (PHP_SAPI !== 'cli') exit;
define('CLI_SCRIPT', true);
$raiz = getenv('W') ?: getenv('HOME') . '/domains/revistaeucken.com/public_html';
require($raiz . '/capacitacioneseucken/config.php');
require_once($CFG->libdir . '/filelib.php');
$P = 'local_euckencurso';
echo "=== AVISO ANTES DE PAGAR\n";
$f = $CFG->dirroot . '/local/euckencurso/inscripcion.php'; $s = (string)file_get_contents($f);
$a = '<a class="b" href="\' . s($r->payWithCard) . \'">Pagar con tarjeta</a>';
$b = '<div class="av"><strong>La verificación de tu tarjeta puede tardar unos minutos.</strong> Ten cerca tu celular, por si tu banco te envía un código. No cierres ni actualices la página y no pagues dos veces. Si usas un bloqueador de anuncios, desactívalo antes de pagar.</div>' . $a;
if (strpos($s, 'La verificación de tu tarjeta') !== false) echo "ya estaba puesto\n";
else {
    $n = str_replace($a, $b, $s, $k); $ok = false;
    try { token_get_all($n, TOKEN_PARSE); $ok = $k === 1; } catch (ParseError $e) {}
    if ($ok) file_put_contents($f, $n);
    echo $ok ? "agregado\n" : "no se pudo agregar\n";
}
set_config('authloginviaemail', 1);
echo "=== APERTURA\n";
$real = $DB->record_exists_select('local_euckencurso_pedido', "medio = 'payphone' AND estado = 'pagado' AND userid > 0");
if (($argv[1] ?? '') !== 'abrir') echo "no se abrio al publico: usted respondio que PayPhone no esta en Produccion\n";
else if (!get_config($P, 'token') || !$real) echo "no se abrio: falta el Token o una compra de prueba completa\n";
else { set_config('precio', '40', $P); set_config('estado', 'activo', $P); }
purge_all_caches();
$g = get_config($P);
echo 'precio: $', $g->precio, ' | estado: ', $g->estado, "\n";
$v = function (string $u) { $c = new curl(['cache' => false]); $r = $c->get($u, null, ['CURLOPT_TIMEOUT' => 40, 'CURLOPT_FOLLOWLOCATION' => 1]); return [(int)($c->get_info()['http_code'] ?? 0), (string)$r]; };
[$h, $r] = $v($CFG->wwwroot . '/local/euckencurso/inscripcion.php');
echo "formulario sin iniciar sesion: HTTP $h | campos: ", strpos($r, 'id="correo2"') ? 'si' : 'no', ' | precio $40: ', strpos($r, '<b>$40</b>') ? 'si' : 'no', "\n";
[$h, $r] = $v((getenv('V') ?: 'https://euckentesis.revistaeucken.com') . '/cursos/redaccion-articulos-cientificos.php?v=' . time());
echo "pagina de venta: HTTP $h | boton: ", preg_match('/Pagar e inscribirme|Inscribirme por WhatsApp/', $r, $m) ? $m[0] : '-', "\n";
$l = (int)get_config('tool_task', 'lastcronstart');
$mi = $l ? (int)round((time() - $l) / 60) : -1;
echo "tareas automaticas: ultima ejecucion hace $mi minutos", $mi < 0 || $mi > 15 ? ' (FALTA programarlas en hPanel)' : ' (funcionan)', "\n=== FIN\n";
