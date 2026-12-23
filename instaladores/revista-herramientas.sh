(
cd ~/domains/revistaeucken.com/public_html/indes/plugins/generic/euckenCertificados || exit
F=classes/editorial/EditorialPublicDisplay.php
R=~/respaldos-revista/$(date +%Y%m%d-%H%M%S)
mkdir -p "$R" && cp "$F" "$R"/ || exit
cat > /tmp/eucken_r.php <<'PHP'
<?php
$f = $argv[1]; $t = file_get_contents($f);
if (strpos($t, 'eucken-tesis-tools') !== false) { echo "Ya estaba instalado\n"; exit(0); }
$a = "        \$html .= '</dl></div></section>';\n\n        return \$html;\n    }\n";
$b = <<<'N'
        $html .= '</dl></div></section>';

        return $html . $this->thesisTools($locale);
    }

    /** Enlaces a las herramientas gratuitas de Eucken Tesis. */
    private function thesisTools(string $locale): string
    {
        $en = $locale === 'en';
        $links = [
            'matriz-consistencia' => $en ? 'Consistency matrix' : 'Matriz de consistencia',
            'calculadora-muestra' => $en ? 'Sample size calculator' : 'Calculadora de muestra',
            'alfa-cronbach' => $en ? "Cronbach's alpha" : 'Alfa de Cronbach'
        ];

        $html = '<section class="item eucken-tesis-tools" aria-labelledby="eucken-tesis-heading">'
            . '<h2 class="label" id="eucken-tesis-heading">'
            . ($en ? 'Free thesis tools (in Spanish)' : 'Herramientas para su tesis')
            . '</h2><div class="value"><ul style="margin:0;padding-left:18px">';

        foreach ($links as $page => $name) {
            $html .= '<li><a href="https://euckentesis.revistaeucken.com/herramientas/'
                . $page . '.php">' . $this->escape($name) . '</a></li>';
        }

        return $html . '</ul></div></section>';
    }

N;
$t = str_replace("\r\n", "\n", $t);
if (substr_count($t, $a) === 1) { file_put_contents($f, str_replace($a, $b, $t)); echo "Recuadro agregado\n"; exit(0); }
echo "Sin cambios: no se encontro el lugar exacto\n"; exit(1);
PHP
php /tmp/eucken_r.php "$F" && php -l "$F" || cp "$R/EditorialPublicDisplay.php" "$F"
rm -f /tmp/eucken_r.php
sleep 5
mal=0
for a in herramientas-digitales evolucion-desempleo-2023-2025 tradiciones-culturales-nicaragua transformacion-digital-pymes facturacion-electronica-pymes 53; do
  h=$(curl -sL -A "Mozilla/5.0" --max-time 40 -w '\nHTTP %{http_code}' "https://revistaeucken.com/indes/index.php/home/article/view/$a")
  echo "--- $a: $(tail -n 1 <<<"$h") | fechas: $(grep -c 'item eucken-editorial-dates' <<<"$h") | recuadro: $(grep -c 'item eucken-tesis-tools' <<<"$h") | completa: $(grep -c '</html>' <<<"$h")"
  case "$h" in *'</html>'*'HTTP 200') ;; *) mal=1;; esac
done
if [ "$mal" = 1 ]; then cp "$R/EditorialPublicDisplay.php" "$F"; echo "Una pagina fallo: se restauro la version anterior"; fi
echo "Respaldo: $R"
echo "=== FIN"
)
