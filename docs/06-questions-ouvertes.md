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

## <a id="q-06"></a>Q-06 — « Tout va bien » ancien

- Priorité : bloquant.
- Question : Un « Tout va bien » ancien reste-t-il la première phrase ? Les délais de « En pause » et de « Pas de réseau » sont tranchés ([D-34](07-decisions.md#d-34)).
- Proposition (non validée) : « Tout va bien » reste en premier pendant 2 heures, puis passe sous le signe de vie.

## <a id="q-07"></a>Q-07 — Dénivelé

- Priorité : bloquant.
- Question : L'altitude du GPS d'un téléphone est imprécise et gonfle le dénivelé. Faut-il la lisser, ou prendre l'altitude du terrain dans un service extérieur ?
- Proposition : altitude du GPS lissée, affichée comme une estimation ; comparer ensuite avec un service d'altitude sur de vraies sorties.

## <a id="q-09"></a>Q-09 — SMS automatiques sur Android

- Priorité : lancement.
- Question : Google Play demande une autorisation propre à chaque application pour envoyer des SMS sans geste de l'utilisateur.
- Proposition : première version avec des SMS préremplis, que le voyageur envoie d'un geste, comme sur iPhone ; demande à Google Play ensuite.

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



## <a id="q-16"></a>Q-16 — Nom de la liste des sorties dans l'application

- Priorité : lancement.
- Question : L'application hérite de NautiLink le titre « Log de nav » (« Log de nav de {voyageur} sur {bateau} ») pour la liste des sorties. Quel titre à terre ?
- Proposition : « Book », le mot du glossaire pour l'ensemble des aventures, sans le nom du type de sortie.

## <a id="q-17"></a>Q-17 — Abonnement commun dans les stores

- Priorité : bloquant (pour TODO-5.14).
- Question : Les règles lues ([étude](etudes/abonnement-commun.md)) permettent d'honorer dans une application un abonnement acheté dans l'autre, si chacune le vend aussi par l'achat intégré de son store. Restent à vérifier : les conditions du partage d'abonnement entre applications chez Apple (même compte développeur, achat sans renouvellement accepté ?) et la vente croisée de Google ; et quel type d'achat créer pour « 15 € pour 10 ans » (abonnement sans renouvellement ou achat définitif).
- Proposition : vendre dans chaque application le même produit, vérifier l'achat sur le serveur et le rattacher au compte ; texte de l'écran d'achat de l'étude, non validé.

## <a id="q-18"></a>Q-18 — Sonnerie de la veille en silencieux

- Priorité : bloquant (pour [TODO-5.16](todo/TODO.md)).
- Question : Comment faire sonner « Tout va bien ? » ([RG-VEI-02](02-regles-metier.md#rg-vei-02)) quand le téléphone est en silencieux ? Sur Android, Google Play retire la permission plein écran aux applications autres que réveil et appels ; sur iPhone, AlarmKit n'existe qu'à partir d'iOS 26 et Critical Alerts dépend d'Apple. Voir [l'étude](etudes/veille-telephone.md).
- Proposition : AlarmKit sur iPhone récent, canal d'alarme et permission plein écran demandée sur Android ; prévenir le voyageur au départ quand son téléphone ne peut pas sonner ; demander Critical Alerts à Apple.

## <a id="q-19"></a>Q-19 — Couverture du réseau mobile dans Fil de Route

- Priorité : lancement.
- Question : demande de l'utilisateur du 2026-12-17 : indiquer dans les alertes le taux de couverture, où trouver l'information et les cartes du bon opérateur, pour aider les amis à juger du risque ; intégrer la couverture dans l'application. Les choix communs sont dans NautiLink : contenu des alertes tranché le 2026-12-17 (NL-D-378, NL-RG-NOT-11 : niveau au dernier point, taux de couverture dans le rayon d'1 heure, carte et liens, pas de phrase d'aide ; une phrase dans la notification ; rien dans les SMS du serveur ; une ligne dans l'e-mail SOS) ; opérateur du téléphone tranché aussi (NL-D-379 : réglage « Réseau de mon téléphone » par téléphone, les quatre opérateurs si inconnu) ; cartes tranchées aussi (NL-D-380 : couche « Couverture » désactivée par défaut, couverture gardée 30 km autour du départ, tronçons en pointillé quand les points arrivent en retard, pas d'avertissement au démarrage) ; préparation des données tranchée aussi (NL-D-381 : service sur la machine Oracle, métropole et tout l'outre-mer). À terre, que garde-t-on de plus ? Voir [l'étude](etudes/couverture-reseau.md).
- Proposition (non validée) :
  - alerte « Aucune position de <voyageur> depuis <heure> » ([RG-VEI-05](02-regles-metier.md#rg-vei-05)) : la phrase générale sur les zones sans réseau reste, le paragraphe « Réseau mobile » de NL-RG-NOT-11 s'y ajoute, avec les mots de Fil de Route (seul point encore à confirmer pour les alertes) ;
  - page de suivi : une ligne sous « Pas de réseau » ([RG-SOR-06](02-regles-metier.md#rg-sor-06)) et une couche « Couverture » sur sa carte, qui sert de carte de couverture pour les liens des alertes ;
  - application : carte de la couverture sur l'écran de départ, en plus du bouton « Couverture » de NL-D-380 ; la couverture gardée autour du départ s'affiche sans réseau sur le fond uni de [RG-CAR-02](02-regles-metier.md#rg-car-02) (ce ne sont pas des dalles d'OpenStreetMap) ;
  - « Que faire maintenant » ([RG-SOS-04](02-regles-metier.md#rg-sos-04)) : si l'opérateur du voyageur ne capte pas, rappeler que le 112 passe par tous les réseaux ;
- Autres choix possibles : pas de carte sur l'écran de départ, pour ne pas le charger.
