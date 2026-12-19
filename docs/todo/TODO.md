# TODO

Feuille de route de Roadlink, dans l'ordre de construction. Les identifiants `RG-…` renvoient aux [règles métier](../02-regles-metier.md), les `Q-nn` aux [questions ouvertes](../06-questions-ouvertes.md), les `D-nn` au [journal des décisions](../07-decisions.md).

États : `[ ]` à faire ; `[~]` en cours ou à vérifier (fait, mais pas encore validé) ; `[!]` bloqué (attend une décision, un accès ou un matériel : la raison est dite) ; `[x]` réalisé et validé. Une action ouverte dit de quoi elle dépend et ses critères d'acceptation ; elle n'est cochée `[x]` qu'une fois ses critères constatés, puis déplacée dans [Actions réalisées](Todo-done.md).

## Lots

Groupes d'actions cohérents, réalisés l'un après l'autre. Une action = un commit poussé. Un lot de décisions rend les questions à poser : il ne tranche rien.

| Lot | Titre | Actions | Dépend de | État |
|-----|-------|---------|-----------|------|
| LOT-1 | Dépôt, spécification et feuille de route | TODO-0.1, TODO-0.2, TODO-0.3, TODO-2.1 | aucun | [x] |
| LOT-2 | Décisions avant le code | TODO-1.1, TODO-1.2, TODO-1.3, TODO-1.4, TODO-1.5 | LOT-1 | [x] |
| LOT-3 | Application : copie de NautiLink, nom et thème | TODO-3.1, TODO-5.1, TODO-5.2, TODO-5.3, TODO-2.7, TODO-5.18 | LOT-1 | [~] |
| LOT-4 | Serveur commun : l'application dans l'API | TODO-4.1, TODO-4.2, TODO-4.3, TODO-4.4 | LOT-1 ; accord de l'utilisateur pour la mise en service | [~] TODO-4.3 en branche NautiLink ; TODO-4.4 débloqué (TODO-1.3 tranché) |
| LOT-5 | Partir, rassurer, rentrer | TODO-5.4, TODO-5.5, TODO-5.6, TODO-5.7, TODO-5.21 | LOT-2, LOT-3, LOT-4 | [ ] |
| LOT-6 | SOS à terre et veille | TODO-2.5, TODO-3.2, TODO-4.9, TODO-5.8, TODO-5.16 | LOT-2, LOT-4 | [ ] |
| LOT-7 | Logbook, book et page de suivi | TODO-4.5, TODO-4.7, TODO-5.9, TODO-5.10, TODO-6.1, TODO-6.2 | LOT-5 | [ ] |
| LOT-8 | Vitesse et cap, amis, paramètres, abonnement | TODO-4.6, TODO-5.11, TODO-5.12, TODO-5.13, TODO-5.14 | LOT-5 | [ ] |
| LOT-9 | Première version à essayer sur un téléphone | TODO-3.5, TODO-8.1, TODO-8.2, TODO-8.3 | LOT-5, LOT-6 | [ ] |
| LOT-10 | Aventure à plusieurs | TODO-3.3, TODO-4.8, TODO-5.15 | LOT-7 | [ ] |
| LOT-11 | Marque, site et publication | TODO-2.2, TODO-2.3, TODO-2.4, TODO-3.4, TODO-6.3, TODO-6.5, TODO-8.4, TODO-8.5, TODO-8.6, TODO-8.7 | LOT-8, LOT-9 | [ ] |
| LOT-12 | Évolutions futures | TODO-9.1, TODO-9.2, TODO-9.3 | LOT-11 | [ ] |
| LOT-13 | Couverture du réseau mobile à terre : alertes, page de suivi, application | TODO-2.6, TODO-1.6, TODO-4.10, TODO-5.17, TODO-6.4 | NL-LOT-53, NL-LOT-54 (dépôt NautiLink) ; TODO-4.4, TODO-5.5, TODO-6.1 | [~] Décisions prises (D-36) |

## 0. Dépôt

Tout est réalisé : voir [Actions réalisées](Todo-done.md).

## 1. Décisions

Critères d'acceptation communs : choix de l'utilisateur tracé en `D-nn`, règle écrite dans les règles métier, question retirée des questions ouvertes.


## 2. Études

