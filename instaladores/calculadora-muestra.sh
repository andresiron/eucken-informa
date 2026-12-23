(
cd ~/domains/revistaeucken.com/public_html/euckentesis || exit
F=herramientas/calculadora-muestra.php
R=~/respaldos-tesis/$(date +%Y%m%d-%H%M%S)
mkdir -p "$R" && cp "$F" "$R"/ || exit
cat > "$F" <<'PHP'
<?php require dirname(__DIR__).'/config.php'; $meta=page_meta(['title'=>'Calculadora de tamaño de muestra para tesis gratis | Eucken Tesis','description'=>'Calcula el tamaño de muestra de tu tesis con población finita o desconocida. Mira la fórmula paso a paso y copia el párrafo para tu metodología.','canonical'=>BASE_URL.'/herramientas/calculadora-muestra.php']); require dirname(__DIR__).'/includes/header.php'; ?>
<style>
#mu label{display:block}
#mu input[type=text],#mu select{width:100%;padding:12px;box-sizing:border-box;font:inherit}
#mu fieldset{border:0;padding:0;margin:0}
#mu .op{display:block;margin:6px 0}
#mu small{display:block;opacity:.8;margin-top:4px}
.mu-pasos{background:#fff;color:#1b1f24;border:1px solid #d9dee5;padding:14px 18px;margin:14px 0;overflow-x:auto}
.mu-pasos p{margin:6px 0}
.mu-copia{background:#fff;color:#1b1f24;border-left:4px solid #0ED0FF;padding:14px 18px;margin:14px 0}
.mu-tabla{overflow-x:auto}
.mu-tabla table{border-collapse:collapse;width:100%}
.mu-tabla th,.mu-tabla td{border:1px solid #b9c1cc;padding:8px;text-align:left}
</style>
<main id="contenido"><section class="soft"><div class="wrap diag">
<div class="eyebrow">Herramienta gratuita</div><h1>Calculadora de tamaño de muestra</h1>
<p class="intro">Calcula cuántas personas necesitas para tu estudio, mira la fórmula resuelta con tus datos y copia el párrafo para tu metodología.</p>
<form id="mu" novalidate>
<div class="step"><fieldset><legend><strong>¿Conoces el tamaño de tu población?</strong></legend>
<label class="op"><input type="radio" name="tipo" value="finita" checked> Sí, sé cuántas personas la forman</label>
<label class="op"><input type="radio" name="tipo" value="infinita"> No la conozco o es muy grande</label></fieldset></div>
<div class="step" id="mu_caja"><label for="mu_n">Población (N)</label><input id="mu_n" type="text" inputmode="numeric" placeholder="Ejemplo: 500"></div>
<div class="step"><label for="mu_z">Nivel de confianza</label><select id="mu_z"><option value="90">90% (Z = 1,645)</option><option value="95" selected>95% (Z = 1,96)</option><option value="99">99% (Z = 2,576)</option></select></div>
<div class="step"><label for="mu_e">Margen de error (%)</label><input id="mu_e" type="text" inputmode="decimal" value="5"><small>El 5% es el más usado. Si lo reduces, la muestra crece.</small></div>
<div class="step"><label for="mu_p">Proporción esperada (%)</label><input id="mu_p" type="text" inputmode="decimal" value="50"><small>Deja 50 si no tienes estudios previos: da la muestra más grande.</small></div>
<div class="step"><label for="mu_r">Personas que podrían no responder (%)</label><input id="mu_r" type="text" inputmode="decimal" value="0"><small>Opcional. Sirve para saber a cuántas personas invitar.</small></div>
<button class="btn primary" type="submit">Calcular muestra</button>
</form>
<div id="mu_res" class="result" aria-live="polite"></div>
</div></section>
<section><div class="wrap diag">
<h2>¿Qué fórmula usa la calculadora?</h2>
<p>Usa las fórmulas para estimar una proporción con muestreo aleatorio simple.</p>
<p><strong>Población desconocida o muy grande:</strong> n = Z² × p × q / e²</p>
<p><strong>Población conocida:</strong> n = N × Z² × p × q / (e² × (N − 1) + Z² × p × q)</p>
<ul>
<li><strong>N:</strong> tamaño de la población.</li>
<li><strong>Z:</strong> valor que corresponde al nivel de confianza.</li>
<li><strong>p:</strong> proporción esperada; <strong>q</strong> es 1 − p.</li>
<li><strong>e:</strong> margen de error, en decimales. Un 5% se escribe 0,05.</li>
</ul>
<p>El resultado siempre se redondea hacia arriba, para no quedar por debajo de la precisión que elegiste.</p>
<h2>Ejemplo resuelto</h2>
<p>Una escuela tiene 500 estudiantes. Con 95% de confianza, 5% de error y p = 0,5:</p>
<p>n = 500 × 1,96² × 0,5 × 0,5 / (0,05² × 499 + 1,96² × 0,5 × 0,5) = 480,2 / 2,2079 = 217,49</p>
<p>Se necesitan <strong>218 estudiantes</strong>. Si esperas que un 10% no responda, invita a 243.</p>
<h2>Tamaños de muestra más consultados</h2>
<p>Con 95% de confianza, 5% de error y p = 0,5:</p>
<div class="mu-tabla"><table><thead><tr><th scope="col">Población</th><th scope="col">Muestra</th></tr></thead><tbody>
<?php foreach ([50,100,200,300,500,1000,5000,10000] as $N): $k=1.96*1.96*0.25; ?><tr><td><?=number_format($N,0,',','.')?></td><td><?=ceil($N*$k/(0.0025*($N-1)+$k))?></td></tr><?php endforeach ?>
<tr><td>Desconocida o muy grande</td><td>385</td></tr></tbody></table></div>
<h2>¿Cuándo no debes usarla?</h2>
<ul>
<li><strong>Estudios cualitativos:</strong> ahí se trabaja con criterios como la saturación, no con esta fórmula.</li>
<li><strong>Comparación de grupos o correlaciones:</strong> suele hacer falta un cálculo de potencia estadística.</li>
<li><strong>Muestras por conveniencia:</strong> puedes informar el número, pero el margen de error no se interpreta igual.</li>
<li><strong>Poblaciones pequeñas:</strong> si puedes encuestar a todos, haz un censo.</li>
</ul>
<h2>Errores frecuentes</h2>
<ul>
<li>Escribir el margen de error como 5 en lugar de 0,05 dentro de la fórmula.</li>
<li>Redondear hacia abajo.</li>
<li>Confundir la población total con la población a la que de verdad puedes acceder.</li>
<li>Calcular bien la muestra, pero no explicar cómo se eligió a los participantes.</li>
</ul>
<h2>Preguntas frecuentes</h2>
<h3>¿Por qué sale 385 si no conozco la población?</h3>
<p>Porque con 95% de confianza, 5% de error y p = 0,5 la fórmula da 384,16, y se redondea hacia arriba. Algunos textos escriben 384.</p>
<h3>¿Qué margen de error debo elegir?</h3>
<p>El 5% es habitual en tesis con encuestas. Consulta a tu tutor o el reglamento de tu universidad antes de usar uno mayor.</p>
<h3>¿Qué hago si no alcanzo la muestra?</h3>
<p>Informa cuántas respuestas obtuviste, calcula el margen de error real y explícalo como limitación. No completes datos que no recogiste.</p>
<h2>Fuente de la fórmula</h2>
<p>Cochran, W. G. (1977). <em>Sampling techniques</em> (3.ª ed.). John Wiley &amp; Sons.</p>
<h2>Sigue avanzando</h2>
<ul>
<li><a href="<?=BASE_URL?>/guias/poblacion-y-muestra-tesis.php">Población y muestra: cómo definirlas</a></li>
<li><a href="<?=BASE_URL?>/guias/margen-error-muestra-tesis.php">Margen de error de la muestra</a></li>
<li><a href="<?=BASE_URL?>/guias/muestreo-probabilistico-no-probabilistico.php">Muestreo probabilístico y no probabilístico</a></li>
<li><a href="<?=BASE_URL?>/guias/criterios-inclusion-exclusion-tesis.php">Criterios de inclusión y exclusión</a></li>
<li><a href="<?=BASE_URL?>/herramientas/matriz-consistencia.php">Generador de matriz de consistencia</a></li>
</ul>
</div></section></main>
<script>
(function(){
var $=function(i){return document.getElementById(i)},Z={90:1.645,95:1.96,99:2.576},box=$('mu_res');
function f(x,d){var s=(+x.toFixed(d)).toString().split('.');s[0]=s[0].replace(/\B(?=(\d{3})+$)/g,'.');return s.join(',')}
function num(i){var v=$(i).value.trim().replace(/%/g,'').replace(',','.');return v===''?NaN:Number(v)}
function finita(){return document.querySelector('#mu [name=tipo]:checked').value==='finita'}
function nodo(t,x){var e=document.createElement(t);if(x)e.textContent=x;return e}
function error(t,id){box.textContent='';box.style.display='block';box.appendChild(nodo('h2',t));$(id).focus()}
function calcular(){
  var fin=finita(),N=null;
  if(fin){N=Number($('mu_n').value.replace(/[\s.,]/g,''));if($('mu_n').value.trim()===''||!Number.isInteger(N)||N<2)return error('Escribe una población válida, en números enteros.','mu_n')}
  var e=num('mu_e'),p=num('mu_p'),r=$('mu_r').value.trim()===''?0:num('mu_r'),c=$('mu_z').value,z=Z[c];
  if(!(e>=.1&&e<=50))return error('El margen de error debe estar entre 0,1 y 50.','mu_e');
  if(!(p>0&&p<100))return error('La proporción debe ser mayor que 0 y menor que 100.','mu_p');
  if(!(r>=0&&r<=90))return error('El porcentaje sin respuesta debe estar entre 0 y 90.','mu_r');
  var E=e/100,P=p/100,Q=1-P,k=z*z*P*Q,a=fin?N*k:k,b=fin?E*E*(N-1)+k:E*E,x=a/b,n=Math.ceil(x-1e-9);
  var inv=Math.ceil(n/(1-r/100)-1e-9),todos=fin&&inv>=N;
  box.textContent='';box.style.display='block';
  var ey=nodo('div','Muestra necesaria');ey.className='eyebrow';box.appendChild(ey);
  var s=nodo('div',f(n,0));s.className='score';box.appendChild(s);box.appendChild(nodo('p','participantes'));
  if(r>0)box.appendChild(nodo('p',todos?'Con un '+f(r,1)+'% sin respuesta, conviene invitar a toda la población ('+f(N,0)+' personas).':'Con un '+f(r,1)+'% sin respuesta, invita a '+f(inv,0)+' personas.'));
  if(fin&&n/N>=.8)box.appendChild(nodo('p','La muestra es casi toda tu población. Valora encuestar a todos (censo).'));
  box.appendChild(nodo('h3','Cálculo paso a paso'));
  var d=nodo('div');d.className='mu-pasos',zt=f(z,3);
  var pasos=fin?['n = N × Z² × p × q / (e² × (N − 1) + Z² × p × q)','n = '+f(N,0)+' × '+zt+'² × '+f(P,4)+' × '+f(Q,4)+' / ('+f(E,4)+'² × '+f(N-1,0)+' + '+zt+'² × '+f(P,4)+' × '+f(Q,4)+')']:['n = Z² × p × q / e²','n = '+zt+'² × '+f(P,4)+' × '+f(Q,4)+' / '+f(E,4)+'²'];
  pasos.push('n = '+f(a,4)+' / '+f(b,6),'n = '+f(x,2)+', que se redondea a '+f(n,0));
  pasos.forEach(function(t){d.appendChild(nodo('p',t))});box.appendChild(d);
  var t=(fin?'La población estuvo conformada por '+f(N,0)+' [participantes]. El tamaño de la muestra se calculó con la fórmula para poblaciones finitas (Cochran, 1977)':'Como no se conoce el tamaño exacto de la población, la muestra se calculó con la fórmula para poblaciones infinitas (Cochran, 1977)')+', con un nivel de confianza del '+c+'% (Z = '+zt+'), un margen de error del '+f(e,2)+'% y una proporción esperada del '+f(p,2)+'%. Se obtuvo una muestra mínima de '+f(n,0)+' [participantes]'+(r>0&&!todos?'. Al prever un '+f(r,1)+'% de personas sin respuesta, se planificó invitar a '+f(inv,0):'')+'. La selección se realizó mediante [tipo de muestreo].';
  box.appendChild(nodo('h3','Párrafo para tu metodología'));
  var m=nodo('p',t);m.className='mu-copia';m.id='mu_txt';box.appendChild(m);
  var bt=nodo('button','Copiar párrafo');bt.type='button';bt.className='btn primary';bt.onclick=function(){copiar(bt)};box.appendChild(bt);
  box.appendChild(nodo('p','Completa lo que está entre corchetes y ajústalo a lo que hiciste en tu estudio. El cálculo no reemplaza la justificación de tu muestreo.'));
  var ac=nodo('div');ac.className='actions';var w=nodo('a','Solicitar revisión de mi muestra');w.className='btn';w.target='_blank';w.rel='noopener';w.href='https://wa.me/<?=WHATSAPP_NUMBER?>?text=<?=rawurlencode('Hola, calculé mi muestra en Eucken Tesis y necesito una revisión metodológica.')?>';ac.appendChild(w);box.appendChild(ac);
  box.scrollIntoView({behavior:'smooth',block:'start'});
}
function copiar(b){
  var s=getSelection(),r=document.createRange();r.selectNodeContents($('mu_txt'));s.removeAllRanges();s.addRange(r);
  var ok=false;try{ok=document.execCommand('copy')}catch(e){}
  if(ok)s.removeAllRanges();b.textContent=ok?'Párrafo copiado':'Texto seleccionado: pulsa Ctrl+C';setTimeout(function(){b.textContent='Copiar párrafo'},3500);
}
$('mu').addEventListener('submit',function(e){e.preventDefault();calcular()});
$('mu').addEventListener('change',function(){$('mu_caja').hidden=!finita()});
$('mu_caja').hidden=!finita();
})();
</script>
<?php require dirname(__DIR__).'/includes/footer.php'; ?>
PHP
php -l "$F" || cp "$R/calculadora-muestra.php" "$F"
sleep 5
h=$(curl -sL -A "Mozilla/5.0" --max-time 30 -w '\nHTTP %{http_code}' "https://euckentesis.revistaeucken.com/$F?v=$(date +%s)")
echo "--- calculadora: $(tail -n 1 <<<"$h") | version nueva: $(grep -c 'id="mu_res"' <<<"$h") | tabla: $(grep -c '<td>218</td>' <<<"$h") | completa: $(grep -c '</html>' <<<"$h")"
case "$h" in *'</html>'*'HTTP 200') ;; *) cp "$R/calculadora-muestra.php" "$F"; echo "Se restauro la version anterior";; esac
for g in poblacion-y-muestra-tesis margen-error-muestra-tesis muestreo-probabilistico-no-probabilistico criterios-inclusion-exclusion-tesis; do
  echo "enlace $g: $(curl -sL -o /dev/null -A "Mozilla/5.0" --max-time 30 -w '%{http_code}' "https://euckentesis.revistaeucken.com/guias/$g.php")"
done
echo "Respaldo: $R"
echo "=== FIN"
)
