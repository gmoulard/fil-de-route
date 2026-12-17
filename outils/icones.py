#!/usr/bin/env python3
"""Fabrique l'icône provisoire de Fil de Route (TODO-3.4) dans toutes les tailles
de l'application. Demande cairosvg et Pillow. Sans argument."""
import io
import pathlib
import re

import cairosvg
from PIL import Image

APP = pathlib.Path(__file__).resolve().parent.parent / "app"
SAPIN, MONT, MONT2, NEIGE, FIL, CIEL = "#173B2D", "#8DB3AB", "#5E8F84", "#F2F8F6", "#FFC61A", "#C5DDD6"

# Dessin dans un carré de 100 : ciel, deux montagnes, colline, fil jaune en sentier.
FOND = f'<rect width="100" height="100" fill="{CIEL}"/>'
MONTS = (f'<path d="M44 70L70 33L104 80L104 100H44Z" fill="{MONT2}"/><path d="M70 33L60.500 46.500L66 44.500L70 50L75 44L80 47Z" fill="{NEIGE}"/>'
         f'<path d="M-6 82L34 21L70 74V100H-6Z" fill="{MONT}"/><path d="M34 21L22.500 38.500L30 35.500L34.500 43L40 35L46 38.700Z" fill="{NEIGE}"/>')
COLLINE = f'<path d="M-6 73C18 60 42 64 60 69S92 74 106 66V106H-6Z" fill="{SAPIN}"/>'
FILJ = f'<path d="M38 101C62 95 70 87 54 82S48 73 62 69" fill="none" stroke="{FIL}" stroke-width="7.500" stroke-linecap="round"/>'
MONO = ('<path d="M22 66L41 34L52 51L60 41L78 66Z" fill="#fff"/>'
        '<path d="M38 79C54 79 62 75 52 72" fill="none" stroke="#fff" stroke-width="4.500" stroke-linecap="round"/>')


def image(corps, taille, boite="0 0 100 100", arrondi=0):
    coupe = f'<clipPath id="c"><rect width="100" height="100" rx="{arrondi}"/></clipPath>' if arrondi else ""
    groupe = f'<g clip-path="url(#c)">{corps}</g>' if arrondi else corps
    svg = f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{boite}" width="{taille}" height="{taille}"><defs>{coupe}</defs>{groupe}</svg>'
    return Image.open(io.BytesIO(cairosvg.svg2png(svg.encode(), output_width=taille, output_height=taille)))


TOUT = FOND + MONTS + COLLINE + FILJ
for p in sorted(APP.glob("ios/Runner/Assets.xcassets/AppIcon.appiconset/*.png")):
    image(TOUT, Image.open(p).width).convert("RGB").save(p)  # l'App Store refuse la transparence
for p in sorted(APP.glob("android/app/src/main/res/mipmap-*/ic_launcher*.png")):
    t = Image.open(p).width
    if p.stem.endswith("monochrome"):
        image(MONO, t).save(p)
    elif p.stem.endswith("background"):
        # Icône adaptative : Android ne montre que les deux tiers du centre.
        image(FOND.replace('width="100" height="100"', 'x="-50" y="-50" width="200" height="200"'), t, boite="-25 -25 150 150").save(p)
    elif p.stem.endswith("foreground"):
        # La colline et le sentier continuent dans la marge.
        image(MONTS + COLLINE.replace("M-6 73", "M-60 73L-6 73").replace("106 66V106H-6Z", "106 66L160 66V160H-60Z") + FILJ.replace("M38 101", "M14 124C20 106 28 103 38 101"), t, boite="-25 -25 150 150").save(p)
    else:
        image(TOUT, t, arrondi=22).save(p)
image(TOUT, 256, arrondi=22).save(APP / "assets/logo-fil-de-route.png")
(APP / "assets/logo-nautilink.png").unlink(missing_ok=True)
