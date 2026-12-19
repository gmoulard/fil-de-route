# Roadlink — Maquettes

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

| Confirmation du SOS | Que faire maintenant | Tout va bien ? | Réglage de la veille |
|---|---|---|---|
| ![Confirmation du SOS](sos-confirmation.png) | ![Que faire maintenant](que-faire.png) | ![Tout va bien ?](tout-va-bien.png) | ![Veille dans Paramètres](parametres-veille.png) |

Ces quatre écrans (TODO-3.2, [RG-SOS-02](../02-regles-metier.md#rg-sos-02), [RG-SOS-04](../02-regles-metier.md#rg-sos-04), [RG-VEI-01](../02-regles-metier.md#rg-vei-01), [RG-VEI-02](../02-regles-metier.md#rg-vei-02)) sont en HTML simple dans `source/ecrans-sos.html`, exportés par `node source/rendu-sos.js <dossier des PNG>`.

| Départ | Inviter | Invitation reçue | Sortie en cours |
|---|---|---|---|
| ![Départ](groupe-depart.png) | ![Inviter](groupe-inviter.png) | ![Rejoindre](groupe-rejoindre.png) | ![En cours](groupe-encours.png) |

Ces quatre écrans (TODO-3.3, [RG-GRP-01](../02-regles-metier.md#rg-grp-01) à [RG-GRP-03](../02-regles-metier.md#rg-grp-03)) sont dans `source/ecrans-groupe.html`, exportés par `node source/rendu-groupe.js <dossier des PNG>`. Les libellés sont des exemples, non validés.
