"""Fond des écrans de l'application (D-35) : paysage à courbes de niveau des
maquettes (docs/maquettes/source/paysage.py), en clair et en sombre.
Usage : python3 outils/fond.py  -> app/assets/paysage.png, paysage-sombre.png"""
import pathlib, sys
import cairosvg
R = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(R / 'docs/maquettes/source'))
import paysage as p

SOMBRE = dict(SKY='#0E1F18', SUN='#FFC61A', FAR='#16352A', FARS='#132E24', SNOW='#2A4A3E',
              MID='#1A3D30', MIDS='#16352A', H1='#1D4234', H2='#173B2D', FG='#10261D')
for nom, couleurs in (('paysage', {}), ('paysage-sombre', SOMBRE)):
    for k, v in couleurs.items():
        setattr(p, k, v)
    svg = p.accueil().replace('aria-hidden="true"', 'xmlns="http://www.w3.org/2000/svg"')
    cairosvg.svg2png(bytestring=svg.encode(), write_to=str(R / f'app/assets/{nom}.png'), output_width=780)
