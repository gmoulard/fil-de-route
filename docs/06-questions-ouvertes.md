# Roadlink — Questions ouvertes et études

Tout ce qui n'est pas encore décidé est ici, et seulement ici. Chaque question a un identifiant `Q-nn` stable, cité par les autres documents.

- **Priorité** : *bloquant* (à trancher avant de développer la fonction concernée), *lancement* (avant la mise en service), *plus tard*.
- **Proposition** : choix suggéré, **non validé**. Ne pas le développer tant que le porteur du projet ne l'a pas confirmé.
- Quand une question est tranchée : ajouter une décision dans [07-decisions.md](07-decisions.md), reporter la règle dans [02-regles-metier.md](02-regles-metier.md) et les autres documents, puis supprimer la question d'ici. Son identifiant n'est pas réutilisé.

## <a id="q-87"></a>Q-87 — Rappel du 112 après un SOS quand l'opérateur du téléphone est inconnu

- Priorité : lancement.
- Question : [RG-SOS-04](02-regles-metier.md#rg-sos-04) ajoute « Le 112 passe par le réseau de tous les opérateurs. » quand l'opérateur du téléphone n'a pas de couverture pour les appels au point du SOS. Avec « Je ne sais pas » ou rien de réglé, la règle ne dit pas quand l'écrire ([D-36](07-decisions.md#d-36)).
- Proposition (non validée) : écrire la phrase quand aucun des quatre opérateurs n'a de couverture pour les appels au point du SOS. Autre choix : toujours l'écrire quand l'opérateur est inconnu.
