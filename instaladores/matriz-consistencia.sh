(
cd ~/domains/revistaeucken.com/public_html/euckentesis || exit
R=~/respaldos-tesis/$(date +%Y%m%d-%H%M%S)
mkdir -p "$R" && cp sitemap.xml index.php herramientas/coherencia-investigacion.php "$R"/ || exit
cat > herramientas/matriz-consistencia.php <<'PHP'
<?php require dirname(__DIR__).'/config.php'; $meta=page_meta(['title'=>'Matriz de consistencia: generador gratis y ejemplo | Eucken Tesis','description'=>'Crea tu matriz de consistencia gratis: escribe problemas, objetivos, hipótesis y variables, revisa si coinciden y copia la tabla para tu tesis.','canonical'=>BASE_URL.'/herramientas/matriz-consistencia.php']); require dirname(__DIR__).'/includes/header.php'; ?>
<style>
#mform textarea,#mform input{width:100%;padding:12px;box-sizing:border-box;font:inherit}
#mform label{display:block}
.mfila{border-top:1px solid #d9dee5;padding-top:14px;margin-top:14px}
.mtabla{overflow-x:auto;margin:18px 0}
.mtabla table{border-collapse:collapse;width:100%;min-width:760px;background:#fff;color:#1b1f24;font-size:14px}
.mtabla th,.mtabla td{border:1px solid #8a94a3;padding:9px;vertical-align:top;text-align:left}
.mtabla th{background:#eef2f6}
.mbot{display:flex;flex-wrap:wrap;gap:10px;margin:16px 0}
</style>
<main id="contenido"><section class="soft"><div class="wrap diag">
<div class="eyebrow">Herramienta gratuita</div><h1>Generador de matriz de consistencia</h1>
<p class="intro">Escribe los componentes de tu investigación, comprueba si coinciden entre sí y copia la tabla para tu tesis. Lo que escribes se queda en tu navegador: no se envía a Eucken.</p>
<div class="mbot"><button class="btn" type="button" id="mejemplo">Ver un ejemplo completo</button><button class="btn" type="button" id="mborrar">Borrar todo</button></div>
<form id="mform">
<div class="step"><label for="m_titulo">Título de la investigación</label><textarea id="m_titulo" rows="2"></textarea></div>
<div class="step"><label for="m_pg">Problema general</label><textarea id="m_pg" rows="2" placeholder="¿Qué relación existe entre...?"></textarea></div>
<div class="step"><label for="m_og">Objetivo general</label><textarea id="m_og" rows="2" placeholder="Determinar la relación entre..."></textarea></div>
<div class="step"><label for="m_hg">Hipótesis general (si corresponde)</label><textarea id="m_hg" rows="2"></textarea></div>
<div class="step"><strong>Problemas, objetivos e hipótesis específicos</strong><div id="mfilas"></div><div class="mbot"><button class="btn" type="button" id="mmas">Agregar otro específico</button></div></div>
<div class="step"><label for="m_var">Variables, dimensiones e indicadores</label><textarea id="m_var" rows="5" placeholder="Variable 1: ...&#10;Dimensiones: ..."></textarea></div>
<div class="step"><label for="m_met">Metodología</label><textarea id="m_met" rows="6" placeholder="Enfoque: ...&#10;Diseño: ...&#10;Población y muestra: ...&#10;Técnica e instrumento: ..."></textarea></div>
<button class="btn primary" type="submit">Generar matriz</button>
</form>
<div id="mres" class="result"></div>
</div></section>
<section><div class="wrap diag">
<h2>¿Qué es una matriz de consistencia?</h2>
<p>Es una tabla que resume tu investigación en una sola vista. Pone lado a lado el problema, los objetivos, las hipótesis, las variables y la metodología, para comprobar que todos hablan de lo mismo. Muchas universidades la piden como anexo del proyecto o de la tesis.</p>
<h2>¿Cómo se lee?</h2>
<p>Se lee de izquierda a derecha. Cada problema específico debe tener un objetivo que lo responda y, si tu estudio lleva hipótesis, una respuesta tentativa que se pueda comprobar. Si una fila queda incompleta, falta algo en el diseño.</p>
<h2>Cómo llenarla paso a paso</h2>
<ol>
<li><strong>Empieza por el problema general.</strong> Escríbelo como pregunta e incluye las variables, la población, el lugar y el periodo.</li>
<li><strong>Convierte la pregunta en objetivo.</strong> Usa un verbo en infinitivo, como determinar, describir, comparar o analizar.</li>
<li><strong>Divide el problema en partes.</strong> Cada problema específico suele corresponder a una dimensión de tus variables.</li>
<li><strong>Agrega las hipótesis solo si corresponden.</strong> Los estudios cualitativos y muchos descriptivos no las llevan.</li>
<li><strong>Completa variables y metodología.</strong> El instrumento debe medir los indicadores que anotaste.</li>
</ol>
<h2>Ejemplo de una fila coherente</h2>
<ul>
<li><strong>Problema específico:</strong> ¿Qué relación existe entre el tiempo de uso de redes sociales y el promedio de calificaciones?</li>
<li><strong>Objetivo específico:</strong> Identificar la relación entre el tiempo de uso de redes sociales y el promedio de calificaciones.</li>
<li><strong>Hipótesis específica:</strong> Existe una relación inversa entre el tiempo de uso de redes sociales y el promedio de calificaciones.</li>
</ul>
<p>Las tres partes nombran las mismas variables. Si el objetivo dijera «motivación» en lugar de «calificaciones», la fila dejaría de ser coherente. Es un ejemplo didáctico, no el resultado de un estudio.</p>
<h2>Errores frecuentes</h2>
<ul>
<li>Tener más problemas que objetivos, o al revés.</li>
<li>Cambiar el nombre de una variable entre una columna y otra.</li>
<li>Plantear un objetivo de causa con un diseño que solo mide relación.</li>
<li>Escribir actividades, como «aplicar una encuesta», en lugar de objetivos.</li>
</ul>
<h2>Preguntas frecuentes</h2>
<h3>¿La matriz de consistencia es igual a la operacionalización de variables?</h3>
<p>No. La matriz resume toda la investigación. La operacionalización detalla cómo se mide cada variable, con sus dimensiones, indicadores e ítems. Revisa la guía de <a href="<?=BASE_URL?>/guias/operacionalizacion-variables-tesis.php">operacionalización de variables</a>.</p>
<h3>¿Cuántos objetivos específicos debe tener?</h3>
<p>No hay un número obligatorio para todos los casos; con frecuencia se usan de tres a cinco. Consulta el reglamento de tu universidad.</p>
<h3>¿Todas las universidades usan el mismo formato?</h3>
<p>No. Algunas agregan columnas, como instrumentos o técnicas de análisis. Usa esta tabla como base y adáptala a tu guía institucional.</p>
<h2>Sigue avanzando</h2>
<ul>
<li><a href="<?=BASE_URL?>/guias/como-redactar-objetivo-general-tesis.php">Cómo redactar el objetivo general</a></li>
<li><a href="<?=BASE_URL?>/guias/objetivos-especificos-tesis.php">Cómo plantear objetivos específicos</a></li>
<li><a href="<?=BASE_URL?>/guias/hipotesis-investigacion-tesis.php">Hipótesis de investigación</a></li>
<li><a href="<?=BASE_URL?>/herramientas/coherencia-investigacion.php">Revisor de coherencia</a></li>
<li><a href="<?=BASE_URL?>/herramientas/calculadora-muestra.php">Calculadora de muestra</a></li>
</ul>
</div></section></main>
<script>
(function(){
var $=function(i){return document.getElementById(i)},campos=['m_titulo','m_pg','m_og','m_hg','m_var','m_met'],clave='eucken_matriz',max=8;
var vacias='para entre sobre como cual donde desde hasta mediante existe segun ante estudio'.split(' ');
var ejemplo={m_titulo:'Uso de redes sociales y rendimiento académico en estudiantes de bachillerato de una institución educativa de Quito, 2026',m_pg:'¿Qué relación existe entre el uso de redes sociales y el rendimiento académico de los estudiantes de bachillerato?',m_og:'Determinar la relación entre el uso de redes sociales y el rendimiento académico de los estudiantes de bachillerato.',m_hg:'Existe una relación significativa entre el uso de redes sociales y el rendimiento académico de los estudiantes de bachillerato.',m_var:'Variable 1: uso de redes sociales\nDimensiones: tiempo de uso, finalidad de uso\n\nVariable 2: rendimiento académico\nIndicador: promedio de calificaciones',m_met:'Enfoque: cuantitativo\nAlcance: correlacional\nDiseño: no experimental, transversal\nPoblación: estudiantes de bachillerato\nTécnica: encuesta y revisión de calificaciones\nInstrumento: cuestionario',filas:[['¿Qué relación existe entre el tiempo de uso de redes sociales y el promedio de calificaciones?','Identificar la relación entre el tiempo de uso de redes sociales y el promedio de calificaciones.','Existe una relación inversa entre el tiempo de uso de redes sociales y el promedio de calificaciones.'],['¿Qué relación existe entre la finalidad de uso de redes sociales y el promedio de calificaciones?','Establecer la relación entre la finalidad de uso de redes sociales y el promedio de calificaciones.','Existe relación entre la finalidad de uso de redes sociales y el promedio de calificaciones.']]};
function fila(v){
  var n=$('mfilas').children.length+1;if(n>max)return;
  var d=document.createElement('div');d.className='mfila';
  ['Problema específico ','Objetivo específico ','Hipótesis específica '].forEach(function(t,i){
    var l=document.createElement('label'),a=document.createElement('textarea');
    l.textContent=t+n+(i===2?' (si corresponde)':'');a.rows=2;a.value=v?v[i]||'':'';l.appendChild(a);d.appendChild(l);
  });
  $('mfilas').appendChild(d);$('mmas').hidden=n===max;
}
function leer(){
  var o={filas:[]};campos.forEach(function(c){o[c]=$(c).value.trim()});
  [].forEach.call($('mfilas').children,function(d){o.filas.push([].map.call(d.querySelectorAll('textarea'),function(a){return a.value.trim()}))});
  return o;
}
function poner(o){
  campos.forEach(function(c){$(c).value=o[c]||''});$('mfilas').textContent='';
  (o.filas&&o.filas.length?o.filas:[null,null,null]).forEach(fila);
}
function guardar(){try{localStorage.setItem(clave,JSON.stringify(leer()))}catch(e){}}
function palabras(s){
  return s.toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g,'').split(/[^a-z0-9]+/).filter(function(w,i,t){return w.length>4&&vacias.indexOf(w)<0&&t.indexOf(w)===i});
}
function parecido(a,b){
  var A=palabras(a),B=palabras(b);if(A.length===0||B.length===0)return 0;
  return A.filter(function(x){return B.indexOf(x)>=0}).length/Math.min(A.length,B.length);
}
function infinitivo(s){return /^(\d+[.)]\s*)?[a-záéíóúñ]+(ar|er|ir|arse|erse|irse)\b/i.test(s)}
function revisar(o,fs){
  var r=[];
  if(o.m_pg&&/\?\s*$/.test(o.m_pg)===false)r.push('El problema general suele escribirse como pregunta.');
  if(o.m_og&&infinitivo(o.m_og)===false)r.push('El objetivo general debería empezar con un verbo en infinitivo, como «Determinar».');
  if(o.m_pg&&o.m_og&&parecido(o.m_pg,o.m_og)<.3)r.push('El problema y el objetivo general comparten pocas palabras. Comprueba que hablen de las mismas variables.');
  if(o.m_og&&o.m_hg&&parecido(o.m_og,o.m_hg)<.3)r.push('El objetivo y la hipótesis general comparten pocas palabras.');
  var conH=fs.filter(function(f){return f[2]}).length;
  fs.forEach(function(f,i){
    var n=i+1;
    if(f[0]===''&&f[1])r.push('Fila '+n+': falta el problema específico.');
    if(f[1]===''&&f[0])r.push('Fila '+n+': falta el objetivo específico.');
    if(f[1]&&infinitivo(f[1])===false)r.push('Fila '+n+': el objetivo debería empezar con un verbo en infinitivo.');
    if(f[0]&&f[1]&&parecido(f[0],f[1])<.3)r.push('Fila '+n+': el problema y el objetivo comparten pocas palabras.');
    if(conH&&f[2]==='')r.push('Fila '+n+': falta la hipótesis, aunque otras filas sí la tienen.');
  });
  if(fs.length===0)r.push('Agrega al menos un problema y un objetivo específico.');
  if(o.m_var==='')r.push('Faltan las variables.');
  if(o.m_met==='')r.push('Falta la metodología.');
  return r;
}
function nodo(t,txt){var e=document.createElement(t);if(txt)e.textContent=txt;return e}
function celda(titulo,partes){
  var td=nodo('td');
  partes.forEach(function(p){
    if(p[1]==='')return;
    if(p[0]){td.appendChild(nodo('strong',p[0]));td.appendChild(nodo('br'))}
    p[1].split('\n').forEach(function(l){td.appendChild(document.createTextNode(l));td.appendChild(nodo('br'))});
    td.appendChild(nodo('br'));
  });
  while(td.lastChild&&td.lastChild.nodeName==='BR')td.removeChild(td.lastChild);
  return td;
}
function generar(){
  var o=leer(),fs=o.filas.filter(function(f){return f.join('')}),box=$('mres');
  box.textContent='';box.style.display='block';
  if(o.m_pg===''||o.m_og===''){box.appendChild(nodo('h2','Completa al menos el problema y el objetivo general.'));box.scrollIntoView({behavior:'smooth',block:'start'});return}
  var hayH=o.m_hg||fs.some(function(f){return f[2]});
  box.appendChild(nodo('h2','Tu matriz de consistencia'));
  var cont=nodo('div');cont.className='mtabla';
  var t=nodo('table');t.id='mtab';t.border='1';
  var cap=o.m_titulo?nodo('caption','Título: '+o.m_titulo):null;if(cap){cap.style.textAlign='left';cap.style.padding='8px 0';t.appendChild(cap)}
  var h=nodo('thead'),tr=nodo('tr'),cols=['Problemas','Objetivos'];if(hayH)cols.push('Hipótesis');cols.push('Variables e indicadores','Metodología');
  cols.forEach(function(c){var x=nodo('th',c);x.scope='col';tr.appendChild(x)});h.appendChild(tr);t.appendChild(h);
  var b=nodo('tbody');tr=nodo('tr');
  function col(g,i){return celda('',[['General',g]].concat(fs.map(function(f,n){return ['Específico '+(n+1),f[i]]})))}
  tr.appendChild(col(o.m_pg,0));tr.appendChild(col(o.m_og,1));if(hayH)tr.appendChild(col(o.m_hg,2));
  tr.appendChild(celda('',[['',o.m_var]]));tr.appendChild(celda('',[['',o.m_met]]));b.appendChild(tr);t.appendChild(b);cont.appendChild(t);box.appendChild(cont);
  var acc=nodo('div');acc.className='mbot';var cp=nodo('button','Copiar tabla');cp.type='button';cp.className='btn primary';cp.onclick=function(){copiar(cp)};acc.appendChild(cp);box.appendChild(acc);
  var av=revisar(o,fs);box.appendChild(nodo('h3',av.length?'Puntos que conviene revisar':'No se detectaron faltantes'));
  if(av.length){var ul=nodo('ul');ul.className='issues';av.forEach(function(a){ul.appendChild(nodo('li',a))});box.appendChild(ul)}
  box.appendChild(nodo('p','Es una revisión automática de forma y palabras. No sustituye la revisión metodológica de tu tutor.'));
  var ac=nodo('div');ac.className='actions';var w=nodo('a','Solicitar revisión de mi matriz');w.className='btn';w.target='_blank';w.rel='noopener';
  w.href='https://wa.me/<?=WHATSAPP_NUMBER?>?text=<?=rawurlencode('Hola, hice mi matriz de consistencia en Eucken Tesis y necesito una revisión metodológica.')?>';ac.appendChild(w);box.appendChild(ac);
  box.scrollIntoView({behavior:'smooth',block:'start'});
}
function copiar(btn){
  var s=getSelection(),r=document.createRange();r.selectNode($('mtab'));s.removeAllRanges();s.addRange(r);
  var ok=false;try{ok=document.execCommand('copy')}catch(e){}
  if(ok)s.removeAllRanges();
  btn.textContent=ok?'Tabla copiada':'Tabla seleccionada: pulsa Ctrl+C';setTimeout(function(){btn.textContent='Copiar tabla'},3500);
}
$('mform').addEventListener('submit',function(e){e.preventDefault();generar()});
$('mform').addEventListener('input',guardar);
$('mmas').onclick=function(){fila()};
$('mejemplo').onclick=function(){var o=leer(),hay=campos.some(function(c){return o[c]})||o.filas.some(function(f){return f.join('')});if(hay&&confirm('El ejemplo reemplazará lo que escribiste. ¿Continuar?')===false)return;poner(ejemplo);generar()};
$('mborrar').onclick=function(){if(confirm('¿Borrar todo lo escrito?')===false)return;poner({});$('mres').style.display='none';try{localStorage.removeItem(clave)}catch(e){}};
var g=null;try{g=JSON.parse(localStorage.getItem(clave))}catch(e){}
poner(g||{});
})();
</script>
<?php require dirname(__DIR__).'/includes/footer.php'; ?>
PHP
cat > /tmp/eucken_t.php <<'PHP'
<?php
$u = 'https://euckentesis.revistaeucken.com/herramientas/matriz-consistencia.php';
$s = @file_get_contents('sitemap.xml');
if ($s && str_contains($s, $u) === false && str_contains($s, '</urlset>')) { file_put_contents('sitemap.xml', str_replace('</urlset>', "<url><loc>$u</loc><lastmod>" . date('Y-m-d') . "</lastmod></url>\n</urlset>", $s)); echo "Agregada al sitemap\n"; }
else echo "Sitemap sin cambios\n";
$f = 'herramientas/coherencia-investigacion.php'; $c = file_get_contents($f);
$b = 'los componentes centrales de tu investigación.</p>';
if (str_contains($c, 'matriz-consistencia') === false && substr_count($c, $b) === 1) { file_put_contents($f, str_replace($b, $b . "\n" . '<p>¿Necesitas la tabla completa? Usa el <a href="<?=BASE_URL?>/herramientas/matriz-consistencia.php">generador de matriz de consistencia</a>.</p>', $c)); echo "Enlazada desde el revisor de coherencia\n"; }
PHP
if php -l herramientas/matriz-consistencia.php; then
  php /tmp/eucken_t.php
  php -l herramientas/coherencia-investigacion.php || cp "$R/coherencia-investigacion.php" herramientas/
else
  rm -f herramientas/matriz-consistencia.php
fi
rm -f /tmp/eucken_t.php
sleep 3
for p in matriz-consistencia coherencia-investigacion; do
  h=$(curl -sL -A "Mozilla/5.0" --max-time 30 -w '\nHTTP %{http_code}' "https://euckentesis.revistaeucken.com/herramientas/$p.php")
  echo "--- $p: $(tail -n 1 <<<"$h") | $(grep -o '<h1>[^<]*' <<<"$h") | completa: $(grep -c '</html>' <<<"$h")"
done
echo "=== COMO SE LISTAN EN LA PORTADA"
grep -n 'coherencia-investigacion' index.php includes/*.php | cut -c1-1200
echo "Respaldo: $R"
echo "=== FIN"
)
