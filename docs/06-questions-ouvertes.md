# Roadlink — Questions ouvertes et études

Tout ce qui n'est pas encore décidé est ici, et seulement ici. Chaque question a un identifiant `Q-nn` stable, cité par les autres documents.

- **Priorité** : *bloquant* (à trancher avant de développer la fonction concernée), *lancement* (avant la mise en service), *plus tard*.
- **Proposition** : choix suggéré, **non validé**. Ne pas le développer tant que le porteur du projet ne l'a pas confirmé.
- Quand une question est tranchée : ajouter une décision dans [07-decisions.md](07-decisions.md), reporter la règle dans [02-regles-metier.md](02-regles-metier.md) et les autres documents, puis supprimer la question d'ici. Son identifiant n'est pas réutilisé.

## <a id="q-01"></a>Q-01 — Nom et présence en ligne

- Priorité : lancement.
- Question : Vérifier « Roadlink » à l'INPI (classes 9, 39 et 42), les noms de domaine, les réseaux sociaux et les deux stores. Une recherche rapide sur Internet n'a trouvé aucune application de ce nom ; les bases de marques et les domaines n'ont pas été consultés. Google Play refuse « gratuit » dans le titre d'une application.
- Proposition : titre « Roadlink : Logbook » dans les stores, accroche gardée pour le site et les affiches.

## <a id="q-03"></a>Q-03 — Publicité

- Priorité : plus tard.
- Question : Faut-il un peu de publicité dans la version gratuite ?
- Proposition : lancer sans publicité. Si elle vient un jour : dans le book seulement, sans utiliser la position, jamais pendant une sortie, sur le SOS ou sur la page de suivi, et aucune pour les abonnés.

## <a id="q-07"></a>Q-07 — Dénivelé

- Priorité : bloquant.
- Question : L'altitude du GPS d'un téléphone est imprécise et gonfle le dénivelé. Faut-il la lisser, ou prendre l'altitude du terrain dans un service extérieur ?
- Proposition : altitude du GPS lissée, affichée comme une estimation ; comparer ensuite avec un service d'altitude sur de vraies sorties.

## <a id="q-09"></a>Q-09 — SMS automatiques sur Android

- Priorité : lancement.
- Question : Google Play demande une autorisation propre à chaque application pour envoyer des SMS sans geste de l'utilisateur.
- Proposition : première version avec des SMS préremplis, que le voyageur envoie d'un geste, comme sur iPhone ; demande à Google Play ensuite.

## <a id="q-12"></a>Q-12 — Partir depuis le Web

- Priorité : plus tard.
- Question : NautiLink permet de démarrer depuis un ordinateur. Est-ce utile à terre ?
- Proposition : non : la première version du Web montre la page de suivi, le book, les amis et les paramètres.

## <a id="q-13"></a>Q-13 — Serveur de cartes

- Priorité : lancement.
- Question : Les serveurs gratuits d'OpenStreetMap n'offrent aucune garantie de service.
- Proposition : commencer avec eux, comme NautiLink, et prévoir un hébergeur payant si l'application grandit ([étude](etudes/cartes.md)).

## <a id="q-20"></a>Q-20 — Météo dans le bloc chronomètre

- Priorité : bloquant (pour [TODO-5.21](todo/TODO.md)).
- Question : La demande du 2026-12-18 met la météo dans le bloc chronomètre de la sortie en cours, mais [RG-APP-07](02-regles-metier.md#rg-app-07) exclut de Roadlink la météo relevée par le serveur. Quelle météo afficher (vent, température, pluie ?), d'où la tirer, et faut-il revenir sur RG-APP-07 ?
- Proposition (non validée) : reprendre la météo relevée par le serveur pour NautiLink (NL-RG-NAV-55), avec des mots de terre (température, vent en km/h, pluie), et limiter l'exclusion de RG-APP-07 à la météo marine.
