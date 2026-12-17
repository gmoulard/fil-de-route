#!/usr/bin/env python3
"""Fabrique les images des stores de Fil de Route (TODO-3.4) dans docs/stores/ :
icône, bannière Google Play et captures légendées à partir des maquettes.
Demande Playwright (Chromium) et l'accès à Google Fonts. Sans argument."""
import base64
import os
import pathlib

from playwright.sync_api import sync_playwright

RACINE = pathlib.Path(__file__).resolve().parent.parent
SORTIE = RACINE / "docs/stores"
MAQ = RACINE / "docs/maquettes"
LOGO = (RACINE / "docs/marque/logo.svg").read_text()

# (fichier de maquette, titre, sous-titre) : textes au « vous », sans « gratuit ».
CAPTURES = [
    ("main.png", "Dites comment vous partez", "Balade, marche, roller ou vélo : vos amis sont prévenus."),
    ("encours.png", "Vos amis savent que tout va bien", "Votre position part toutes les 5 minutes."),
    ("proches.png", "Ils suivent votre fil", "Une page réservée à vos amis, sans rien installer."),
    ("vitesse.png", "Vitesse et cap", "Lisibles en plein effort, et la nuit."),
    ("book.png", "Votre book d'aventures", "Chaque sortie y prend sa place."),
]
TAILLES = {"ios": (1290, 2796), "android": (1080, 1920)}

TETE = """<!doctype html><html lang="fr"><head><meta charset="utf-8">
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Bricolage+Grotesque:wght@800&family=Figtree:wght@500&display=block">
<style>body{margin:0}*{box-sizing:border-box}</style></head><body>"""


def paysage(l, h, haut):
    """Montagnes en aplats sur le bas de l'image, à partir de la hauteur haut."""
    def y(f):
        return haut + (h - haut) * f
    return (f'<svg width="{l}" height="{h}" viewBox="0 0 {l} {h}" style="position:absolute;inset:0" aria-hidden="true">'
            f'<rect width="{l}" height="{h}" fill="#C5DDD6"/>'
            f'<path d="M0 {y(.25)} L{l*.18} {y(0)} L{l*.34} {y(.18)} L{l*.55} {y(-.08)} L{l*.78} {y(.2)} L{l} {y(.05)} V{h} H0Z" fill="#9DBFAE"/>'
            f'<path d="M0 {y(.5)} L{l*.25} {y(.35)} L{l*.5} {y(.52)} L{l*.75} {y(.33)} L{l} {y(.48)} V{h} H0Z" fill="#2E6049"/>'
            f'<path d="M0 {y(.72)} L{l*.3} {y(.62)} L{l*.62} {y(.75)} L{l} {y(.6)} V{h} H0Z" fill="#173B2D"/></svg>')


def capture(l, h, maquette, titre, sous_titre):
    image = base64.b64encode((MAQ / maquette).read_bytes()).decode()
    marge = round(l * .08)
    tel = round(l * .78)
    return (TETE + f'<div style="position:relative;width:{l}px;height:{h}px;overflow:hidden">'
            + paysage(l, h, h * .55)
            + f'<div style="position:absolute;top:{marge}px;left:{marge}px;right:{marge}px;display:flex;flex-direction:column;gap:{l*.02}px">'
            f'<div style="font-family:\'Bricolage Grotesque\';font-weight:800;font-size:{l*.075}px;line-height:1.05;color:#14231C">{titre}</div>'
            f'<div style="font-family:Figtree;font-weight:500;font-size:{l*.038}px;line-height:1.3;color:#4B5F55">{sous_titre}</div>'
            f'<svg width="{l*.5}" height="{l*.03}" viewBox="0 0 360 18" preserveAspectRatio="none" aria-hidden="true"><path d="M4 9 C60 -2 90 18 150 9 S260 0 356 9" fill="none" stroke="#FFC61A" stroke-width="7" stroke-linecap="round"/></svg></div>'
            f'<div style="position:absolute;left:{(l-tel)/2}px;top:{h*.27}px;width:{tel}px;bottom:-{l*.1}px;border:{l*.018}px solid #14231C;border-bottom:0;'
            f'border-radius:{l*.07}px {l*.07}px 0 0;overflow:hidden;background:#F1F5F2">'
            f'<img src="data:image/png;base64,{image}" style="width:100%;display:block"></div></div></body></html>')


def banniere():
    return (TETE + '<div style="position:relative;width:1024px;height:500px;overflow:hidden">' + paysage(1024, 500, 250)
            + '<div style="position:absolute;left:72px;top:96px;display:flex;align-items:center;gap:36px">'
            + LOGO.replace('viewBox', 'width="170" height="170" viewBox', 1)
            + '<div style="display:flex;flex-direction:column;gap:8px"><div style="font-family:\'Bricolage Grotesque\';font-weight:800;font-size:84px;line-height:1;color:#14231C">Fil de Route</div>'
            '<div style="font-family:Figtree;font-weight:500;font-size:30px;color:#14231C">Le road book de vos aventures.</div></div></div></div></body></html>')


def icone():
    return TETE + LOGO.replace('viewBox="0 0 120 120"', 'width="512" height="512" viewBox="4 4 112 112"', 1).replace('rx="30"', 'rx="0"') + "</body></html>"


with sync_playwright() as p:
    # CHROMIUM : chemin d'un Chromium déjà installé, si Playwright n'a pas le sien.
    navigateur = p.chromium.launch(executable_path=os.environ.get("CHROMIUM"))

    def rendre(html, l, h, chemin):
        page = navigateur.new_page(viewport={"width": l, "height": h})
        page.set_content(html, wait_until="networkidle")
        page.evaluate("document.fonts.ready")
        chemin.parent.mkdir(parents=True, exist_ok=True)
        page.screenshot(path=str(chemin), clip={"x": 0, "y": 0, "width": l, "height": h})
        page.close()

    rendre(icone(), 512, 512, SORTIE / "android/icone-512.png")
    rendre(banniere(), 1024, 500, SORTIE / "android/banniere-1024x500.png")
    for magasin, (l, h) in TAILLES.items():
        for n, (maquette, titre, sous_titre) in enumerate(CAPTURES, 1):
            rendre(capture(l, h, maquette, titre, sous_titre), l, h, SORTIE / f"{magasin}/capture-{n}-{maquette}")
    navigateur.close()
