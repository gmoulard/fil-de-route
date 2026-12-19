#!/usr/bin/env python3
"""Vérifie les documents : identifiants définis une seule fois, tout identifiant
cité est défini, liens et ancres internes valables. Les identifiants de NautiLink
(préfixe NL-) ne sont pas vérifiés. Sans argument ; code de sortie 1 en cas d'erreur."""
import pathlib
import re
import sys
import unicodedata

RACINE = pathlib.Path(__file__).resolve().parent.parent
HORODATAGE = r"\d{1,2}[a-z]{3}\d{2}-\d\d:\d\d-\d{1,3}"  # 6may26-22:12-583
IDENTIFIANT = re.compile(
    r"(?<![\w-])(RG-[A-Z]+-\d\d|Q-\d\d|D-\d\d|TODO-\d+\.\d+|LOT-\d+|(?:Q|D|TODO)-" + HORODATAGE + r")(?![\w])"
)
erreurs = []


def ancre(titre):
    titre = re.sub(r"<[^>]+>|[`*]", "", titre)
    titre = re.sub(r"\[([^\]]*)\]\([^)]*\)", r"\1", titre).strip().lower()
    garde = "".join(c for c in titre if c in " -_" or unicodedata.category(c)[0] in "LN")
    return garde.replace(" ", "-")


fichiers = sorted(p for p in RACINE.rglob("*.md") if ".git" not in p.parts)
textes = {p: p.read_text(encoding="utf-8") for p in fichiers}
ancres, definis = {}, {}
for p, t in textes.items():
    posees = re.findall(r'<a id="([^"]+)"></a>', re.sub(r"`[^`\n]*`", "", t))
    ancres[p] = set(posees) | {ancre(m) for m in re.findall(r"^#+ (.+)$", t, re.M)}
    for a in posees:
        definis.setdefault(a.upper(), []).append(p)
    if p.parent.name == "todo":
        for a in re.findall(r"^- \[.\] \*\*(TODO-(?:[\d.]+|" + HORODATAGE + r"))\*\*|^\| (LOT-\d+) \|", t, re.M):
            definis.setdefault((a[0] or a[1]).upper(), []).append(p)
for i, ou in definis.items():
    if len(ou) > 1:
        erreurs.append(f"{i} défini {len(ou)} fois")
for p, t in textes.items():
    nom = p.relative_to(RACINE)
    hors_code = re.sub(r"```.*?```", "", t, flags=re.S)
    for i in sorted(set(IDENTIFIANT.findall(hors_code))):
        if i.upper() not in definis:
            erreurs.append(f"{nom} : {i} cité mais non défini")
    for cible in re.findall(r"\]\((?!https?:|mailto:)([^)\s]+)\)", re.sub(r"`[^`]*`", "", hors_code)):
        chemin, _, a = cible.partition("#")
        f = (p.parent / chemin).resolve() if chemin else p
        if not f.exists():
            erreurs.append(f"{nom} : fichier absent {cible}")
        elif a and f in ancres and a not in ancres[f]:
            erreurs.append(f"{nom} : ancre absente {cible}")
print("\n".join(erreurs) or f"{len(fichiers)} documents vérifiés, aucune erreur")
sys.exit(bool(erreurs))
