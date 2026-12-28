<?php
// El campus envia con la cuenta de correo de la revista. Comprueba antes de guardar y vuelve atras si falla. Nunca muestra claves.
if (PHP_SAPI !== 'cli') exit;
define('CLI_SCRIPT', true);
$raiz = getenv('W') ?: getenv('HOME') . '/domains/revistaeucken.com/public_html';
require($raiz . '/capacitacioneseucken/config.php');
$para = $argv[1] ?? '';
if (!validate_email($para)) { echo "Correo no valido\n"; exit(1); }
$o = @parse_ini_file($raiz . '/indes/config.inc.php', true, INI_SCANNER_RAW)['email'] ?? [];
$q = fn($k) => trim((string)($o[$k] ?? ''), "\"' ");
if (!$q('smtp_server') || !validate_email($q('smtp_username')) || !$q('smtp_password')) { echo "La revista no tiene una cuenta SMTP completa: no se cambio nada\n"; exit(1); }
$pt = (int)$q('smtp_port') ?: 465;
$n = ['smtphosts' => $q('smtp_server') . ':' . $pt, 'smtpsecure' => in_array($q('smtp_auth'), ['ssl', 'tls'], true) ? $q('smtp_auth') : ($pt === 465 ? 'ssl' : 'tls'), 'smtpauthtype' => 'LOGIN', 'smtpuser' => $q('smtp_username'), 'smtppass' => $q('smtp_password'), 'noreplyaddress' => $q('smtp_username')];
$v = []; foreach ($n as $k => $x) { $v[$k] = $DB->get_field('config', 'value', ['name' => $k]); set_config($k, $x); }
$volver = function () use ($v) { foreach ($v as $k => $x) $x === false ? unset_config($k) : set_config($k, $x); };
$u = clone get_admin(); $u->id = -99; $u->email = $para; $u->mailformat = 0; $u->emailstop = 0;
$ok = email_to_user($u, core_user::get_noreply_user(), 'Prueba C del campus Eucken', "Prueba C. El campus ya envia con la cuenta de la revista.");
if (!$ok) { $volver(); echo "El servidor no acepto el envio: se dejo todo como estaba\n"; exit(1); }
echo "Campus: envia desde {$n['noreplyaddress']} por {$n['smtphosts']}\nprueba C: el servidor la acepto\n";
$oc = fn($c) => preg_replace('/^(.{2})[^@]*/', '$1***', $c);
$f = new ReflectionMethod(\local_euckencurso\pagos::class, 'escribir'); $f->setAccessible(true);
foreach ($DB->get_records_select('local_euckencurso_pedido', "estado = 'pagado' AND userid > 0 AND timecreated > ?", [time() - 3 * DAYSECS]) as $p) {
    $x = $DB->get_record('user', ['id' => $p->userid, 'deleted' => 0, 'suspended' => 0]);
    if (!$x) continue;
    if (is_siteadmin($x)) { echo 'pedido de ', $oc($p->correo), ": es su propia cuenta de administrador, no sirve como estudiante de prueba\n"; continue; }
    if ($x->lastlogin || $x->currentlogin) { echo 'pedido de ', $oc($p->correo), ": ya entro al campus, no se reenvia\n"; continue; }
    $DB->delete_records('user_password_resets', ['userid' => $x->id]);
    echo 'bienvenida reenviada a ', $oc($x->email), ': ', $f->invoke(null, $x, (int)$p->cuentanueva) ? 'aceptada' : 'FALLO', "\n";
}
echo "=== FIN\n";
