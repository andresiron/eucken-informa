<?php
// Crea el curso (oculto) con los modulos 0 y 1 en Moodle 5.1. Uso: php cargar.php RUTA_MOODLE CARPETA_MATERIALES
define('CLI_SCRIPT', true);
[$x, $raiz, $mat] = $argv;
require($raiz . '/config.php');
require_once($CFG->dirroot . '/course/lib.php');
require_once($CFG->dirroot . '/course/modlib.php');
require_once($CFG->dirroot . '/mod/quiz/locallib.php');
require_once($CFG->libdir . '/questionlib.php');
require_once($CFG->libdir . '/resourcelib.php');
require_once($CFG->dirroot . '/lib/gradelib.php');
require_once($CFG->dirroot . '/question/format.php');
require_once($CFG->dirroot . '/question/format/xml/format.php');
require_once($CFG->dirroot . '/grade/grading/lib.php');
require_once($CFG->dirroot . '/grade/grading/form/rubric/lib.php');
\core\session\manager::set_user(get_admin());
global $DB, $USER;
const CORTO = 'ART-CIENTIFICO';
if ($c = $DB->get_record('course', ['shortname' => CORTO])) { echo "El curso ya existe: {$CFG->wwwroot}/course/view.php?id={$c->id}\n"; exit(0); }
foreach (['modulo-0.mp4', 'modulo-1.mp4', 'modulo-0.vtt', 'modulo-1.vtt', 'infografia-modulo-1.png', 'infografia-modulo-1.pdf'] as $f) if (!is_file("$mat/$f")) { echo "Falta el archivo $f\n"; exit(1); }
$D = json_decode(file_get_contents(__DIR__ . '/contenido.json'), true);
if (!$D) { echo "No se pudo leer el contenido\n"; exit(1); }
set_config('enablecompletion', 1);
set_debugging(DEBUG_NORMAL, false);

$cat = $DB->get_field('course_categories', 'id', ['idnumber' => 'eucken-cursos']) ?: core_course_category::create(['name' => 'Cursos Eucken', 'idnumber' => 'eucken-cursos', 'parent' => 0])->id;
$curso = create_course((object)['category' => $cat, 'fullname' => 'Del problema al artículo científico', 'shortname' => CORTO, 'summary' => $D['resumen'], 'summaryformat' => FORMAT_HTML, 'format' => 'topics', 'numsections' => 1, 'enablecompletion' => 1, 'visible' => 0, 'lang' => '', 'startdate' => usergetmidnight(time()), 'enddate' => 0, 'showgrades' => 1, 'newsitems' => 0]);
foreach ($D['secciones'] as $n => $s) course_update_section($curso, $DB->get_record('course_sections', ['course' => $curso->id, 'section' => $n]), ['name' => $s['nombre'], 'summary' => $s['resumen'], 'summaryformat' => FORMAT_HTML]);

