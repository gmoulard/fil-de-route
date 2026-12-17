# Fil de Route — Maquettes

Maquettes du 2026-12-17 ([D-15](../07-decisions.md#d-15)). Les textes sont des exemples ; les règles citées font foi.

| Accueil | Départ, première fois | Départ, fois suivantes | Sortie en cours |
|---|---|---|---|
| ![Accueil](accueil.png) | ![Départ](main.png) | ![Départ, fois suivantes](departsuivant.png) | ![Sortie en cours](encours.png) |

| Vitesse et cap | Vitesse en pleine page | Cap en pleine page | La nuit |
|---|---|---|---|
| ![Vitesse et cap](vitesse.png) | ![Vitesse](vitesseplein.png) | ![Cap](capplein.png) | ![Nuit](vitessenuit.png) |

| Page de suivi | Logbook | Book | Mes amis | Paramètres |
|---|---|---|---|---|
| ![Page de suivi](proches.png) | ![Logbook](logbook.png) | ![Book](book.png) | ![Mes amis](amis.png) | ![Paramètres](parametres.png) |

Les écrans sont dessinés par `source/build.py` et `source/paysage.py` (Python, numpy, contourpy), à lancer dans un dossier qui contient un sous-dossier `project/`. Les paysages portent des courbes de niveau, pas de rangées de sapins. `source/rendu.js` (Node, Playwright) exporte les PNG : `node rendu.js project/ <dossier des PNG>`.

Restent à dessiner : SOS et « Que faire maintenant » (TODO-3.2), partir à plusieurs (TODO-3.3).
