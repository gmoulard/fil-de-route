# Étude : plan IGN comme second fond de carte en France

Faite le 2026-12-19, pour [TODO-9.1](../todo/TODO.md). Complète [cartes.md](cartes.md). Les conditions ci-dessous viennent de la documentation publique de la Géoplateforme (non relue en ligne pendant cette étude : à vérifier avant la réalisation).

## Faits

- Service : Géoplateforme de l'IGN, `https://data.geopf.fr/wmts`, couche `GEOGRAPHICALGRIDSYSTEMS.PLANIGNV2` (Plan IGN), tuiles 256 px, matrice `PM` (Web Mercator, même grille que les tuiles OpenStreetMap).
- Accès sans clé pour les couches libres, sous Licence ouverte Etalab 2.0 : usage libre, y compris commercial, avec mention de la source « IGN ».
- Couverture : France (métropole et outre-mer) ; hors de France, les tuiles sont vides.
- Pas de garantie de service chiffrée ; un usage massif peut être limité.

## Pistes

1. Second choix dans « Réglages » : « Plan IGN », proposé seulement quand la position ou la sortie est en France.
2. Bascule automatique hors de France vers OpenStreetMap.
3. Mention « © IGN » visible sur la carte.

## Coût

Aucun coût de service. Développement estimé : environ 1 jour (source de tuiles, réglage, mention, tests).

## Plan de réalisation

Source de tuiles WMTS dans la carte, réglage mémorisé, mention, test de repli hors France. Non commencé : le choix de proposer ce fond et de la bascule automatique a été décidé ([D-71](../07-decisions.md#d-71)).
