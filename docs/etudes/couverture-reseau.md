# Couverture du réseau mobile à terre

Étude des demandes de l'utilisateur du 2026-12-17 : « Pour Roadlink, comment prévoir les zones où le téléphone n'aura pas de réseau ? », « Tu peux intégrer la couverture réseau dans l'application ? », puis « dans les messages d'alerte, indiquer quel est le taux de couverture, où trouver l'info et donner les cartes avec le bon [opérateur], pour aider les personnes à savoir s'il y a un risque ».

L'utilisateur a demandé de ne pas modifier le code : cette étude dit ce qu'il faut faire. La partie commune (données de l'Arcep, opérateur du téléphone, serveur, alerte de retard) est dans l'étude de NautiLink, qui fait foi : [couverture-reseau.md de NautiLink](https://github.com/gmoulard/nautilink/blob/main/docs/etudes/couverture-reseau.md) (questions NL-Q-112 à NL-Q-116, lots NL-LOT-53 et NL-LOT-54). Ce document ne dit que ce qui change à terre. Choix propres à Roadlink : tranchés le 2026-12-17 ([D-36](../07-decisions.md#d-36)) ; travail : [TODO](../todo/TODO.md) (LOT-13).

> **État** : rédigé le 2026-12-17. **Rien n'est codé.**

## 1. Pourquoi c'est plus important à terre

- Les sorties de Roadlink passent par des vallées, des forêts et la montagne, où le réseau manque souvent ; le [cahier des charges](../01-cahier-des-charges.md#5-risques) en fait un risque (« Zones sans réseau »).
- Après le délai choisi au départ (1 heure à la première sortie) sans point, le serveur prévient tous les amis ([RG-VEI-04](../02-regles-metier.md#rg-vei-04)). Le message dit aujourd'hui, en général, que c'est fréquent dans une zone sans réseau ([RG-VEI-05](../02-regles-metier.md#rg-vei-05)). Avec les cartes de l'Arcep, il peut dire si **ce lieu-là** est couvert : l'alerte devient plus utile et reste crédible.
- La page de suivi affiche « Pas de réseau » quand aucun point n'est arrivé depuis le délai choisi au départ ([D-38](../07-decisions.md#d-38)) ([RG-SOR-06](../02-regles-metier.md#rg-sor-06)) et explique que les points arrivent plus tard sans réseau ([RG-WEB-03](../02-regles-metier.md#rg-web-03)). Elle peut montrer la couverture autour du dernier point.
- Les cartes de l'Arcep décrivent la couverture **dehors** (et dedans) : c'est le cas d'un randonneur ou d'un cycliste. Elles disent moins bien ce qui se passe en voiture ou en train.

## 2. Ce que Roadlink ajouterait

### 2.1 Alerte « Aucune position » renseignée

Tranché dans NautiLink le 2026-12-17 (NL-D-378, règle NL-RG-NOT-11) : niveau au dernier point, taux de couverture dans un rayon égal à la distance parcourue en 1 heure à la vitesse moyenne (entre 2 et 20 km : environ 4 km à pied, 15 à 20 km à vélo), carte et liens, **pas de phrase d'aide** ; une phrase dans la notification ; rien dans les SMS du serveur ; une ligne dans l'e-mail SOS. Roadlink le reprend avec ses mots (*voyageur*, *sortie*, *points*), sans mot marin ([RG-APP-07](../02-regles-metier.md#rg-app-07)). La phrase générale de [RG-VEI-05](../02-regles-metier.md#rg-vei-05) reste. Exemple d'e-mail :

```text
Aucune position de Léa depuis 14:32 (13:32 UTC). C'est fréquent dans une zone sans réseau.
Dernier point connu : 14:32, https://maps.google.com/?q=45.0921,6.0712

Réseau mobile au dernier point connu
Orange, d'après la carte théorique de l'Arcep (2026 T2) :
- Internet (points) : pas de couverture
- Appels et SMS : couverture limitée
- Dans un rayon de 4 km : 20 % de la zone couverte en Internet
Carte de couverture : <lien vers la page de suivi, couche « Couverture »>
Vérifier sur le site de l'Arcep : https://monreseaumobile.arcep.fr
Carte théorique, qui ne garantit rien : suivez la conduite à tenir ci-dessous.

Que faire : appeler Léa ; sans réponse, prévenir les secours au 112 en donnant cette position.
```

- La conduite à tenir de [RG-SOS-03](../02-regles-metier.md#rg-sos-03) reste la même dans tous les cas.
- **SOS** : l'e-mail SOS d'une sortie porte aussi la ligne « Réseau <opérateur> au point du SOS » (NL-RG-NOT-11).

### 2.2 Page de suivi

> **Tranché** ([D-36](../07-decisions.md#d-36), [RG-SOR-06](../02-regles-metier.md#rg-sor-06)) : la ligne sous « Pas de réseau » est retenue.

- Sous « Pas de réseau » ([RG-SOR-06](../02-regles-metier.md#rg-sor-06)), une ligne : « Zone peu couverte par Orange d'après l'Arcep » ou « Zone couverte par Orange d'après l'Arcep ».
- Couche « Couverture » sur la carte de la page, avec la légende, la source et un lien vers « Mon réseau mobile ». C'est la carte « avec le bon opérateur » donnée par l'alerte : pas besoin d'une page à part, comme dans NautiLink.

### 2.3 Application

Tranché dans NautiLink le 2026-12-17 (NL-D-380, règles NL-RG-NAV-58 et NL-RG-NAV-59) : bouton « Couverture » désactivé par défaut, couverture gardée 30 km autour du départ, pointillé quand les points arrivent avec plus de 10 minutes de retard, pas d'avertissement au départ. Propre à Roadlink, tranché ([D-36](../07-decisions.md#d-36)) : pas de carte sur l'écran de départ ; rappel du 112 retenu ([RG-SOS-04](../02-regles-metier.md#rg-sos-04)) ; la couverture gardée s'affiche sur le fond uni ([RG-CAR-02](../02-regles-metier.md#rg-car-02)).

- ~~**Départ** : sur l'écran de départ, une carte de la couverture autour de soi~~ (écartée, [D-36](../07-decisions.md#d-36)).
- **Sortie en cours** ([RG-SOR-04](../02-regles-metier.md#rg-sor-04)) : couche « Couverture » sur la carte. Au départ, avec du réseau, les dalles de couverture de l'opérateur sont gardées sur le téléphone autour du départ. [RG-CAR-02](../02-regles-metier.md#rg-car-02) interdit les cartes hors ligne d'OpenStreetMap, pas ces dalles, qui viennent du serveur commun : sans réseau, le tracé s'affiche sur un fond uni avec la couverture par-dessus.
- **Logbook** ([RG-LOG-01](../02-regles-metier.md#rg-log-01)) : tronçons dont les points sont arrivés en retard, en pointillé (« Points arrivés en retard (pas de réseau ?) »).
- **SOS** : après un SOS ([RG-SOS-04](../02-regles-metier.md#rg-sos-04)), si l'opérateur du voyageur ne capte pas à cet endroit, rappeler que le 112 passe par le réseau de n'importe quel opérateur. Retenu ([D-36](../07-decisions.md#d-36)) ; à relire avec le texte de [Q-11](../06-questions-ouvertes.md#q-11).
- **Paramètres** ([RG-PRM-01](../02-regles-metier.md#rg-prm-01)) : « Réseau de mon téléphone », repris de NautiLink (NL-RG-PRM-10, tranché par NL-D-379) : réglage gardé par téléphone ; opérateur inconnu, les quatre opérateurs dans l'alerte.
- **Carte des trous de réseau vécus** (NL-D-382, NL-RG-NAV-60) : les points arrivés en retard des sorties comptent aussi, par cases de 100 m, sauf pour un compte qui désactive « Contribuer à la carte des trous de réseau » (NL-RG-PRM-11, réglage du compte, donc commun aux deux applications) ; utile en montagne, où les cartes de l'Arcep sont théoriques.

## 3. Ce qui reste commun

Données de l'Arcep, préparation de la grille et des dalles, opérateur du téléphone, couverture au point, alerte de retard et page de couverture se font une seule fois, dans le dépôt NautiLink, sur une branche, et ne sont mis en service qu'avec l'accord de l'utilisateur ([D-25](../07-decisions.md#d-25)). Roadlink ajoute ses textes et ses écrans.

| Action de Roadlink | Contenu | Action de NautiLink dont elle dépend |
|------------------------|---------|--------------------------------------|
| TODO-2.6 | Cette étude ; points à vérifier à terre | NL-TODO-2.86 |
| TODO-1.6 | Décisions ([D-36](../07-decisions.md#d-36)), réalisée | NL-TODO-1.34 |
| TODO-4.10 | Alerte d'une sortie renseignée, textes à terre | NL-TODO-4.59, TODO-4.4 |
| TODO-5.17 | Départ, sortie en cours, logbook, SOS, « Paramètres » | NL-TODO-5.94, NL-TODO-5.95 |
| TODO-6.4 | Page de suivi | NL-TODO-6.61, TODO-6.1 |

## 4. À vérifier à terre (TODO-2.6)

1. Cinq lieux de randonnée connus pour manquer de réseau (fond de vallée des Alpes, Pyrénées, Cévennes, Vosges, Morvan) : niveau donné par la grille et constat sur place.
2. Vitesse moyenne d'une sortie pour le rayon (NL-RG-NOT-11) : moyenne depuis le départ, pauses comprises ou non.
3. Taille des dalles gardées sur le téléphone pour un rayon de 30 km.