- [ ] **TODO-2.2**: Nom « Roadlink » : INPI, EUIPO, domaines, réseaux sociaux, stores ([D-55](../07-decisions.md#d-55)). Dépend de : aucune ; à faire par l'utilisateur pour l'INPI, dont le site refuse les robots.
  - Critères d'acceptation : résultat de chaque recherche écrit dans `docs/etudes/nom-roadlink.md` ; nom confirmé ou changé.
- [ ] **TODO-2.3**: Dénivelé : choisir le service d'altitude du terrain et l'essayer sur de vraies sorties ([D-53](../07-decisions.md#d-53)). Dépend de : TODO-4.7.
  - Critères d'acceptation : écart mesuré sur trois sorties au dénivelé connu ; source choisie.
- [~] **TODO-2.4**: Abonnement commun ([D-24](../07-decisions.md#d-24)) : règles d'Apple et de Google sur un achat qui ouvre des fonctions dans une autre application du même auteur. Dépend de : aucune.
  - Critères d'acceptation : règles officielles lues et citées ; texte de l'écran d'achat d'accord avec elles.
  - Fait (2026-12-17) : [étude](../etudes/abonnement-commun.md) des règles d'Apple (3.1.1, 3.1.2(a), 3.1.3(b)) et du règlement sur les paiements de Google ; texte de l'écran d'achat proposé, non validé. Reste : conditions du partage chez Apple, vente croisée de Google, type d'achat ([D-51](../07-decisions.md#d-51)), puis validation du texte.

- [~] **TODO-2.5**: Veille : faire sonner un téléphone en silencieux ou en veille, sur Android et sur iPhone (où Apple réserve ce droit à certaines applications), et détecter l'immobilité sans vider la batterie ([RG-VEI-02](../02-regles-metier.md#rg-vei-02)). Dépend de : aucune. Fait (2026-12-17) : étude [veille-telephone](../etudes/veille-telephone.md), décision [D-50](../07-decisions.md#d-50). Reste : relire setAlarmClock, « Ne pas déranger », Time Sensitive, CMMotionActivity et géorepérage ; sonnerie en silencieux tranchée ([D-50](../07-decisions.md#d-50)) : notification normale ; essais sur téléphones.
  - Critères d'acceptation : règles d'Apple et de Google lues et citées ; ce qui sonne vraiment, et dans quel cas rien ne sonne, écrit dans une étude.

- [~] **TODO-2.6**: Couverture du réseau mobile à terre ([étude](../etudes/couverture-reseau.md), étude commune dans NautiLink). Demande du 2026-12-17. Dépend de : NL-TODO-2.86.
  - Critères d'acceptation : les trois points du [§ 4 de l'étude](../etudes/couverture-reseau.md#4-à-vérifier-à-terre-todo-26) constatés et notés.
  - Fait (2026-12-17) : étude écrite, sans code, à la demande de l'utilisateur ; décisions prises le 2026-12-17 ([D-36](../07-decisions.md#d-36), TODO-1.6). Reste : les trois points à vérifier.

## 3. Préparation et maquettes

- [~] **TODO-3.2**: Maquettes de la confirmation du SOS, de « Que faire maintenant », de la question « Tout va bien ? » et du réglage de la veille dans « Paramètres ». Dépend de : TODO-1.3.
  - Critères d'acceptation : écrans ajoutés au dossier `maquettes/`, regardés par l'utilisateur.
  - Fait (2026-12-19) : quatre écrans ajoutés (`sos-confirmation.png`, `que-faire.png`, `tout-va-bien.png`, `parametres-veille.png`), sources dans `maquettes/source/`. Reste : l'utilisateur les regarde.
- [ ] **TODO-3.3**: Maquettes de « Partir à plusieurs ». Dépend de : TODO-1.5.
- [~] **TODO-3.4**: Logo et icône de l'application, images des stores. Dépend de : TODO-2.2.
  - Critères d'acceptation : icône lisible en petit, sur fond clair et sombre ; validée par l'utilisateur.
  - [x] Logo et version simplifiée dessinés (`docs/marque/`), charte reportée dans [05-identite-marque.md](../05-identite-marque.md).
  - [x] Icônes Android (classique, adaptative, monochrome) et iPhone, fabriquées par `outils/icones.py` ; version simplifiée à 64 px et moins.
  - [x] Images des stores dans `docs/stores/`, fabriquées par `outils/stores.py` : icône 512 px et bannière 1024 × 500 pour Google Play, 5 captures légendées (1080 × 1920 pour Google Play, 1290 × 2796 pour l'App Store) tirées des maquettes.
  - [ ] Validation par l'utilisateur ; captures à refaire depuis l'application réelle avant la soumission (TODO-8.5).
- [ ] **TODO-3.5**: Scénarios de tests : un au moins par règle propre à Roadlink. Dépend de : LOT-2.
  - Critères d'acceptation : chaque règle `RG-` en vigueur a un scénario, ou la raison de son absence.
  - Fait (2026-12-17) : scénarios des règles déjà décidées. Fait aussi : scénarios des règles VIT, BOK, PAR, GRP, WEB, ECO, SOR, CAR restantes (sauf RG-BOK-04, à écrire maintenant que D-53 a choisi la source).

## 4. Serveur commun (dépôt NautiLink)

Critères d'acceptation communs : travail sur une branche du dépôt NautiLink ; essais existants du serveur verts sans être modifiés ; un essai qui vérifie que NautiLink n'a pas changé ; `openapi.yaml` à jour ; mise en service seulement avec l'accord de l'utilisateur ([D-25](../07-decisions.md#d-25)). Constats : [étude](../etudes/api-commune.md).

- [~] **TODO-4.1**: Champ `application` sur la navigation, le bateau et l'appareil, et filtre sur les listes (ajout A1, [RG-APP-04](../02-regles-metier.md#rg-app-04), [RG-APP-05](../02-regles-metier.md#rg-app-05)). Dépend de : aucune. Contenu des listes : [RG-APP-08](../02-regles-metier.md#rg-app-08).
  - Critères d'acceptation : sans le champ, réponses identiques à celles d'avant ; une sortie créée par Roadlink n'apparaît pas dans une application NautiLink déjà installée.
  - Fait dans NautiLink, branche `fil-de-route/lot-4` (commit 2e7b57c) : colonne `application` (migration 47), champ facultatif absent des réponses de NautiLink, filtre `?application=` sur `GET /v1/bateaux` et `GET /v1/navigations`, essai `TestApplicationFilDeRoute` passé. Repris avec main dans la [PR n° 2](https://github.com/gmoulard/nautilink/pull/2), branche `fil-de-route-lot-4` (conflits avec la polaire résolus, migrations renumérotées 53 et 54). Fusionné dans main de NautiLink le 2026-12-17 (commit 40b911b), avec l'accord de l'utilisateur.
- [~] **TODO-4.2**: Types de sortie (ajout A2, [RG-TYP-01](../02-regles-metier.md#rg-typ-01) à [RG-TYP-06](../02-regles-metier.md#rg-typ-06)) : création, ordre du dernier utilisé, retrait sans perte des sorties. Dépend de : TODO-4.1.
  - Critères d'acceptation : « moto » ajouté sur un téléphone apparaît en premier sur un autre ; « Moto » et « moto » ne font qu'un type ; un type retiré garde ses sorties.
  - Fait dans NautiLink, branche `fil-de-route/lot-4` (commit a2e7654) : type = bateau `fil_de_route` sans fiche, sans doublon (majuscules, accents, espaces), liste du dernier créé ou utilisé au plus ancien, retrait par `masque`, suppression refusée s'il a des sorties ; essai `TestTypesDeSortie` passé. Repris avec main dans la [PR n° 2](https://github.com/gmoulard/nautilink/pull/2), branche `fil-de-route-lot-4` (conflits avec la polaire résolus, migrations renumérotées 53 et 54). Fusionné dans main de NautiLink le 2026-12-17 (commit 40b911b), avec l'accord de l'utilisateur.
- [~] **TODO-4.3**: Événement « Tout va bien » (ajout A3, [RG-SOR-05](../02-regles-metier.md#rg-sor-05)) et phrase du signe de vie (RG-SOR-06). Dépend de : TODO-4.1, TODO-1.2.
  - Critères d'acceptation : chaque situation du tableau de [RG-SOR-06](../02-regles-metier.md#rg-sor-06) donne sa phrase, avec la bonne heure.
  - Fait dans NautiLink (2026-12-17), branche locale `roadlink-lot-4` (commit acd201c), pas encore poussée ni fusionnée : événement `tout_va_bien` réservé aux sorties (422 dans une navigation), notification push aux amis sans e-mail, désactivable (`push.toutVaBien`, migration 56), OpenAPI à jour ; essai `TestToutVaBien` et `go test` passés. Constaté le 2026-12-19 : l'événement `tout_va_bien` et `push.toutVaBien` sont dans main de NautiLink (`server/navigations.go`, `openapi.yaml`). Constaté le 2026-12-19 : côté serveur, rien d'autre à ajouter : le SMS « Tout va bien » est envoyé par le téléphone (comme les SMS de NautiLink, NL-RG-PAR-15), le serveur ne compose aucune phrase de RG-SOR-06 (aucune dans `server/`, `openapi.yaml`). Reste, côté application : SMS si activé (RG-PRM-01, TODO-5.6, TODO-5.13) ; phrases de RG-SOR-06 dans l'application et la page de suivi (TODO-5.5, TODO-6.x).
- [~] **TODO-4.4**: Pour une sortie : alerte après le délai sans position choisi au départ ([D-38](../07-decisions.md#d-38)) et SOS avec un texte à terre, pas de météo en mer (ajouts A4 à A6, [RG-VEI-04](../02-regles-metier.md#rg-vei-04), [RG-VEI-05](../02-regles-metier.md#rg-vei-05), [RG-SOS-03](../02-regles-metier.md#rg-sos-03)). Dépend de : TODO-4.1, TODO-1.3 pour le texte.
  - Critères d'acceptation : le délai choisi au départ sans point prévient tous les amis, une seule fois, puis leur annonce la fin ; rien si la veille est coupée ; aucun mot marin dans les messages d'une sortie ; alerte de retard d'une navigation inchangée.
  - Fait dans NautiLink (2026-12-19), serveur 0.2.177, API 0.2.59, fusionné dans main (commit 7c8ea13) : `delaiSansPointMinutes` (15 à 720, par quart d'heure) et `veille` au démarrage d'une sortie, ignorés pour NautiLink ; alerte « AUCUNE POSITION » sans « PAN PAN PAN », avec « C'est fréquent dans une zone sans réseau. » ; SOS, e-mails et SMS d'une sortie avec le type de sortie, le téléphone et la conduite à tenir de [textes/conduite-apres-sos.md](../textes/conduite-apres-sos.md) (cinq langues) ; pas de météo de départ ni d'arrivée pour une sortie ; essais `TestAlerteSortie` et `TestSosSortie` passés. Reste : l'application envoie le délai et la veille (TODO-5.4, TODO-5.13) ; titre des e-mails encore « Nautilink » (TODO-4.5) ; essai sur une vraie sortie.
- [~] **TODO-4.5**: Marque par application : e-mails, notifications, SMS et pages Web aux couleurs et au vocabulaire de Roadlink, en cinq langues (ajout A7, [RG-APP-04](../02-regles-metier.md#rg-app-04), [RG-WEB-02](../02-regles-metier.md#rg-web-02)). Dépend de : TODO-4.1.
  - Critères d'acceptation : aucun message d'une sortie ne contient « NautiLink », « navigation » ou « bateau » ; ceux d'une navigation sont inchangés.
  - Fait en partie (2026-12-19), dépôt NautiLink, branche `claude/blissful-gates-1hwwh8` (commit 6779eb6, `marqueSortie` dans `server/mail_html.go`, essai `TestMarqueSortie`) : e-mails SOS, position du SOS, alerte de retard et « ne répond pas », fin d'alerte et leurs copies d'une sortie : titre « Roadlink … », nom en tête et en pied, bouton « Voir la sortie dans Roadlink », cinq langues pour le lien. Reste : logo de l'e-mail (encore celui de NautiLink), couleurs, e-mails du journal de bord de la trace (`trace.go`) et des invitations, notifications, pages Web (TODO-6.1) ; essai sur une vraie sortie.
- [~] **TODO-4.6**: Réglages par application : paquet Android, identifiant iPhone, produit payant, notifications (ajout A8, [RG-ECO-02](../02-regles-metier.md#rg-eco-02)). Dépend de : TODO-4.1, TODO-1.4.
  - Critères d'acceptation : un achat d'essai fait dans une application ouvre l'abonnement dans l'autre.
  - Fait (2026-12-19), NautiLink branche `claude/blissful-gates-1hwwh8` (commit 1f8f0bf), pas dans main : champ facultatif `application` (`nautilink` par défaut, `fil_de_route`) des demandes `/v1/abonnement/google-play` et `/v1/abonnement/app-store`, qui choisit le produit, le paquet Android et l'identifiant iPhone vérifiés (`NAUTILINK_ROADLINK_PRODUIT`, `_GOOGLE_PLAY_PAQUET`, `_APPLE_BUNDLE`, par défaut `roadlink_abonnement_10_ans` et `org.moulard.roadlink`) ; application inconnue : 422 ; l'abonnement reste rattaché au compte ; essai `TestAchatsParApplication` passé avec PostgreSQL. Reste : notifications push par application (le jeton d'appareil n'a pas d'application ; sujet APNs unique) ; essai d'achat croisé sur de vrais magasins ; D-51 (conditions Apple et Google).
- [~] **TODO-4.7**: Altitude des points et dénivelé (ajout A9, [RG-BOK-04](../02-regles-metier.md#rg-bok-04)). Dépend de : TODO-4.1.
  - Fait en partie dans la [PR n° 2](https://github.com/gmoulard/nautilink/pull/2), branche `fil-de-route-lot-4` : champ facultatif `altitudeMetres` de la position (migration 55), essai `TestAltitudePositions` passé. Reste : dénivelé, selon [D-53](../07-decisions.md#d-53) ; partie altitude fusionnée dans main de NautiLink le 2026-12-17 (commit 40b911b).
- [ ] **TODO-4.8**: Participants de comptes différents, auteur de chaque ligne (ajout A10, [RG-GRP-01](../02-regles-metier.md#rg-grp-01), [RG-GRP-02](../02-regles-metier.md#rg-grp-02)). Dépend de : TODO-1.5, TODO-4.3.
- [~] **TODO-4.9**: Veille : alerte « ne répond pas » envoyée par le téléphone et sa fin, réglage de la veille, notification « Tout va bien » que l'ami peut couper (ajout A11, [RG-VEI-01](../02-regles-metier.md#rg-vei-01), [RG-VEI-03](../02-regles-metier.md#rg-vei-03), [RG-VEI-06](../02-regles-metier.md#rg-vei-06), [RG-SOR-05](../02-regles-metier.md#rg-sor-05)). Dépend de : TODO-4.3, TODO-4.4.
  - Fait (2026-12-19), dépôt NautiLink, branche `claude/blissful-gates-1hwwh8` (commit 6779eb6, pas dans main) : événement `ne_repond_pas` (sorties seulement) qui envoie à tous les amis « <voyageur> ne répond pas depuis <heure> » (e-mail, SMS, notification, cinq langues) ; fin d'alerte à ceux prévenus quand `tout_va_bien`, un point ou la fin de la sortie arrive ; réglage `veille` et notification « Tout va bien » (`push.toutVaBien`) existaient déjà. Essai `TestAlerteSansReponse` écrit, non joué (pas de PostgreSQL ici). Reste : jouer les essais avec PostgreSQL, fusion dans main avec l'accord de l'utilisateur (D-25), question [Q-30](../06-questions-ouvertes.md#q-30) sur la levée par un simple point.

- [ ] **TODO-4.10**: Alerte d'une sortie renseignée ([RG-VEI-05](../02-regles-metier.md#rg-vei-05), NL-RG-NOT-11) : paragraphe « Réseau mobile » avec les mots de Roadlink, après la phrase générale, phrase de la notification, ligne de l'e-mail SOS, en cinq langues ; lien vers la page de suivi avec la couche « Couverture ». Dépend de : TODO-4.4, NL-TODO-4.59.
  - Critères d'acceptation : aucun mot marin dans le paragraphe ; scénario TS-VEI-06 ; conduite à tenir de [RG-SOS-03](../02-regles-metier.md#rg-sos-03) inchangée ; alerte de retard de NautiLink inchangée ; essais Go de chaque niveau de couverture.

## 5. Application mobile

Critères d'acceptation communs : `flutter analyze` et `flutter test` sans erreur ; textes dans les cinq langues ; écran conforme à sa maquette.

- [~] **TODO-5.1**: Copie de l'application NautiLink dans `app/`, avec le nom et l'identifiant de Roadlink, branchée sur l'API commune. Dépend de : TODO-1.4.
  - Critères d'acceptation : elle s'installe à côté de NautiLink sur le même téléphone ; aucun secret ni identifiant de NautiLink n'est repris ; les cartes s'identifient comme Roadlink.
  - Fait (2026-12-17) : copie de NautiLink 0.6.23 (commit `2ce98aa`), version 0.0.1 ; identifiant `org.moulard.filderoute` ([D-32](../07-decisions.md#d-32)), icône provisoire (`outils/icones.py`), règles citées dans le code préfixées `NL-`. Reste : installation à côté de NautiLink à constater sur un téléphone ; adresse de contact et pages de NautiLink encore citées, faute de site et d'adresse propres (TODO-1.4, TODO-6.3).
- [~] **TODO-5.2**: Retrait de ce qui ne vaut pas à terre ([RG-APP-07](../02-regles-metier.md#rg-app-07)) : météo, Windy, balisage, mémo, « PAN - Incident », chef de bord, personnes à bord, fiche bateau, destination, sponsor, mode démonstration. Dépend de : TODO-5.1.
  - Critères d'acceptation : aucun mot marin dans les textes affichés, dans les cinq langues ; un essai le vérifie.
  - Fait (2026-12-17) : météo (boutons, réglage, SMS du début, pages), Windy, balisage marin des cartes, mémo en mer, sponsor, vagues du pied de page. Fait aussi : « PAN - Incident » (bouton, fenêtre et essais) ; l'application construite est toujours la vraie (plus de `FILDEROUTE_MODE` ni de variante « démo » Android). Fait aussi : textes affichés des cinq langues passés au vocabulaire du glossaire (sortie, aventure, voyageur, logbook, « Partir », « Je suis rentré ») et essai `app/test/mots_marins_test.dart`, qui échoue sur un mot marin hors de sa liste d'attente. Fait aussi : chef de bord et personnes à bord retirés des écrans, du SMS SOS et des textes (l'API reçoit toujours 1 personne). Fait aussi : destination retirée des écrans (départ, paramètres de la sortie, détail, suivi, récapitulatif, logbook), du SMS de début et des textes ; l'API n'en reçoit plus. Fait aussi : mode démonstration retiré du code (dépôt de démonstration, écrans, données d'exemple, bandeau, textes des cinq langues) et de ses essais ; l'application exige le vrai dépôt. Reste : fiche bateau (écran « Bateaux » retiré avec TODO-5.4, accord de l'utilisateur du 2026-12-17 ; le bateau reste dans l'API commune comme type de sortie), mots marins des autres textes. Textes encore marins listés dans l'essai : fiche bateau (ici) ; avertissement (TODO-1.3) ; milles et nœuds (TODO-5.11) ; image de fond (TODO-5.3).
- [~] **TODO-5.3**: Thème nature : couleurs, polices, paysage, boutons ([D-15](../07-decisions.md#d-15)). Dépend de : TODO-5.1.
  - Critères d'acceptation : couleurs de la [charte](../05-identite-marque.md) ; contrastes AA vérifiés par un essai.
  - Fait (2026-12-17) : couleurs nommées de la charte dans le thème clair (`app/lib/theme.dart`), Figtree et Bricolage Grotesque à la place d'Inter, essai des contrastes AA (`test/theme_test.dart`) ; thème sombre vert sapin et fil jaune, fond des écrans à courbes de niveau en clair et en sombre (`outils/fond.py`), photo de mer retirée ([D-35](../07-decisions.md#d-35)). Essais constatés dans « AppVerification » le 2026-12-17 (exécution 50105873637, branche `claude/practical-hamilton-1qyxx8`). Fait aussi (2026-12-19) : bouton « Partir » jaune sur l'accueil.
- [~] **TODO-5.4**: Accueil et écran de départ : types de sortie, nom, amis alertés ([RG-SOR-02](../02-regles-metier.md#rg-sor-02), [RG-TYP-01](../02-regles-metier.md#rg-typ-01) à [RG-TYP-05](../02-regles-metier.md#rg-typ-05)). Dépend de : TODO-5.2, TODO-5.3, TODO-4.2, TODO-1.2. Délai « Pas de réseau » au départ ([D-38](../07-decisions.md#d-38), [D-39](../07-decisions.md#d-39)).
  - Fait (2026-12-17), à la demande de l'utilisateur ([D-44](../07-decisions.md#d-44)) : types de sortie en pastilles à la place du bateau, « Autre », type créé au départ, liste des types lue avec `?application=fil_de_route`. Fait aussi (2026-12-19) : bouton « Partir » en fil jaune, texte encre. Fait aussi (2026-12-19) : champ « Nom de l'aventure (facultatif) », donné au serveur après le début (`PATCH /v1/navigations/{id}`). Fait aussi (2026-12-19) : menu « Délai « Pas de réseau » » de 15 minutes à 12 heures par quart d'heure, délai de la sortie précédente (1 heure à la première), envoyé au serveur (`delaiSansPointMinutes`, TODO-4.4). Fait aussi (2026-12-19) : sans nom, l'application donne au serveur « <type> du <date> » (« Balade du 17 décembre »), dans les cinq langues ; hors connexion, le nom du serveur (bateau et heure) reste. Reste : retrait d'un type (RG-TYP-06), noms des types de base dans les autres langues, essais à constater dans « AppVerification ».
- [~] **TODO-5.5**: Sortie en cours : carte, dernier point, durée, distance, moments, réglages de la sortie, « Envoyer le lien » ([RG-SOR-04](../02-regles-metier.md#rg-sor-04), [RG-SOR-07](../02-regles-metier.md#rg-sor-07), [RG-SOR-11](../02-regles-metier.md#rg-sor-11), [RG-PAR-06](../02-regles-metier.md#rg-par-06)). Dépend de : TODO-5.4.
  - Fait (2026-12-19) : écran existant (dernier point, durée, distance en km, moments, carte, « Paramètres de cette sortie ») ; bouton « Envoyer le lien » avec le rappel de RG-PAR-06 et le menu de partage (cinq langues). Reste : « Réglages » de RG-SOR-11 (nom, amis alertés, lien : seuls les SMS sont réglables), lien connu seulement après un envoi reçu par le serveur, essais, essai sur un vrai téléphone. Flutter absent : `flutter analyze` et `flutter test` non lancés ici (workflow « AppVerification »). Fait aussi : « Paramètres de cette sortie » change le nom de l'aventure (en plus des amis alertés). Reste : réglage du lien pour une sortie (aucun champ d'API, voir [Q-22](../06-questions-ouvertes.md#q-22)).
- [~] **TODO-5.6**: « Tout va bien » ([RG-SOR-05](../02-regles-metier.md#rg-sor-05)). Dépend de : TODO-5.5, TODO-4.3.
  - Fait (2026-12-19) : bouton « Tout va bien » en fil jaune en tête des boutons de la sortie en cours, sans confirmation, événement `tout_va_bien` avec l'heure et le point (`Conduite.toutVaBien`), textes des cinq langues. Reste : SMS quand le voyageur l'a activé (RG-PRM-01, avec TODO-5.13), phrases de RG-SOR-06 ; essai sur un vrai téléphone.
- [~] **TODO-5.7**: « Je suis rentré », rappel d'arrêt et heure de retour corrigée ([RG-SOR-08](../02-regles-metier.md#rg-sor-08) à [RG-SOR-10](../02-regles-metier.md#rg-sor-10)). Dépend de : TODO-5.5, TODO-1.2.
  - Fait (2026-12-19) : rappel d'arrêt de RG-SOR-09 (aussi retour à moins de 200 m du départ depuis 20 min, en plus de 2 h à 20 m) ; à l'arrêt proposé, heure réelle de retour proposée (début de la dernière période immobile), confirmée ou corrigée, envoyée comme heure de fin, et « Corrigée : arrêt oublié jusqu'à <heure> » dans le résultat. Reste : notification au voyageur seul hors de l'application, répétée toutes les 2 h ; inscription de la mention dans le logbook du serveur (voir [Q-22](../06-questions-ouvertes.md#q-22)) ; essais ; vrai téléphone. Flutter absent : `analyze` et `test` non lancés.
- [~] **TODO-5.8**: SOS à terre ([RG-SOS-01](../02-regles-metier.md#rg-sos-01) à [RG-SOS-04](../02-regles-metier.md#rg-sos-04)). Dépend de : TODO-3.2, TODO-4.4.
  - Critères d'acceptation : SOS essayé sans Internet, sans réseau et sans GPS.
  - Fait (2026-12-19), sans Flutter sur place (ni analyse ni essais joués ; le workflow « AppVerification » les lance) : textes des cinq langues sans mot marin ni VHF/196/CROSS (112, 15, 17, 18, 114 d'après [conduite-apres-sos](../textes/conduite-apres-sos.md)) ; SMS SOS à terre en un seul message « SOS Roadlink : <voyageur>, <type de sortie>. » avec problème, position, lien, procédure (plus de fiche bateau ni de second SMS) ; « Que faire maintenant » sans mayday ni balise. Reste : boutons d'appel du 112 et du 114 et position sur l'écran (maquette `que-faire.png`), phrase « Le 112 passe par le réseau de tous les opérateurs » (TODO-5.17), essais sans Internet, sans réseau et sans GPS.
- [ ] **TODO-5.9**: Logbook et page de l'aventure, ajout et correction après la sortie ([RG-LOG-01](../02-regles-metier.md#rg-log-01) à [RG-LOG-04](../02-regles-metier.md#rg-log-04), [RG-BOK-01](../02-regles-metier.md#rg-bok-01)). Dépend de : TODO-5.7.
- [ ] **TODO-5.10**: Book : liste, filtres, carte générale, statistiques ([RG-BOK-01](../02-regles-metier.md#rg-bok-01) à [RG-BOK-05](../02-regles-metier.md#rg-bok-05)). Dépend de : TODO-5.9, TODO-4.7.
- [!] **TODO-5.11**: Bloqué : bouton « Vitesse et cap » retiré de la sortie en cours à la demande de l'utilisateur ([D-45](../07-decisions.md#d-45)) ; à reprendre seulement s'il le redemande. « Vitesse et cap » en km/h, filtre pour la marche, le vélo et la moto, boussole à l'arrêt ([RG-VIT-01](../02-regles-metier.md#rg-vit-01) à [RG-VIT-08](../02-regles-metier.md#rg-vit-08)). Dépend de : TODO-5.5.
  - Critères d'acceptation : essayé à pied, à vélo et en voiture ; passage de la boussole au GPS sans saut gênant.
- [ ] **TODO-5.12**: « Mes amis » ([RG-PAR-01](../02-regles-metier.md#rg-par-01)). Dépend de : TODO-5.3.
- [ ] **TODO-5.13**: « Paramètres » ([RG-PRM-01](../02-regles-metier.md#rg-prm-01), [RG-PRM-02](../02-regles-metier.md#rg-prm-02), [RG-TYP-06](../02-regles-metier.md#rg-typ-06)). Dépend de : TODO-5.12.
- [~] **TODO-5.14**: « Offre et abonnement » commun ([RG-ECO-02](../02-regles-metier.md#rg-eco-02), [RG-ECO-03](../02-regles-metier.md#rg-eco-03)). Dépend de : TODO-4.6, TODO-2.4.
  - Fait (2026-12-19) : l'application envoie `application: fil_de_route` avec l'achat ; le texte dit que l'abonnement vaut aussi dans NautiLink (cinq langues) ; bouton « Restaurer mes achats » ; aucun achat proposé à un abonné ; essai `achats_test.dart` (non lancé : pas de Flutter sur place). Reste : essai sur de vrais magasins.
- [ ] **TODO-5.15**: Partir à plusieurs ([RG-GRP-01](../02-regles-metier.md#rg-grp-01), [RG-GRP-02](../02-regles-metier.md#rg-grp-02)). Dépend de : TODO-3.3, TODO-4.8.
- [ ] **TODO-5.16**: Veille : détection de l'immobilité, question « Tout va bien ? », alerte sans réponse ([RG-VEI-01](../02-regles-metier.md#rg-vei-01) à [RG-VEI-06](../02-regles-metier.md#rg-vei-06)). Dépend de : TODO-1.3, TODO-2.5, TODO-3.2, TODO-4.9.
  - Critères d'acceptation : essayé sur un vrai téléphone, écran éteint et en silencieux ; aucun ami prévenu pendant une pause où le voyageur répond, ni après un retour près du départ.

- [ ] **TODO-5.17**: Couverture dans l'application ([D-36](../07-decisions.md#d-36)) : « Réseau de mon téléphone » dans « Paramètres » (NL-RG-PRM-10, repris de NL-TODO-5.94), bouton « Couverture » sur la carte de la sortie en cours avec la couverture gardée autour du départ, affichée sans réseau sur le fond uni ([RG-CAR-02](../02-regles-metier.md#rg-car-02)), points arrivés en retard en pointillé dans le logbook (NL-RG-NAV-58, NL-RG-NAV-59), rappel du 112 dans « Que faire maintenant » ([RG-SOS-04](../02-regles-metier.md#rg-sos-04)), réglage « Contribuer à la carte des trous de réseau » et cases « Réseau souvent absent » (NL-RG-PRM-11, NL-RG-NAV-60, repris de NL-TODO-5.96) ([étude § 2.3](../etudes/couverture-reseau.md#23-application)). Dépend de : TODO-5.5, NL-TODO-5.94, NL-TODO-5.95, NL-TODO-5.96. À demander pendant la réalisation : rappel du 112 quand l'opérateur est inconnu.
  - Critères d'acceptation : scénario TS-SOS-05 ; couche affichée en mode avion après un départ avec réseau ; mention « Source : Arcep, Mon réseau mobile, <trimestre> » visible ; essayé sur une vraie sortie dans une zone mal couverte.

- [~] **TODO-5.18**: Bouton « Log de nav » renommé « Liste des sorties », ainsi que le titre de l'écran et le titre « Log de nav de {voyageur} sur {bateau} » de la liste. Demande de l'utilisateur du 2026-12-17, rappelée le 2026-12-18 ([D-47](../07-decisions.md#d-47), [RG-APP-09](../02-regles-metier.md#rg-app-09) ; proposition « Book » écartée). Fait dans les cinq fichiers `.arb` et les essais ; reste le même libellé sur le Web avec TODO-6.2. Dépend de : TODO-5.2.
  - À faire dans le même commit : question 16 tranchée en D-47 (« Liste des sorties »), mot ajouté au glossaire, « Log de nav » retiré de la liste d'attente de l'essai des mots marins (`app/test/mots_marins_test.dart`) ; même libellé sur le Web avec TODO-6.2.
  - Critères d'acceptation : plus aucun « Log de nav » affiché dans l'application, dans les cinq langues ; essai des mots marins vert.

- [~] **TODO-5.19**: « Couverture réseau » dans le menu ⋮ de l'accueil, vers la carte publique de l'Application web ([RG-CAR-03](../02-regles-metier.md#rg-car-03), [D-46](../07-decisions.md#d-46)). Fait dans `app/lib/screens/home.dart` et les cinq fichiers `.arb`. Dépend de la page `/couverture` du serveur (NL-TODO-6.78).
  - Critères d'acceptation : `flutter analyze` et `flutter test` verts ; l'entrée ouvre la carte sur un vrai téléphone.
- [~] **TODO-5.20**: Bouton « Carte » sur la sortie en cours, comme NautiLink ([RG-SOR-15](../02-regles-metier.md#rg-sor-15), [D-48](../07-decisions.md#d-48)). Demande de l'utilisateur du 2026-12-18. Fait : écran `app/lib/screens/carte_cap.dart` repris de NautiLink sans balisage marin, bouton dans `navigation_reel.dart`, textes des cinq langues, essai `app/test/carte_cap_test.dart`.
  - Critères d'acceptation : `flutter analyze` et `flutter test` verts ; sur un vrai téléphone, pendant une sortie, la carte montre la position et la direction suivie, et « Retour » ramène à la sortie.

- [~] **TODO-5.21**: Bloc chronomètre de la sortie en cours au même format que celui de l'écran de navigation de NautiLink (NL-RG-NAV-10, NL-D-229, NL-D-400, NL-D-402) : temps écoulé depuis le départ, distance, météo. Demande de l'utilisateur du 2026-12-18. Dépend de : TODO-5.5 ; météo de terre selon [D-52](../07-decisions.md#d-52).
  - Critères d'acceptation : même disposition, mêmes polices et mêmes tailles que le bloc de NautiLink ; temps et distance mis à jour pendant la sortie ; météo de terre (température, vent en km/h, pluie, D-52) ; `flutter analyze` et `flutter test` verts ; constaté sur un vrai téléphone.
  - Fait (2026-12-19) : `Chronos` au format de NautiLink, temps écoulé sans zéros non significatifs et distance en km, à la même taille (28), sans intitulé ; ancienne ligne « Distance parcourue … milles » retirée. Reste : météo de terre (D-52) : température et pluie absentes du serveur, question [Q-21](../06-questions-ouvertes.md#q-21) ; essai sur un vrai téléphone.

## 6. Web

- [ ] **TODO-6.1**: Page de suivi ([RG-WEB-01](../02-regles-metier.md#rg-web-01) à [RG-WEB-03](../02-regles-metier.md#rg-web-03)). Dépend de : TODO-4.5.
  - Critères d'acceptation : lisible sur un petit téléphone, mise à jour seule, absente des moteurs de recherche.
- [ ] **TODO-6.2**: Book, amis et paramètres sur le Web, aux couleurs de Roadlink. Dépend de : TODO-6.1 ; périmètre : [D-57](../07-decisions.md#d-57).
- [~] **TODO-6.3**: Site de présentation, en français et en anglais, avec conditions, confidentialité et avertissement. Dépend de : TODO-1.4, TODO-3.4.
  - Fait (2026-12-17), à la demande de l'utilisateur : site publié sur GitHub Pages (`site/`, workflow « Site ») ; 0.2.0 sur le modèle du site de NautiLink, en français et en anglais, fabriqué par `outils/site.py` à partir des documents (README, cahier des charges, parcours, modèle économique). Reste : conditions, confidentialité, avertissement ; page validée par l'utilisateur.

- [ ] **TODO-6.4**: Page de suivi : ligne de couverture sous « Pas de réseau » ([RG-SOR-06](../02-regles-metier.md#rg-sor-06), [D-36](../07-decisions.md#d-36)), couche « Couverture » de l'opérateur du voyageur sur la carte, légende, source, lien vers « Mon réseau mobile ». Dépend de : TODO-6.1, NL-TODO-6.61. À demander pendant la réalisation : ligne quand l'opérateur est inconnu.
  - Critères d'acceptation : scénario TS-SOR-09 ; lisible sur un petit téléphone ; aux couleurs de Roadlink ; textes dans les cinq langues.

- [ ] **TODO-6.5**: Site de présentation transformé en site de promotion, dont le seul but est de faire installer et utiliser l'application. Demande de l'utilisateur du 2026-12-17. Dépend de : TODO-6.3, TODO-3.4 ; liens des stores : TODO-8.5.
  - Contenu : accroche courte qui dit le bénéfice (partir l'esprit tranquille, les proches rassurés) plutôt que la description technique tirée des documents ; boutons de téléchargement (App Store, Google Play, et APK des releases GitHub en attendant les stores) en haut de la page et répétés plus bas ; cas d'usage concrets (marche, vélo, moto, voyage seul) ; captures de l'application réelle ; « comment ça marche » en trois étapes ; prix et abonnement commun avec NautiLink ; questions fréquentes. Le ton suit [05-identite-marque.md](../05-identite-marque.md).
  - Garde-fous : aucun témoignage, chiffre ou promesse de sécurité inventés ; l'avertissement (pas un moyen de secours, 112) reste visible (TODO-8.3).
  - Critères d'acceptation : le bouton de téléchargement est visible sans faire défiler, sur ordinateur et sur un petit téléphone ; chaque lien de téléchargement mène au bon fichier ou à la bonne fiche ; pages en français et en anglais ; page validée par l'utilisateur.

## 8. Essais et publication

- [~] **TODO-8.1**: Construction de l'APK et de l'IPA par GitHub, envoi à TestFlight. Dépend de : TODO-5.8.
  - Fait (2026-12-17) : workflows `AppAndroidAPK.yml` et `AppIphoneIPA.yml`, scripts de release (sur le modèle de NautiLink) ; le build n'a pas été vérifié avant son premier passage. Signature et envoi à TestFlight par secrets optionnels, sautés s'ils manquent.
  - Reste à faire par l'utilisateur : application « Roadlink » à créer dans App Store Connect et Google Play Console ; secrets et variables à créer, listés dans [publication-stores.md](../etudes/publication-stores.md).
- [ ] **TODO-8.2**: Essais réels sur iPhone et Android : une marche, une sortie à vélo, un trajet en train ; batterie mesurée sur 4 heures. Dépend de : TODO-8.1.
- [~] **TODO-8.3**: Avertissement bêta de Roadlink, qui dit que l'application n'est pas un moyen de secours. Dépend de : TODO-1.3.
  - Fait (2026-12-17) : sections 2 et 3 de l'avertissement réécrites à terre dans les cinq langues (plus de réglementation maritime, VHF ni chef de bord ; « pas un équipement de sécurité », 112, responsabilité du voyageur) ; essai des mots marins mis à jour. Texte proposé, non validé : à relire (TODO-1.3). `flutter analyze` et `flutter test` n'ont pas tourné ici (AppVerification les lance après envoi).
- [ ] **TODO-8.4**: Conditions, confidentialité : deux applications, un compte ([RG-PRM-02](../02-regles-metier.md#rg-prm-02)) ; carte des trous de réseau vécus, à laquelle les sorties contribuent (NL-D-382). Dépend de : TODO-6.3.
- [ ] **TODO-8.5**: Fiches des stores, sans « gratuit » dans le titre ([D-55](../07-decisions.md#d-55)), titre « Roadlink », sous-titre (App Store) et description courte (Google Play) « Your trail, your safety, your story. » ([D-60](../07-decisions.md#d-60)). Dépend de : TODO-3.4.
- [ ] **TODO-8.6**: Demande à Google Play pour les SMS automatiques ([D-54](../07-decisions.md#d-54)). Dépend de : TODO-8.5.
- [ ] **TODO-8.7**: Soumission à l'App Store et à Google Play. Dépend de : TODO-8.2, TODO-8.4, TODO-8.5 ; accord de l'utilisateur.
- [ ] **TODO-8.8**: Connexion par Google et par Apple sur Android. Demande de l'utilisateur du 2026-12-18 : « les connexions SSO Google et Android ne marchent pas ». Cause constatée dans le journal du build 73 (commit `3016e69`) : variables `ROADLINK_GOOGLE_SERVEUR` et `ROADLINK_APPLE_SERVICE` absentes (boutons désactivés, `app/README.md`) et APK signé avec une clé de débogage, différente à chaque build. Dépend de : TODO-8.1.
  - Reste à faire par l'utilisateur : clé de signature propre à Roadlink et ses quatre secrets `ANDROID_KEY*` ; identifiant OAuth Android pour `org.moulard.roadlink` avec l'empreinte SHA-1 de cette clé, dans le même projet Google Cloud que l'identifiant Web du serveur ; variables `ROADLINK_GOOGLE_SERVEUR` (identifiant Web accepté par le serveur de NautiLink) et `ROADLINK_APPLE_SERVICE` ([publication-stores.md](../etudes/publication-stores.md)).
  - Critères d'acceptation : sur un APK reconstruit, connexion par Google puis par Apple réussie sur Android, compte retrouvé dans NautiLink.

## 9. Évolutions futures

- [ ] **TODO-9.1**: Plan IGN comme second fond de carte en France. Dépend de : LOT-11.
- [ ] **TODO-9.2**: Cartes hors ligne et hébergeur de cartes ([D-58](../07-decisions.md#d-58)). Dépend de : LOT-11.
- [ ] **TODO-9.3**: Publicité ([D-56](../07-decisions.md#d-56)). Dépend de : LOT-11.
