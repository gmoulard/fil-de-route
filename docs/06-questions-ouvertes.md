# Roadlink — Questions ouvertes et études

Tout ce qui n'est pas encore décidé est ici, et seulement ici. Chaque question a un identifiant `Q-nn` stable, cité par les autres documents.

- **Priorité** : *bloquant* (à trancher avant de développer la fonction concernée), *lancement* (avant la mise en service), *plus tard*.
- **Proposition** : choix suggéré, **non validé**. Ne pas le développer tant que le porteur du projet ne l'a pas confirmé.
- Quand une question est tranchée : ajouter une décision dans [07-decisions.md](07-decisions.md), reporter la règle dans [02-regles-metier.md](02-regles-metier.md) et les autres documents, puis supprimer la question d'ici. Son identifiant n'est pas réutilisé.

## <a id="q-21"></a>Q-21 — Température et pluie de la sortie en cours

- Priorité : bloquant (pour la météo de [TODO-5.21](todo/TODO.md)).
- Question : [D-52](07-decisions.md#d-52) affiche dans le bloc chronomètre la température, le vent en km/h et la pluie, « reprise de la météo relevée par le serveur pour NautiLink (NL-RG-NAV-55) ». Or le serveur ne relève à chaque position que le vent (force, rafales, direction) ; ni température ni pluie. Faut-il que le serveur relève aussi la température et la pluie au point des positions d'une sortie (Météo-France, AROME puis ARPEGE, comme le vent), ou n'afficher que le vent en attendant ?
- Proposition (non validée) : afficher d'abord le vent en km/h, déjà relevé ; ajouter ensuite au serveur la température à 2 m et la pluie de l'heure, du même modèle que le vent, pour les seules sorties de Roadlink.

## <a id="q-22"></a>Q-22 — Lien et mention « Corrigée » d'une sortie : champs du serveur

- **Problème** : [RG-SOR-11](02-regles-metier.md#rg-sor-11) veut régler le lien pour cette sortie seulement, et [RG-SOR-10](02-regles-metier.md#rg-sor-10) veut « Corrigée : arrêt oublié jusqu'à <heure> » dans le logbook. L'API de NautiLink n'a pas de champ de lien par navigation (seulement `lienPublic` du compte) ni d'événement pour la correction.
- **Proposition (non validée)** : ajouter au serveur commun un champ `lienPublic` (booléen) dans `PATCH /v1/navigations/{id}` et un événement `parametres` « Corrigée : arrêt oublié jusqu'à <heure> » à la fin avec heure corrigée.
