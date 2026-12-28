<?php
// Muestra la cuenta principal de administrador y crea un enlace de un solo uso para cambiar su clave. Uso: php admin-campus.php [CORREO]
if (PHP_SAPI !== 'cli') exit;
define('CLI_SCRIPT', true);
require((getenv('M') ?: getenv('HOME') . '/domains/revistaeucken.com/public_html/capacitacioneseucken') . '/config.php');
require_once($CFG->dirroot . '/login/lib.php');
$a = get_admin();
$n = trim(core_text::strtolower($argv[1] ?? ''));
if ($n !== '' && $n !== core_text::strtolower($a->email)) {
    if (!validate_email($n)) { echo "NOTA El correo no es valido: se dejo el anterior\n"; }
    else if ($DB->record_exists_select('user', $DB->sql_equal('email', ':e', false) . ' AND deleted = 0 AND id <> :i', ['e' => $n, 'i' => $a->id])) { echo "NOTA Otra cuenta ya usa ese correo: se dejo el anterior\n"; }
    else { $DB->update_record('user', (object)['id' => $a->id, 'email' => $n, 'timemodified' => time()]); $a->email = $n; echo "NOTA Correo del administrador actualizado\n"; }
}
if (!is_internal_auth($a->auth) || $a->suspended) { echo "NOTA La cuenta usa otro tipo de acceso o esta suspendida: avise a Claude\n"; exit(1); }
$DB->delete_records('user_password_resets', ['userid' => $a->id]);
$r = core_login_generate_password_reset($a);
echo "USUARIO $a->username\nCORREO $a->email\nADMINISTRADORES ", count(get_admins()), "\nENLACE ", (new moodle_url('/login/forgot_password.php', ['token' => $r->token]))->out(false), "\n";
