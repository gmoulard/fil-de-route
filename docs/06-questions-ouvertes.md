# Fil de Route — Questions ouvertes et études

Tout ce qui n'est pas encore décidé est ici, et seulement ici. Chaque question a un identifiant `Q-nn` stable, cité par les autres documents.

- **Priorité** : *bloquant* (à trancher avant de développer la fonction concernée), *lancement* (avant la mise en service), *plus tard*.
- **Proposition** : choix suggéré, **non validé**. Ne pas le développer tant que le porteur du projet ne l'a pas confirmé.
- Quand une question est tranchée : ajouter une décision dans [07-decisions.md](07-decisions.md), reporter la règle dans [02-regles-metier.md](02-regles-metier.md) et les autres documents, puis supprimer la question d'ici. Son identifiant n'est pas réutilisé.

## <a id="q-01"></a>Q-01 — Nom et présence en ligne

- Priorité : lancement.
- Question : Vérifier « Fil de Route » à l'INPI (classes 9, 39 et 42), les noms de domaine, les réseaux sociaux et les deux stores. Une recherche rapide sur Internet n'a trouvé aucune application de ce nom ; les bases de marques et les domaines n'ont pas été consultés. Google Play refuse « gratuit » dans le titre d'une application.
- Proposition : titre « Fil de Route : Logbook » dans les stores, accroche gardée pour le site et les affiches.

## <a id="q-03"></a>Q-03 — Publicité

- Priorité : plus tard.
- Question : Faut-il un peu de publicité dans la version gratuite ?
- Proposition : lancer sans publicité. Si elle vient un jour : dans le book seulement, sans utiliser la position, jamais pendant une sortie, sur le SOS ou sur la page de suivi, et aucune pour les abonnés.

## <a id="q-06"></a>Q-06 — « En pause »

- Priorité : bloquant.
- Question : À partir de quand les amis lisent-ils « En pause » ? Un « Tout va bien » ancien reste-t-il la première phrase ?
- Proposition : trois points de suite à moins de 50 mètres, soit 10 minutes ; « Pas de réseau » après 15 minutes sans point ; « Tout va bien » reste en premier pendant 2 heures, puis passe sous le signe de vie.

## <a id="q-07"></a>Q-07 — Dénivelé

- Priorité : bloquant.
- Question : L'altitude du GPS d'un téléphone est imprécise et gonfle le dénivelé. Faut-il la lisser, ou prendre l'altitude du terrain dans un service extérieur ?
- Proposition : altitude du GPS lissée, affichée comme une estimation ; comparer ensuite avec un service d'altitude sur de vraies sorties.

## <a id="q-08"></a>Q-08 — Aventure à plusieurs

- Priorité : bloquant.
- Question : Qui peut inviter ? Qui termine ? Quel tracé est montré quand deux téléphones envoient des points ? Les amis de chacun voient-ils l'aventure entière ? Que devient-elle si un participant supprime son compte ?
- Proposition : le créateur invite et termine pour tous, chacun peut quitter avant ; un tracé par participant ; les amis de chaque participant voient toute l'aventure ; les lignes d'un compte supprimé sont retirées.

## <a id="q-09"></a>Q-09 — SMS automatiques sur Android

- Priorité : lancement.
- Question : Google Play demande une autorisation propre à chaque application pour envoyer des SMS sans geste de l'utilisateur.
- Proposition : première version avec des SMS préremplis, que le voyageur envoie d'un geste, comme sur iPhone ; demande à Google Play ensuite.

## <a id="q-10"></a>Q-10 — Identifiants et adresses

- Priorité : bloquant.
- Question : Identifiant de l'application dans les stores, nom de domaine du site, adresse de la page de suivi.
- Proposition : `org.moulard.filderoute` sur iPhone et Android ; domaine à choisir après [Q-01](06-questions-ouvertes.md#q-01) ; en attendant, page de suivi à l'adresse du serveur de NautiLink, aux couleurs de Fil de Route.

## <a id="q-11"></a>Q-11 — Texte « Que faire maintenant »

- Priorité : bloquant.
- Question : Texte montré au voyageur et aux amis après un SOS à terre. Il engage la sécurité : il doit être relu.
- Proposition : texte de travail dans [textes/conduite-apres-sos.md](textes/conduite-apres-sos.md), à valider par l'utilisateur.

## <a id="q-12"></a>Q-12 — Partir depuis le Web

- Priorité : plus tard.
- Question : NautiLink permet de démarrer depuis un ordinateur. Est-ce utile à terre ?
- Proposition : non : la première version du Web montre la page de suivi, le book, les amis et les paramètres.

## <a id="q-13"></a>Q-13 — Serveur de cartes

- Priorité : lancement.
- Question : Les serveurs gratuits d'OpenStreetMap n'offrent aucune garantie de service.
- Proposition : commencer avec eux, comme NautiLink, et prévoir un hébergeur payant si l'application grandit ([étude](etudes/cartes.md)).

## <a id="q-16"></a>Q-16 — « Tout va bien ? »

- Priorité : bloquant.
- Question : Au bout de combien de temps sans bouger le téléphone demande-t-il « Tout va bien ? » ([RG-VEI-02](02-regles-metier.md#rg-vei-02)) ? Combien de temps pour répondre ? Trop tôt, il dérange pendant un pique-nique ; trop tard, il ne sert à rien. Un voyageur rentré chez lui qui a oublié d'arrêter ne doit pas alarmer tous ses amis.
- Proposition : la question vient après 1 heure à moins de 50 mètres, sonne et vibre toutes les 2 minutes, et laisse 10 minutes pour répondre. Trois boutons : « Tout va bien », « Je suis rentré », « SOS ». Elle revient après chaque nouvelle heure sans bouger. Aucune question à moins de 200 mètres du départ : seul le rappel d'arrêt ([RG-SOR-09](02-regles-metier.md#rg-sor-09)) s'y applique.
