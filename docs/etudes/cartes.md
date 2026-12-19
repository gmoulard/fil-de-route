# Étude : fonds de carte

Faite le 2026-12-17, pour [RG-CAR-01](../02-regles-metier.md#rg-car-01) et [D-16](../07-decisions.md#d-16).

| Fond | Prix | Conditions | Choix |
|------|------|------------|-------|
| OpenStreetMap, serveurs de la fondation | Gratuit | [Règles d'usage](https://operations.osmfoundation.org/policies/tiles/) : mention visible, application identifiée, aucune garantie de service, pas de téléchargement pour le hors ligne | Retenu pour commencer |
| IGN au 1:25 000 (SCAN 25) | Licence annuelle | [Conditions de l'IGN](https://data.geopf.fr/annexes/ressources/documentation/conditions-de-licence.pdf) pour une application grand public | Non retenu |
| Plan IGN | Gratuit | Licence ouverte, France seulement | Possible plus tard |
| Hébergeur de cartes OpenStreetMap | Payant selon l'usage | Selon l'hébergeur ; certains permettent le hors ligne | À étudier si l'application grandit ([D-58](../07-decisions.md#d-58)) |

Les requêtes de cartes de Roadlink doivent porter le nom de Roadlink, pas celui de NautiLink : la fondation peut bloquer une application qui ne s'identifie pas.

Mise à jour du 2026-12-19 ([D-74](../07-decisions.md#d-74)) : les tuiles passent par le relais du serveur commun, qui les garde et plafonne ses demandes à OpenStreetMap (NL-D-424 : 60 par minute et 2 000 par jour pour tout le serveur) ; l'application ne s'adresse directement à OpenStreetMap qu'en secours, sous son propre nom ([RG-CAR-05](../02-regles-metier.md#rg-car-05), [Q-87](../06-questions-ouvertes.md#q-87), [Q-88](../06-questions-ouvertes.md#q-88)).
