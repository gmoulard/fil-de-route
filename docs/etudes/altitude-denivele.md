# Étude : service d'altitude pour le dénivelé (TODO-2.3)

Faite le 2026-12-19, pour [D-53](../07-decisions.md#d-53) et [RG-BOK-04](../02-regles-metier.md#rg-bok-04). **Statut : candidats listés d'après la connaissance de l'auteur, conditions et quotas non relus sur les sites officiels ; aucun essai** (dépend de TODO-4.7, sorties réelles). Choix : [D-67](../07-decisions.md#d-67), à essayer avant de le figer.

## 1. Besoin

Une altitude de terrain par point du tracé (un point toutes les 5 minutes, [RG-SOR-03](../02-regles-metier.md#rg-sor-03)), pour sommer les montées. L'altitude GPS gonfle le dénivelé (D-53). Appel fait par le serveur à la fin de la sortie, jamais depuis le téléphone ; résultat gardé avec l'aventure.

## 2. Candidats (à vérifier un par un)

| Service | Données | Points à contrôler |
|---------|---------|--------------------|
| IGN, service d'altimétrie de la Géoplateforme | RGE ALTI, très fin en France | France seulement ; quota, gratuité, licence |
| Open-Meteo, API d'élévation | Copernicus DEM, 90 m, mondial | Usage non commercial gratuit : l'abonnement payant de Roadlink peut exiger une offre commerciale |
| Open-Elevation / OpenTopoData | SRTM, ASTER, EU-DEM | Hébergement public limité ; auto-hébergement possible (jeux de données lourds) |
| Mapbox Terrain / Google Elevation | Mondial | Payants ; conditions d'usage sur le stockage du résultat |

Piste d'organisation (non validée) : un seul service mondial gratuit, ou IGN en France puis un mondial ailleurs.

## 3. Méthode d'essai (reste à faire)

Trois sorties de dénivelé connu (balisage, topo, ou relevé d'un autre appareil) ; pour chacune : dénivelé du service, dénivelé de l'altitude GPS brute, écart en mètres et en pourcentage. Un point toutes les 5 minutes lisse le relief : mesurer aussi l'effet de ce pas.

## 4. Question à poser à l'utilisateur (proposition non validée)

Décidé : [D-67](../07-decisions.md#d-67) (service mondial gratuit, essai sur trois sorties, IGN en France si l'écart est trop grand).
