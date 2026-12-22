#!/usr/bin/env python3
"""Comprueba los artículos y genera indice.json. Termina con error si algo falla."""
import json, re, sys, unicodedata
from pathlib import Path

RAIZ = Path(__file__).parent
CATEGORIAS = {"Ecuador", "Educación superior", "Ciencia e investigación", "Convocatorias", "IA y tecnología"}
CAMPOS = ["title", "slug", "category", "summary", "content", "source_name", "source_url", "focus_keyword",
          "search_phrases", "meta_title", "meta_description", "tags", "internal_links", "content_type",
          "social_fb", "social_ig", "social_li", "social_wa", "publicacion"]
SENSIBLE = re.compile(r"\b(iess|sri|impuest|tribut|ley|leyes|reforma|decret|jubila|pension|credito|tarjeta|banco|prestamo|salud|medic|asamblea|president|gobierno|eleccion)")


def simple(t):
    return "".join(c for c in unicodedata.normalize("NFD", t.lower()) if unicodedata.category(c) != "Mn")


def revisar(f):
    e = []
    try:
        a = json.loads(f.read_text(encoding="utf-8"))
    except ValueError as x:
        return [f"JSON no válido: {x}"]
    for c in CAMPOS:
        if not isinstance(a.get(c), str) or not a[c].strip():
            e.append(f"falta {c}")
    if e:
        return e
    if not re.fullmatch(r"\d{4}-\d{2}-\d{2}-[a-z0-9-]{5,120}\.json", f.name) or f.stem[11:] != a["slug"]:
        e.append("el archivo debe llamarse AAAA-MM-DD-slug.json")
    kw = a["focus_keyword"].lower().strip()
    url = f"https://revistaeucken.com/informa/n/{a['slug']}"
    reglas = [
        (35 <= len(a["title"]) <= 65, f"title: {len(a['title'])} caracteres (35 a 65)"),
        (kw in a["title"].lower(), "la frase objetivo no está en title"),
        (kw in a["summary"].lower(), "la frase objetivo no está en summary"),
        (len(a["meta_title"]) <= 65, "meta_title supera 65 caracteres"),
        (120 <= len(a["meta_description"]) <= 160, f"meta_description: {len(a['meta_description'])} caracteres (120 a 160)"),
        (400 <= len(re.sub(r"\]\(\S+\)", " ", a["content"]).split()) <= 1000, "content: debe tener de 400 a 1000 palabras"),
        (len(re.findall(r"^## \S", a["content"], re.M)) >= 3, "content: faltan subtítulos ##"),
        ("## Fuentes consultadas" in a["content"], "content: falta la sección Fuentes consultadas"),
        (a["content"].lstrip().startswith("**"), "content: debe empezar con la respuesta en negrita"),
        (a["category"] in CATEGORIAS, "category no permitida"),
        (a["content_type"] in ("noticia", "recurso"), "content_type no permitido"),
        (a["publicacion"] in ("auto", "revision"), "publicacion debe ser auto o revision"),
        (a["source_url"].startswith("https://"), "source_url debe empezar con https://"),
        (all(url in a[c] for c in ("social_fb", "social_li", "social_wa")), "falta el enlace de la nota en Facebook, LinkedIn o WhatsApp"),
        (all(re.match(r"https://([a-z]+\.)?revistaeucken\.com/", x) for x in a["internal_links"].split()), "internal_links: solo revistaeucken.com"),
    ]
    e += [m for ok, m in reglas if not ok]
    e += [f"{c}: contiene HTML" for c in CAMPOS if re.search(r"</?[a-z!]", a[c], re.I)]
    if a["publicacion"] == "auto" and SENSIBLE.search(simple(" ".join(a[c] for c in ("title", "summary", "tags", "focus_keyword")))):
        e.append("tema sensible: publicacion debe ser revision")
    return e


archivos = sorted((RAIZ / "articulos").glob("*.json"), reverse=True)
errores = {f.name: r for f in archivos if (r := revisar(f))}
slugs = [f.stem[11:] for f in archivos]
if len(slugs) != len(set(slugs)):
    errores["articulos"] = ["hay slugs repetidos"]
for n, r in errores.items():
    print(f"ERROR {n}:", *r, sep="\n  - ")
if errores:
    sys.exit(1)
(RAIZ / "indice.json").write_text(json.dumps([f.name for f in archivos[:20]], indent=1) + "\n", encoding="utf-8")
print(f"Correcto: {len(archivos)} artículo(s). indice.json actualizado.")
