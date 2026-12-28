<?php
// Diagnostico del correo del campus. No cambia nada; envia hasta dos mensajes de prueba al correo indicado. Nunca muestra claves.
if (PHP_SAPI !== 'cli') exit;
define('CLI_SCRIPT', true);
$raiz = getenv('W') ?: getenv('HOME') . '/domains/revistaeucken.com/public_html';
require($raiz . '/capacitacioneseucken/config.php');
$para = $argv[1] ?? '';
if (!validate_email($para)) { echo "Correo no valido\n"; exit(1); }
$si = fn($v) => $v ? 'si' : 'no';
echo "=== AJUSTES DEL CAMPUS\n";
echo 'envios detenidos: ', $si(!empty($CFG->noemailever)), ' | desviados: ', $si(!empty($CFG->divertallemailsto)), ' | SMTP: ', $CFG->smtphosts ?: 'no configurado', ' | usuario SMTP: ', $CFG->smtpuser ?? '' ?: '-', "\n";
echo 'remitente: ', core_user::get_noreply_user()->email, ' | soporte: ', $CFG->supportemail ?? '' ?: '-', ' | mail() de PHP disponible: ', $si(function_exists('mail')), ' | sendmail: ', ini_get('sendmail_path') ?: '-', "\n";
echo "=== CUENTAS\n";
$a = get_admin(); $oc = fn($c) => preg_replace('/^(.{2})[^@]*/', '$1***', $c);
echo 'administrador: ', $a->username, ' ', $oc($a->email), ' | ha entrado: ', $si($a->lastlogin || $a->currentlogin), "\n";
foreach ($DB->get_records('local_euckencurso_pedido', null, 'id DESC', '*', 0, 5) as $p) echo 'pedido ', date('d/m H:i', $p->timecreated), ' ', $oc($p->correo), ' ', $p->medio, ' ', $p->estado, ' acceso: ', $si($p->userid), $p->nota ? " nota: $p->nota" : '', "\n";
echo "=== DOMINIO\n";
foreach (['revistaeucken.com', 'capacitacioneseucken.revistaeucken.com'] as $d) {
    $mx = array_column(@dns_get_record($d, DNS_MX) ?: [], 'target');
    $spf = array_values(array_filter(array_column(@dns_get_record($d, DNS_TXT) ?: [], 'txt'), fn($t) => stripos($t, 'v=spf1') === 0));
    $dm = array_column(@dns_get_record("_dmarc.$d", DNS_TXT) ?: [], 'txt');
    echo "$d | MX: ", implode(', ', $mx) ?: 'no', ' | SPF: ', $spf[0] ?? 'no', ' | DMARC: ', $dm[0] ?? 'no', "\n";
}
$probar = function (string $n, callable $conf, string $de) use ($para) {
    $reg = '';
    try {
        $m = get_mailer(); $conf($m);
        $m->SMTPDebug = 1; $m->Debugoutput = function ($s) use (&$reg) { $reg .= trim($s) . "\n"; };
        $m->Timeout = 20; $m->setFrom($de, 'Campus Eucken', false); $m->Sender = $de; $m->addAddress($para);
        $m->Subject = "Prueba $n del campus Eucken"; $m->Body = "Prueba $n. Si lees este mensaje, dile a Claude que llego la prueba $n."; $m->isHTML(false);
        $ok = $m->send(); $er = $m->ErrorInfo;
    } catch (Throwable $e) { $ok = false; $er = $e->getMessage(); }
    echo "prueba $n desde $de: ", $ok ? 'el servidor la acepto' : 'FALLO: ' . trim($er), "\n";
    if (!$ok) foreach (array_slice(array_filter(explode("\n", $reg), fn($l) => preg_match('/^(SERVER -> CLIENT|SMTP ERROR|.*rror)/', $l)), -4) as $l) echo '   ', substr($l, 0, 200), "\n";
};
echo "=== PRUEBAS DE ENVIO\n";
$probar('A', fn($m) => null, core_user::get_noreply_user()->email);
$o = @parse_ini_file($raiz . '/indes/config.inc.php', true, INI_SCANNER_RAW)['email'] ?? [];
$q = fn($k) => trim((string)($o[$k] ?? ''), "\"' ");
echo 'correo de la revista: ', $q('default') ?: '-', ' | servidor: ', $q('smtp_server') ?: '-', ':', $q('smtp_port') ?: '-', ' ', $q('smtp_auth'), ' | cuenta: ', $q('smtp_username') ?: '-', "\n";
if ($q('smtp_server') && $q('smtp_username') && $q('smtp_password')) {
    $probar('B', function ($m) use ($q) {
        $m->isSMTP(); $m->Host = $q('smtp_server'); $m->Port = (int)$q('smtp_port') ?: 465; $m->SMTPAuth = true;
        $m->Username = $q('smtp_username'); $m->Password = $q('smtp_password');
        $m->SMTPSecure = in_array($q('smtp_auth'), ['ssl', 'tls'], true) ? $q('smtp_auth') : ($m->Port === 465 ? 'ssl' : 'tls');
    }, $q('smtp_username'));
} else echo "prueba B: la revista no tiene una cuenta SMTP que se pueda probar\n";
echo "=== FIN\n";