$crear = function (string $tipo, int $sec, string $nombre, array $mas) use ($curso, $DB) {
    $m = (object)($mas + ['modulename' => $tipo, 'module' => $DB->get_field('modules', 'id', ['name' => $tipo], MUST_EXIST), 'section' => $sec, 'name' => $nombre, 'visible' => 1, 'visibleoncoursepage' => 1, 'cmidnumber' => '', 'groupmode' => 0, 'groupingid' => 0, 'intro' => '', 'introformat' => FORMAT_HTML, 'availability' => null, 'completion' => COMPLETION_TRACKING_AUTOMATIC, 'completionview' => 0, 'completionexpected' => 0, 'completionunlocked' => 1, 'tags' => []]);
    return add_moduleinfo($m, $curso);
};
$pagina = function (int $sec, array $p) use ($crear, $mat, $USER, $DB) {
    $draft = file_get_unused_draft_itemid(); $fs = get_file_storage(); $uc = context_user::instance($USER->id);
    foreach ($p['archivos'] ?? [] as $f) $fs->create_file_from_pathname(['contextid' => $uc->id, 'component' => 'user', 'filearea' => 'draft', 'itemid' => $draft, 'filepath' => '/', 'filename' => $f], "$mat/$f");
    $m = $crear('page', $sec, $p['nombre'], ['page' => ['itemid' => $draft, 'text' => $p['html'], 'format' => FORMAT_HTML], 'content' => $p['html'], 'contentformat' => FORMAT_HTML, 'display' => RESOURCELIB_DISPLAY_OPEN, 'printintro' => 0, 'printlastmodified' => 0, 'completionview' => 1]);
    $txt = file_save_draft_area_files($draft, context_module::instance($m->coursemodule)->id, 'mod_page', 'content', 0, ['subdirs' => 0, 'maxfiles' => -1], $p['html']);
    $DB->set_field('page', 'content', $txt, ['id' => $m->instance]);
    echo "  pagina: {$p['nombre']}\n";
};
$cuestionario = function (int $sec, array $q) use ($crear, $curso, $DB, $CFG) {
    $o = ['quizpassword' => '', 'timeopen' => 0, 'timeclose' => 0, 'timelimit' => 0, 'overduehandling' => 'autosubmit', 'graceperiod' => 0, 'attempts' => 3, 'grademethod' => QUIZ_GRADEHIGHEST, 'grade' => 100, 'gradepass' => 70, 'gradecat' => 0, 'questionsperpage' => 5, 'navmethod' => 'free', 'shuffleanswers' => 1, 'preferredbehaviour' => 'deferredfeedback', 'canredoquestions' => 0, 'attemptonlast' => 0, 'decimalpoints' => 0, 'questiondecimalpoints' => -1, 'showuserpicture' => 0, 'showblocks' => 0, 'subnet' => '', 'delay1' => 0, 'delay2' => 0, 'browsersecurity' => '-', 'completionusegrade' => 1, 'completionpassgrade' => 1, 'completiongradeitemnumber' => 0, 'completionattemptsexhausted' => 0, 'completionminattempts' => 0, 'feedbacktext' => [['text' => '', 'format' => FORMAT_HTML, 'itemid' => 0]], 'feedbackboundaries' => [], 'intro' => $q['intro']];
    foreach (['attempt', 'correctness', 'maxmarks', 'marks', 'specificfeedback', 'generalfeedback', 'rightanswer', 'overallfeedback'] as $r) foreach (['immediately', 'open', 'closed'] as $w) $o[$r . $w] = 1;
    $m = $crear('quiz', $sec, $q['nombre'], $o);
    $ctx = context_module::instance($m->coursemodule);
    $cat = question_get_default_category($ctx->id, true);
    $e = fn($t) => '<text><![CDATA[' . $t . ']]></text>';
    $xml = '<?xml version="1.0" encoding="UTF-8"?><quiz>';
    foreach ($q['preguntas'] as $i => $p) {
        $xml .= '<question type="multichoice"><name>' . $e(sprintf('%02d. ', $i + 1) . core_text::substr(strip_tags($p['p']), 0, 80)) . '</name><questiontext format="html">' . $e('<p>' . $p['p'] . '</p>') . '</questiontext><generalfeedback format="html">' . $e('<p>' . $p['e'] . '</p>') . '</generalfeedback><defaultgrade>1</defaultgrade><penalty>0</penalty><hidden>0</hidden><single>true</single><shuffleanswers>true</shuffleanswers><answernumbering>abc</answernumbering>';
        foreach ($p['o'] as $k => $t) $xml .= '<answer fraction="' . ($k === $p['c'] ? 100 : 0) . '" format="html">' . $e($t) . '<feedback format="html"><text></text></feedback></answer>';
        $xml .= '</question>';
    }
    $f = make_request_directory() . '/p.xml'; file_put_contents($f, $xml . '</quiz>');
    $imp = new qformat_xml(); $imp->setCategory($cat); $imp->setCourse($curso); $imp->setContexts([$ctx]); $imp->setFilename($f); $imp->setRealfilename('p.xml'); $imp->setMatchgrades('error'); $imp->setCatfromfile(0); $imp->setContextfromfile(0); $imp->setStoponerror(1); $imp->set_display_progress(false);
    if (!$imp->importpreprocess() || !$imp->importprocess() || !$imp->importpostprocess()) throw new moodle_exception('No se importaron las preguntas');
    $quiz = $DB->get_record('quiz', ['id' => $m->instance]); $quiz->cmid = $m->coursemodule;
    foreach ($imp->questionids as $id) quiz_add_quiz_question($id, $quiz, 0, 1);
    \mod_quiz\quiz_settings::create($quiz->id)->get_grade_calculator()->recompute_quiz_sumgrades();
    echo "  cuestionario: {$q['nombre']} (" . count($imp->questionids) . " preguntas)\n";
};
$eleccion = function (int $sec, array $c) use ($crear) {
    $crear('choice', $sec, $c['nombre'], ['intro' => $c['intro'], 'option' => $c['opciones'], 'limit' => array_fill(0, count($c['opciones']), 0), 'optionid' => array_fill(0, count($c['opciones']), 0), 'allowupdate' => 1, 'allowmultiple' => 0, 'limitanswers' => 0, 'showavailable' => 0, 'showresults' => 0, 'publish' => 0, 'display' => 1, 'showunanswered' => 0, 'includeinactive' => 0, 'timeopen' => 0, 'timeclose' => 0, 'showpreview' => 0, 'completionsubmit' => 1]);
    echo "  eleccion: {$c['nombre']}\n";
};
$tarea = function (int $sec, array $a) use ($crear, $DB) {
    $m = $crear('assign', $sec, $a['nombre'], ['intro' => $a['intro'], 'alwaysshowdescription' => 1, 'submissiondrafts' => 0, 'requiresubmissionstatement' => 0, 'sendnotifications' => 1, 'sendlatenotifications' => 0, 'sendstudentnotifications' => 1, 'duedate' => 0, 'cutoffdate' => 0, 'gradingduedate' => 0, 'allowsubmissionsfromdate' => 0, 'grade' => 100, 'gradepass' => 70, 'gradecat' => 0, 'teamsubmission' => 0, 'requireallteammemberssubmit' => 0, 'teamsubmissiongroupingid' => 0, 'blindmarking' => 0, 'hidegrader' => 0, 'attemptreopenmethod' => 'untilpass', 'maxattempts' => 2, 'markingworkflow' => 0, 'markingallocation' => 0, 'markinganonymous' => 0, 'activityeditor' => ['text' => '', 'format' => FORMAT_HTML, 'itemid' => 0], 'timelimit' => 0, 'submissionattachments' => 0, 'assignsubmission_file_enabled' => 1, 'assignsubmission_file_maxfiles' => 2, 'assignsubmission_file_maxsizebytes' => 0, 'assignsubmission_file_filetypes' => '.docx,.doc,.odt,.pdf', 'assignfeedback_comments_enabled' => 1, 'assignfeedback_comments_commentinline' => 0, 'assignfeedback_file_enabled' => 1, 'completionusegrade' => 1, 'completionpassgrade' => 1, 'completiongradeitemnumber' => 0, 'completionsubmit' => 0]);
    $man = get_grading_manager(context_module::instance($m->coursemodule), 'mod_assign', 'submissions');
    $man->set_active_method('rubric');
    $cr = [];
    foreach ($a['rubrica'] as $i => $r) { $lv = []; foreach ($r['niveles'] as $k => [$pt, $tx]) $lv["NEWID$k"] = ['score' => $pt, 'definition' => $tx]; $cr['NEWID' . ($i + 1)] = ['sortorder' => $i + 1, 'description' => $r['criterio'], 'levels' => $lv]; }
    $man->get_controller('rubric')->update_definition((object)['name' => $a['nombre'], 'description_editor' => ['text' => 'Se aprueba con 70/100.', 'format' => FORMAT_HTML, 'itemid' => file_get_unused_draft_itemid()], 'status' => gradingform_controller::DEFINITION_STATUS_READY, 'rubric' => ['criteria' => $cr, 'options' => ['sortlevelsasc' => 0, 'lockzeropoints' => 1, 'alwaysshowdefinition' => 1, 'showdescriptionteacher' => 1, 'showdescriptionstudent' => 1, 'showscoreteacher' => 1, 'showscorestudent' => 1, 'enableremarks' => 1, 'showremarksstudent' => 1]]]);
    echo "  tarea: {$a['nombre']} (" . count($cr) . " criterios)\n";
};
try {
    foreach ($D['secciones'] as $n => $s) { echo $s['nombre'], "\n"; foreach ($s['actividades'] as $a) ${$a['tipo']}($n, $a); }
    rebuild_course_cache($curso->id, true);
    echo "CURSO CREADO (oculto): {$CFG->wwwroot}/course/view.php?id={$curso->id}\n";
} catch (Throwable $e) {
    echo 'ERROR: ', $e->getMessage(), ' ', $e->debuginfo ?? '', "\n", $e->getTraceAsString(), "\n";
    delete_course($curso->id, false); echo "Se elimino el curso incompleto\n"; exit(1);
}
