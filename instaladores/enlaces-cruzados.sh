(
W=~/domains/revistaeucken.com/public_html
F=$W/indes/plugins/generic/euckenCertificados/classes/editorial/EditorialPublicDisplay.php
P=$W/euckentesis/includes/footer.php
R=~/respaldos-enlaces/$(date +%Y%m%d-%H%M%S)
mkdir -p "$R" && cp "$F" "$P" "$R"/ || exit
ver() { curl -sL -A "Mozilla/5.0" --max-time 40 -w '\nHTTP %{http_code}' "$1"; }

cat > /tmp/eucken_e.php <<'PHP'
<?php
$f = $argv[1]; $t = file_get_contents($f);
if (strpos($t, 'topicLinks') !== false) { echo "Revista: ya estaba instalado\n"; exit(0); }
$ini = strpos($t, '    /** Enlaces a las herramientas gratuitas de Eucken Tesis. */');
$fin = "        return \$html . '</ul></div></section>';\n    }\n";
$pub = "            \$publication = \$smarty->getTemplateVars(\n                'publication'\n            );\n";
if ($ini === false || substr_count($t, $fin) !== 1 || substr_count($t, $pub) !== 1) { echo "Revista: sin cambios, no se encontro el lugar exacto\n"; exit(1); }
$end = strpos($t, $fin) + strlen($fin);
$b = <<<'N'
    /** Publicacion que se esta mostrando; sirve para elegir los enlaces por tema. */
    private $currentPublication = null;

    /** Enlaces a herramientas de Eucken segun el titulo y las palabras clave. */
    private function topicLinks(): array
    {
        $words = [];
        if ($this->currentPublication) {
            foreach (['title', 'keywords'] as $field) {
                $data = $this->currentPublication->getData($field);
                if (is_array($data)) {
                    array_walk_recursive($data, function ($v) use (&$words) {
                        if (is_string($v)) $words[] = $v;
                    });
                }
            }
        }
        $text = strtr(mb_strtolower(strip_tags(implode(' ', $words))), ['á' => 'a', 'é' => 'e', 'í' => 'i', 'ó' => 'o', 'ú' => 'u', 'ü' => 'u']);
        $calc = 'https://contadores.revistaeucken.com/calculadoras/';
        $topics = [
            '/\b(tribut\w*|impuestos?|rimpe|iva|facturacion|facturas?)\b/' => [
                [$calc . 'retenciones/', 'Calculadora de retenciones (Ecuador)', 'Tax withholding calculator (Ecuador)'],
                [$calc . 'iva/', 'Calculadora de IVA (Ecuador)', 'VAT calculator (Ecuador)']
            ],
            '/\b(desempleo|empleos?|salari\w*|laboral(es)?|teletrabajo|trabajador(es)?)\b/' => [
                [$calc . 'sueldo-neto/', 'Calculadora de sueldo neto (Ecuador)', 'Net salary calculator (Ecuador)'],
                [$calc . 'liquidacion-laboral/', 'Calculadora de liquidación laboral (Ecuador)', 'Severance calculator (Ecuador)']
            ],
            '/\b(financier\w*|finanzas|inversion(es)?|creditos?|ahorro)\b/' => [
                [$calc . 'amortizacion/', 'Calculadora de amortización de préstamos', 'Loan amortization calculator'],
                [$calc . 'rentabilidad/', 'Calculadora de rentabilidad', 'Profitability calculator']
            ],
            '/\b(pymes?|mipymes?|microempresas?|empresas?|empresarial(es)?|contab\w*|emprend\w*)\b/' => [
                [$calc . 'punto-equilibrio/', 'Calculadora de punto de equilibrio', 'Break-even calculator'],
                [$calc . 'indicadores-financieros/', 'Calculadora de indicadores financieros', 'Financial ratios calculator']
            ]
        ];
        foreach ($topics as $pattern => $links) {
            if (preg_match($pattern, $text) === 1) return $links;
        }
        return [];
    }

    /** Enlaces a las herramientas gratuitas de Eucken. */
    private function thesisTools(string $locale): string
    {
        $en = $locale === 'en';
        $base = 'https://euckentesis.revistaeucken.com/herramientas/';
        $links = $this->topicLinks();
        $title = $links ? ['Herramientas relacionadas', 'Related tools (in Spanish)'] : ['Herramientas para su tesis', 'Free thesis tools (in Spanish)'];
        $links[] = [$base . 'calculadora-muestra.php', 'Calculadora de tamaño de muestra', 'Sample size calculator'];
        if (count($links) === 1) {
            array_unshift($links, [$base . 'matriz-consistencia.php', 'Matriz de consistencia', 'Consistency matrix']);
            $links[] = [$base . 'alfa-cronbach.php', 'Alfa de Cronbach', "Cronbach's alpha"];
        }

        $html = '<section class="item eucken-tesis-tools" aria-labelledby="eucken-tesis-heading">'
            . '<h2 class="label" id="eucken-tesis-heading">'
            . $this->escape($title[$en ? 1 : 0])
            . '</h2><div class="value"><ul style="margin:0;padding-left:18px">';

        foreach ($links as $link) {
            $html .= '<li><a href="' . $this->escape($link[0]) . '">'
                . $this->escape($link[$en ? 2 : 1]) . '</a></li>';
        }

        return $html . '</ul></div></section>';
    }

N;
$t = substr($t, 0, $ini) . rtrim($b, "\n") . "\n" . substr($t, $end);
$t = str_replace($pub, $pub . "            \$this->currentPublication = \$publication;\n", $t);
file_put_contents($f, $t); echo "Revista: enlaces por tema instalados\n";
PHP
php /tmp/eucken_e.php "$F"
php -l "$F" >/dev/null || { cp "$R/EditorialPublicDisplay.php" "$F"; echo "Revista: error de sintaxis, se restauro"; }
rm -f /tmp/eucken_e.php

if grep -q 'eucken-publicar' "$P"; then echo "Guias: ya estaba instalado"; else
cat > /tmp/eucken_f.php <<'PHP'
<?php if (strpos($_SERVER['SCRIPT_NAME'] ?? '', '/guias/') !== false): ?>
<section class="soft eucken-publicar"><div class="wrap diag">
<h2>¿Ya terminaste tu tesis? Publícala como artículo</h2>
<p>La Revista Científica Eucken recibe artículos de ciencias sociales y humanidades, que pasan por revisión de pares. Enviar un artículo no garantiza su publicación.</p>
<div class="actions"><a class="btn primary" href="https://revistaeucken.com/indes/index.php/home/about/submissions">Ver requisitos de envío</a> <a class="btn" href="https://euckentesis.revistaeucken.com/guias/convertir-tesis-en-articulo-cientifico.php">Cómo convertir tu tesis en artículo</a></div>
</div></section>
<?php endif ?>
PHP
  cat /tmp/eucken_f.php "$R/footer.php" > "$P"
  if php -l "$P" >/dev/null; then echo "Guias: invitacion instalada"; else cp "$R/footer.php" "$P"; echo "Guias: error de sintaxis, se restauro"; fi
  rm -f /tmp/eucken_f.php
fi

sleep 5
mal=0
echo "=== ARTICULOS"
for a in evolucion-desempleo-2023-2025 facturacion-electronica-pymes regimen-rimpe-rentabilidad-pymes teletrabajo-y-productividad-pymes educacion-financiera-y-toma-de-decisiones herramientas-digitales tradiciones-culturales-nicaragua neuroarquitectura; do
  h=$(ver "https://revistaeucken.com/indes/index.php/home/article/view/$a")
  echo "--- $a: $(tail -n 1 <<<"$h") | recuadro: $(grep -c 'item eucken-tesis-tools' <<<"$h") | $(tr '\n' ' ' <<<"$h" | grep -o 'eucken-tesis-heading">.*' | grep -oE '(calculadoras|herramientas)/[a-z-]+' | head -n 3 | cut -d/ -f2 | tr '\n' ' ')"
  case "$h" in *'eucken-tesis-tools'*'</html>'*'HTTP 200') ;; *) mal=1;; esac
done
if [ "$mal" = 1 ]; then cp "$R/EditorialPublicDisplay.php" "$F"; echo "Un articulo fallo: se restauro la version anterior de la revista"; fi
mal=0
echo "=== TESIS"
for g in guias/prueba-normalidad-tesis.php guias/alfa-cronbach-tesis.php guias/corregir-observaciones-tesis.php guias/ herramientas/calculadora-muestra.php; do
  h=$(ver "https://euckentesis.revistaeucken.com/$g?v=$(date +%s)")
  echo "--- $g: $(tail -n 1 <<<"$h") | invitacion: $(grep -c 'eucken-publicar' <<<"$h") | completa: $(grep -c '</html>' <<<"$h")"
  case "$h" in *'</html>'*'HTTP 200') ;; *) mal=1;; esac
done
if [ "$mal" = 1 ]; then cp "$R/footer.php" "$P"; echo "Una guia fallo: se restauro la version anterior de tesis"; fi
echo "Respaldo: $R"
echo "=== FIN"
)
