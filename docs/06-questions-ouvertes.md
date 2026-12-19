# Roadlink — Questions ouvertes et études

Tout ce qui n'est pas encore décidé est ici, et seulement ici. Chaque question a un identifiant `Q-nn` stable, cité par les autres documents.

- **Priorité** : *bloquant* (à trancher avant de développer la fonction concernée), *lancement* (avant la mise en service), *plus tard*.
- **Proposition** : choix suggéré, **non validé**. Ne pas le développer tant que le porteur du projet ne l'a pas confirmé.
- Quand une question est tranchée : ajouter une décision dans [07-decisions.md](07-decisions.md), reporter la règle dans [02-regles-metier.md](02-regles-metier.md) et les autres documents, puis supprimer la question d'ici. Son identifiant n'est pas réutilisé.

## <a id="q-87"></a>Q-87 — Rappel du 112 après un SOS quand l'opérateur du téléphone est inconnu

- Priorité : lancement.
- Question : [RG-SOS-04](02-regles-metier.md#rg-sos-04) ajoute « Le 112 passe par le réseau de tous les opérateurs. » quand l'opérateur du téléphone n'a pas de couverture pour les appels au point du SOS. Avec « Je ne sais pas » ou rien de réglé, la règle ne dit pas quand l'écrire ([D-36](07-decisions.md#d-36)).
- Proposition (non validée) : écrire la phrase quand aucun des quatre opérateurs n'a de couverture pour les appels au point du SOS. Autre choix : toujours l'écrire quand l'opérateur est inconnu.

## <a id="q-88"></a>Q-88 — Plafonds du relais de tuiles partagés avec NautiLink

- Priorité : lancement ([RG-CAR-05](02-regles-metier.md#rg-car-05), [D-74](07-decisions.md#d-74)).
- Question : le relais (NL-D-424) plafonne les téléchargements vers OpenStreetMap à 60 par minute et 2 000 par jour, pour tout le serveur, NautiLink et Roadlink ensemble. Faut-il un plafond distinct pour Roadlink, une application connue du relais (en-tête d'identification), ou laisser tel quel ? Au-delà, le relais répond 503 et l'application passe en secours direct.
- Proposition (non validée) : ne rien changer au serveur pour l'essai ; mesurer la part de Roadlink avant de décider. Tout ajout serveur reste compatible avec NautiLink ([RG-APP-05](02-regles-metier.md#rg-app-05)).

## <a id="q-89"></a>Q-89 — Secours direct : identification de Roadlink auprès d'OpenStreetMap

- Priorité : lancement ([RG-CAR-05](02-regles-metier.md#rg-car-05)).
- Question : en secours direct, l'application s'identifie par `Roadlink/1.0 (+https://nautilink.org; flutter_map (org.moulard.roadlink))`. Quel contact ou quelle adresse de site faut-il y mettre, et le secours direct est-il voulu pour Roadlink (une application de plus qui s'adresse à OpenStreetMap) ?
- Proposition (non validée) : garder le secours, avec l'adresse du site de Roadlink dès qu'il existe.

## <a id="q-90"></a>Q-90 — Préchargement des tuiles au démarrage et plan IGN

- Priorité : plus tard ([D-72](07-decisions.md#d-72), [D-71](07-decisions.md#d-71)).
- Question : NautiLink précharge au démarrage les tuiles du zoom 14 à 5 milles de la position (environ 150 tuiles, NL-D-446). Roadlink en a le code (`prechargerTuiles`, rayon de 9,26 km), non lancé : [D-72](07-decisions.md#d-72) écrit « cache des tuiles déjà vues, pas de téléchargement de région ». Faut-il le lancer, avec quel rayon en km ? Et le plan IGN ([RG-CAR-04](02-regles-metier.md#rg-car-04)) : le relais ne sert pas l'IGN (fond OpenStreetMap et balisage seulement) ; l'application le demande-t-elle directement à l'IGN, ou le serveur ajoute-t-il un relais ?
- Proposition (non validée) : pas de préchargement tant que D-72 n'est pas relu ; IGN en direct, cache de l'application.

## <a id="q-91"></a>Q-91 — Trajet tracé sur la carte plein écran

- Priorité : plus tard ([RG-SOR-15](02-regles-metier.md#rg-sor-15)).
- Question : NautiLink trace le trajet d'après un journal du GPS (NL-D-443), absent de Roadlink. Le trajet tracé doit-il venir du journal de la sortie en cours (à reprendre), de la dernière position seule, ou des seuls points reçus pendant que la carte est ouverte ?
- Proposition (non validée) : seulement les points reçus carte ouverte, effacés à la fermeture, en attendant le journal.
