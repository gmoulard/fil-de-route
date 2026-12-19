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

## <a id="q-30"></a>Q-30 — Qu'est-ce qui lève l'alerte « ne répond pas » ?

- Priorité : bloquant (pour [TODO-5.16](todo/TODO.md)).
- Question : [RG-VEI-06](02-regles-metier.md#rg-vei-06) lève l'alerte dès que le voyageur répond, « qu'un point arrive » ou que la sortie se termine. Or un téléphone immobile (le cas de la veille) continue d'envoyer ses positions automatiques : l'alerte « ne répond pas » serait levée à la minute suivante, sans que le voyageur ait répondu. Un point reçu doit-il lever cette alerte-là ?
- Proposition (non validée) : seuls « Tout va bien », « Je suis rentré » (fin de la sortie) et le SOS lèvent l'alerte « ne répond pas » ; un point reçu ne lève que l'alerte « Aucune position » ([RG-VEI-04](02-regles-metier.md#rg-vei-04)). Le serveur (TODO-4.9) lève pour l'instant l'alerte « ne répond pas » par `tout_va_bien`, une position ou la fin de la sortie, comme la règle écrite.

## <a id="q-35"></a>Q-35 — Réglages « Mes sorties » : où les garder, quelles valeurs proposer

- Priorité : lancement.
- Question : [RG-PRM-01](02-regles-metier.md#rg-prm-01) veut que les réglages du compte soient gardés par le serveur. L'API commune n'a aucun champ pour le lien de chaque nouvelle aventure, le rappel d'arrêt, la veille, le délai de « En pause », la durée du « Tout va bien » en tête, ni de clé `toutVaBien` dans `smsParType`. De plus la règle ne donne pas les valeurs à proposer pour le délai de « En pause » et la durée du « Tout va bien ».
- Proposition (non validée) : garder ces réglages sur le téléphone en attendant ; puis ajouter au serveur commun les champs facultatifs correspondants dans `Parametres` (et `toutVaBien` dans `smsParType`), pour que les réglages suivent le compte ([RG-PRM-02](02-regles-metier.md#rg-prm-02)). Valeurs proposées : « En pause » après 15, 30, 45, 60 ou 120 minutes ; « Tout va bien » en tête pendant 1, 2, 4, 8 ou 12 heures.

## <a id="q-31"></a>Q-31 — Carte générale du book : quelle requête du serveur ?

- Priorité : bloquant (pour [TODO-5.10](todo/TODO.md), carte générale, [RG-BOK-02](02-regles-metier.md#rg-bok-02)).
- Question : l'API actuelle donne le tracé d'une sortie à la fois (`GET /v1/navigations/{id}`). Une carte de tous les tracés du compte demanderait autant de requêtes que de sorties.
- Proposition (non validée) : ajouter au serveur commun, de façon compatible ([RG-APP-05](02-regles-metier.md#rg-app-05)), une requête qui rend les tracés simplifiés de toutes les sorties terminées du compte ; sans elle, l'application relit les sorties une par une, en commençant par les plus récentes.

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
