# Roadlink — Questions ouvertes et études

Tout ce qui n'est pas encore décidé est ici, et seulement ici. Chaque question a un identifiant `Q-nn` stable, cité par les autres documents.

- **Priorité** : *bloquant* (à trancher avant de développer la fonction concernée), *lancement* (avant la mise en service), *plus tard*.
- **Proposition** : choix suggéré, **non validé**. Ne pas le développer tant que le porteur du projet ne l'a pas confirmé.
- Quand une question est tranchée : ajouter une décision dans [07-decisions.md](07-decisions.md), reporter la règle dans [02-regles-metier.md](02-regles-metier.md) et les autres documents, puis supprimer la question d'ici. Son identifiant n'est pas réutilisé.

## <a id="q-80"></a>Q-80 — Service d'altitude du terrain pour le dénivelé

- Priorité : bloquant (pour le dénivelé du book, [RG-BOK-04](02-regles-metier.md#rg-bok-04), [D-53](07-decisions.md#d-53)).
- Question : quel service donne l'altitude du terrain, et faut-il un service pour la France et un autre pour le monde ? Candidats et points à vérifier : [étude](etudes/altitude-denivele.md).
- Proposition (non validée) : un service mondial gratuit appelé par le serveur à la fin de la sortie, essayé sur trois sorties au dénivelé connu avant de choisir ; l'IGN en France si l'écart est trop grand.

## <a id="q-81"></a>Q-81 — Sous-titre de l'App Store plus long que la limite

- Priorité : lancement (pour [TODO-8.5](todo/TODO.md)).
- Question : « Your trail, your safety, your story. » ([D-60](07-decisions.md#d-60)) fait 36 caractères ; l'App Store limite le sous-titre à 30 (à contrôler dans App Store Connect).
- Proposition (non validée) : garder la phrase entière sur Google Play (description courte) et pour le site, et prendre « Your trail. Your safety. » (24) ou « Your trail, your story. » (23) comme sous-titre de l'App Store.

## <a id="q-82"></a>Q-82 — Déposer ou non la demande d'envoi de SMS automatique à Google Play

- Priorité : plus tard (pour [TODO-8.6](todo/TODO.md), [D-54](07-decisions.md#d-54)).
- Question : la politique de Google réserve l'envoi de SMS sans geste à des cas limités ; Roadlink risque un refus et un retard de publication si la demande est déposée avec la première version.
- Proposition (non validée) : publier d'abord avec des SMS préremplis, relire la politique, puis déposer la demande dans une mise à jour.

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

## <a id="q-86"></a>Q-86 — Traduire les quatre types de sortie de base

- Priorité : avant la publication (relevé par la validation Web, `docs/validation/README.md`).
- Constat : « Balade », « Marche », « Roller » et « Vélo » ([RG-TYP-01](02-regles-metier.md)) sont les types de base du code (`typesDeBase`) ; ils s'affichent en français dans les cinq langues, car le nom du type est la donnée enregistrée par le serveur et sert d'identité (`cleType`).
- Question : traduire seulement l'affichage des types de base (le nom enregistré restant français), ou enregistrer le nom dans la langue du téléphone ?
- Proposition (non validée) : afficher la traduction, garder le nom français enregistré.
