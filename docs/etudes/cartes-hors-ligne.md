# Étude : cartes hors ligne et hébergeur de cartes

Faite le 2026-12-19, pour [TODO-9.2](../todo/TODO.md) et [D-58](../07-decisions.md#d-58). Complète [cartes.md](cartes.md). Les tarifs sont des ordres de grandeur à vérifier chez chaque hébergeur avant décision.

## Contrainte

Les [règles d'usage des tuiles OpenStreetMap](https://operations.osmfoundation.org/policies/tiles/) interdisent le téléchargement massif pour le hors ligne : les serveurs de la fondation ne conviennent pas à des cartes hors ligne.

## Options

| Option | Principe | Coût (ordre de grandeur) | Remarque |
|--------|----------|--------------------------|----------|
| Hébergeur de tuiles (MapTiler, Stadia Maps, Thunderforest…) | Tuiles vectorielles ou images, hors ligne selon les conditions | De 0 à quelques dizaines d'euros par mois, puis selon les requêtes | Vérifier que le hors ligne est permis |
| Serveur propre (Protomaps, fichier PMTiles + stockage objet) | Un fichier de cartes par région, servi depuis un stockage | Stockage et sortie réseau : quelques euros par mois pour la France | Données OpenStreetMap sous licence ODbL, mention obligatoire |
| Fichier de région téléchargé dans l'application | Même fichier PMTiles ou MBTiles téléchargé par l'utilisateur | France environ 1 à 3 Go selon les niveaux de zoom | Faisable avec `flutter_map` et un fournisseur de tuiles local |

## Plan de réalisation (non validé)

1. Hébergeur écarté : pas de serveur de cartes, cache des tuiles déjà vues ([D-72](../07-decisions.md#d-72)).
2. Fabriquer ou récupérer les fichiers par région.
3. Écran « Cartes hors ligne » : liste, téléchargement, suppression, espace utilisé.
4. Tests sur téléphone sans réseau.

Estimation : 5 à 8 jours après décision.
