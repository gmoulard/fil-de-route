#!/usr/bin/env python3
"""Fabrique les icônes de Fil de Route (TODO-3.4) dans toutes les tailles de
l'application, à partir du logo de docs/05-identite-marque.md (docs/marque/).
Demande cairosvg et Pillow. Sans argument."""
import io
import pathlib

import cairosvg
from PIL import Image

RACINE = pathlib.Path(__file__).resolve().parent.parent
APP = RACINE / "app"
ENCRE, SAPIN, VERSANT, CIEL, NEIGE, FIL = "#14231C", "#173B2D", "#9DBFAE", "#C5DDD6", "#F1F5F2", "#FFC61A"
PETIT = 64  # en dessous ou à cette taille en pixels : version simplifiée

# Logo complet (docs/marque/logo.svg), dessiné dans le carré 4..116.
PAYSAGE = (f'<rect x="-200" y="-200" width="520" height="520" fill="{SAPIN}"/>'
           f'<rect x="-200" y="-200" width="520" height="292" fill="{CIEL}"/>'
           f'<path d="M-200 78 L4 78 L38 38 L58 60 L74 44 L116 82 L320 82 V320 H-200Z" fill="{VERSANT}"/>'
           f'<path d="M38 38 L46 47 L41 45 L35 49 L31 46Z M74 44 L81 51 L76 50 L71 53 L68 50Z" fill="{NEIGE}"/>'
           f'<path d="M-200 92 L4 92 L30 76 L52 90 L80 72 L116 92 L320 92 V320 H-200Z" fill="{SAPIN}"/>')
ROSE = (f'<g transform="translate(86 30)"><path d="M0 -15 L3 -3 L15 0 L3 3 L0 15 L-3 3 L-15 0 L-3 -3Z" fill="{FIL}" stroke="{ENCRE}" stroke-width="1.5" stroke-linejoin="round"/>'
        f'<path d="M0 -15 L3 -3 L0 0Z M15 0 L3 3 L0 0Z M0 15 L-3 3 L0 0Z M-15 0 L-3 -3 L0 0Z" fill="{ENCRE}"/>'
        f'<path d="M6.5 -6.5 L2 0 L0 -2Z M6.5 6.5 L0 2 L2 0Z M-6.5 6.5 L-2 0 L0 2Z M-6.5 -6.5 L0 -2 L-2 0Z" fill="{ENCRE}"/>'
        f'<circle r="2" fill="#fff" stroke="{ENCRE}" stroke-width="1"/></g>')
TRACE = "M22 112 C30 96 52 104 56 90 S44 70 62 64 S72 52 74 46"
FILJ = (f'<path d="M14 140 L22 112" fill="none" stroke="{ENCRE}" stroke-width="11"/>'
        f'<path d="{TRACE}" fill="none" stroke="{ENCRE}" stroke-width="11" stroke-linecap="round"/>'
        f'<path d="M16 136 C18 126 20 118 22 112" fill="none" stroke="{FIL}" stroke-width="6"/>'
        f'<path d="{TRACE}" fill="none" stroke="{FIL}" stroke-width="6" stroke-linecap="round"/>'
        f'<circle cx="74" cy="46" r="6" fill="#fff" stroke="{ENCRE}" stroke-width="3"/>')
COMPLET = PAYSAGE + ROSE + FILJ

# Version simplifiée (docs/marque/logo-petit.svg).
TRACE2 = "M26 116 C34 96 62 100 58 80 S70 62 70 56"
SIMPLE = (f'<rect x="-200" y="-200" width="520" height="520" fill="{CIEL}"/>'
          f'<path d="M86 12 L92 30 L110 36 L92 42 L86 60 L80 42 L62 36 L80 30Z" fill="{FIL}" stroke="{ENCRE}" stroke-width="4" stroke-linejoin="round"/>'
          f'<path d="M-200 84 L4 84 L40 44 L64 70 L320 70 V320 H-200Z" fill="{VERSANT}"/>'
          f'<path d="M-200 96 L4 96 L40 80 L116 92 L320 92 V320 H-200Z" fill="{SAPIN}"/>'
          f'<path d="{TRACE2}" fill="none" stroke="{ENCRE}" stroke-width="20" stroke-linecap="round"/>'
          f'<path d="{TRACE2}" fill="none" stroke="{FIL}" stroke-width="11" stroke-linecap="round"/>')

# Icône monochrome d'Android 13 : rose et fil en blanc, sans fond.
MONO = ('<path d="M86 14 L91 29 L106 34 L91 39 L86 54 L81 39 L66 34 L81 29Z" fill="#fff"/>'
        f'<path d="{TRACE}" fill="none" stroke="#fff" stroke-width="9" stroke-linecap="round"/>')

CARRE = "4 4 112 112"
ADAPTATIF = "-33 -33 186 186"  # Android ne montre que les deux tiers du centre (72 dp sur 108).


def image(corps, taille, boite=CARRE, arrondi=0):
    x, y, l, h = (float(v) for v in boite.split())
    coupe = (f'<clipPath id="c"><rect x="{x}" y="{y}" width="{l}" height="{h}" rx="{l * arrondi / 100}"/></clipPath>'
             if arrondi else "")
    groupe = f'<g clip-path="url(#c)">{corps}</g>' if arrondi else corps
    svg = f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{boite}" width="{taille}" height="{taille}"><defs>{coupe}</defs>{groupe}</svg>'
    return Image.open(io.BytesIO(cairosvg.svg2png(svg.encode(), output_width=taille, output_height=taille)))


def dessin(taille):
    return SIMPLE if taille <= PETIT else COMPLET


for p in sorted(APP.glob("ios/Runner/Assets.xcassets/AppIcon.appiconset/*.png")):
    t = Image.open(p).width
    image(dessin(t), t).convert("RGB").save(p)  # l'App Store refuse la transparence ; iOS arrondit les coins
for p in sorted(APP.glob("android/app/src/main/res/mipmap-*/ic_launcher*.png")):
    t = Image.open(p).width
    if p.stem.endswith("monochrome"):
        image(MONO, t, boite=ADAPTATIF).save(p)
    elif p.stem.endswith("background"):
        image(PAYSAGE, t, boite=ADAPTATIF).save(p)
    elif p.stem.endswith("foreground"):
        image(ROSE + FILJ, t, boite=ADAPTATIF).save(p)
    else:
        image(dessin(t), t, arrondi=27).save(p)
image(COMPLET, 256, arrondi=27).save(APP / "assets/logo-fil-de-route.png")
