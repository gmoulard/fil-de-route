# Roadlink — Questions ouvertes et études

Tout ce qui n'est pas encore décidé est ici, et seulement ici. Chaque question a un identifiant `Q-nn` stable, cité par les autres documents.

- **Priorité** : *bloquant* (à trancher avant de développer la fonction concernée), *lancement* (avant la mise en service), *plus tard*.
- **Proposition** : choix suggéré, **non validé**. Ne pas le développer tant que le porteur du projet ne l'a pas confirmé.
- Quand une question est tranchée : ajouter une décision dans [07-decisions.md](07-decisions.md), reporter la règle dans [02-regles-metier.md](02-regles-metier.md) et les autres documents, puis supprimer la question d'ici. Son identifiant n'est pas réutilisé.

## <a id="q-83"></a>Q-83 — Proposer le plan IGN et basculer seul hors de France

- Priorité : plus tard (pour [TODO-9.1](todo/TODO.md), [étude](etudes/plan-ign.md)).
- Question : proposer le plan IGN comme second fond, et repasser seul sur OpenStreetMap hors de France ?
- Proposition (non validée) : oui aux deux, avec la mention « © IGN ».

## <a id="q-84"></a>Q-84 — Hébergeur ou fichiers de cartes pour le hors ligne

- Priorité : plus tard (pour [TODO-9.2](todo/TODO.md), [D-58](07-decisions.md#d-58), [étude](etudes/cartes-hors-ligne.md)).
- Question : hébergeur payant de tuiles, ou fichiers de région servis depuis un stockage à nous ?
- Proposition (non validée) : fichiers PMTiles par région sur un stockage, pour un coût de quelques euros par mois.

## <a id="q-85"></a>Q-85 — Quand revoir la publicité

- Priorité : plus tard (pour [TODO-9.3](todo/TODO.md), [D-56](07-decisions.md#d-56), [étude](etudes/publicite.md)).
- Question : à partir de quel nombre d'utilisateurs gratuits reconsidérer la publicité ?
- Proposition (non validée) : ne pas la reconsidérer avant 10 000 utilisateurs actifs.
