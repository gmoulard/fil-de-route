# Roadlink — Scénarios de tests fonctionnels

Scénarios tirés des [règles métier](../02-regles-metier.md). Chacun porte un identifiant `TS-<DOMAINE>-<nn>` et cite la règle qu'il vérifie. Une règle qui renvoie à une question ouverte n'est pas testée tant que la question n'est pas tranchée. Les règles communes ont leurs scénarios dans le dépôt NautiLink.

Format : **Étant donné** (situation de départ), **Quand** (action), **Alors** (résultat attendu).

## 1. SOS

- **TS-SOS-01** ([RG-SOS-01](../02-regles-metier.md#rg-sos-01)) — Étant donné un compte sans abonnement, quand le voyageur ouvre l'écran de départ puis une sortie en cours, alors le bouton rouge « SOS » est présent et actif sur les deux.
- **TS-SOS-02** ([RG-SOS-02](../02-regles-metier.md#rg-sos-02)) — Étant donné une sortie en cours et trois amis, dont un décoché au départ, quand le voyageur confirme un SOS, alors les trois amis sont prévenus ; sans confirmation, rien ne part.
- **TS-SOS-03** ([RG-SOS-03](../02-regles-metier.md#rg-sos-03)) — Étant donné une sortie à vélo, quand un SOS part, alors le message donne le nom, le téléphone, « vélo », la position avec son heure et le 112 ; il ne contient ni « VHF », ni « CROSS », ni « Mayday », ni « bateau ».
- **TS-SOS-04** ([RG-SOS-05](../02-regles-metier.md#rg-sos-05)) — Étant donné une sortie en cours, quand personne ne confirme le SOS, alors aucun message intitulé « SOS » ne part, même si la veille prévient les amis.
- **TS-SOS-05** ([RG-SOS-04](../02-regles-metier.md#rg-sos-04), [D-36](../07-decisions.md#d-36)) — Étant donné un voyageur réglé sur « Free » qui envoie un SOS d'un lieu où Free n'a pas de couverture pour les appels, quand « Que faire maintenant » s'ouvre, alors il dit « Le 112 passe par le réseau de tous les opérateurs. » ; d'un lieu couvert, cette phrase n'apparaît pas.

## 2. Deux applications, un serveur

- **TS-APP-01** ([RG-APP-02](../02-regles-metier.md#rg-app-02)) — Étant donné un compte créé dans NautiLink, quand son propriétaire se connecte dans Roadlink avec les mêmes identifiants, alors il retrouve son nom, son téléphone et ses amis.
- **TS-APP-02** ([RG-APP-03](../02-regles-metier.md#rg-app-03)) — Étant donné un ami qui suit toutes les navigations d'une personne dans NautiLink, quand cette personne part à vélo avec Roadlink, alors cet ami peut suivre la sortie sans nouvelle invitation.
- **TS-APP-03** ([RG-APP-03](../02-regles-metier.md#rg-app-03)) — Étant donné un ami qui n'a accès qu'à une seule navigation, quand la personne part à vélo, alors cet ami ne voit pas la sortie.
- **TS-APP-04** ([RG-APP-04](../02-regles-metier.md#rg-app-04)) — Étant donné une sortie Roadlink, quand les e-mails, SMS et notifications partent, alors aucun ne contient « NautiLink », « navigation » ou « bateau ».
- **TS-APP-07** ([RG-APP-08](../02-regles-metier.md#rg-app-08)) — Étant donné un compte avec une navigation en mer et une sortie à vélo, quand il ouvre le book de Roadlink puis le log de nav de NautiLink, alors le premier ne montre que la sortie et le second que la navigation.
- **TS-APP-08** ([RG-APP-01](../02-regles-metier.md#rg-app-01)) — Étant donné un compte, quand il se connecte dans Roadlink et dans NautiLink, alors les deux parlent au même serveur, avec la même API.
- **TS-APP-09** ([RG-APP-06](../02-regles-metier.md#rg-app-06)) — Étant donné une règle commune de NautiLink citée par RG-APP-06, quand on l'essaie dans Roadlink, alors elle se comporte pareil, avec les mots du glossaire.
- **TS-APP-10** ([RG-APP-09](../02-regles-metier.md#rg-app-09)) — Étant donné des sorties à vélo et à pied, quand le voyageur touche « Liste des sorties » sur l'accueil, alors l'écran porte ce titre et chaque groupe s'intitule « Sorties : {type de sortie} » (avec « de {voyageur} » quand le serveur donne le nom).
- **TS-APP-05** ([RG-APP-05](../02-regles-metier.md#rg-app-05)) — Étant donné une version de NautiLink installée avant Roadlink, quand elle démarre, suit et termine une navigation, alors tout se passe comme avant, alerte de retard comprise.
- **TS-APP-06** ([RG-APP-07](../02-regles-metier.md#rg-app-07)) — Étant donné l'application dans chacune des cinq langues, quand on ouvre tous les écrans, alors aucun ne parle de météo marine, de bateau, d'équipage ni de VHF.

## 3. Types de sortie

- **TS-TYP-01** ([RG-TYP-01](../02-regles-metier.md#rg-typ-01), [RG-TYP-04](../02-regles-metier.md#rg-typ-04)) — Étant donné un compte neuf, quand il ouvre l'écran de départ, alors « Balade », « Marche », « Roller » et « Vélo » sont proposés dans cet ordre, « Balade » sélectionné.
- **TS-TYP-02** ([RG-TYP-02](../02-regles-metier.md#rg-typ-02)) — Étant donné un type « Moto » déjà ajouté, quand le voyageur ajoute « moto » avec un espace à la fin, alors « Moto » est sélectionné et aucun type n'est créé.
- **TS-TYP-03** ([RG-TYP-03](../02-regles-metier.md#rg-typ-03), [RG-TYP-04](../02-regles-metier.md#rg-typ-04)) — Étant donné des sorties faites en moto, puis à vélo, quand le voyageur ouvre l'écran de départ, alors l'ordre est « Vélo », « Moto », « Balade », « Marche », « Roller », « Vélo » sélectionné.
- **TS-TYP-04** ([RG-TYP-05](../02-regles-metier.md#rg-typ-05)) — Étant donné « Moto » ajouté sur un téléphone, quand le même compte ouvre l'application sur un autre, alors « Moto » y est proposé.
- **TS-TYP-05** ([RG-TYP-06](../02-regles-metier.md#rg-typ-06)) — Étant donné deux sorties en moto, quand le voyageur retire « Moto » dans « Paramètres », alors « Moto » n'est plus proposé et les deux sorties restent dans le book comme sorties en moto.
- **TS-TYP-06** ([RG-TYP-07](../02-regles-metier.md#rg-typ-07)) — Étant donné une sortie « Marche » et une sortie « Vélo » de même durée, quand on les ouvre dans le book, alors les deux ont un point toutes les 5 minutes, un tracé, une distance, une durée et un dénivelé.

## 4. Sorties

- **TS-SOR-01** ([RG-SOR-03](../02-regles-metier.md#rg-sor-03)) — Étant donné une sortie en cours, écran éteint, quand 30 minutes passent avec du réseau, alors six points précis sont arrivés, à une minute près.
- **TS-SOR-02** ([RG-SOR-05](../02-regles-metier.md#rg-sor-05)) — Étant donné une sortie en cours, quand le voyageur touche « Tout va bien », alors l'envoi part sans confirmation, le logbook a une ligne et la page de suivi affiche « Tout va bien » avec l'heure.
- **TS-SOR-03** ([RG-SOR-06](../02-regles-metier.md#rg-sor-06)) — Étant donné un « Tout va bien » puis des points qui avancent, quand un ami ouvre la page, alors il lit « Tout va bien » avec l'heure de son envoi, puis « En mouvement » avec l'heure du dernier point.
- **TS-SOR-11** ([RG-SOR-06](../02-regles-metier.md#rg-sor-06), [D-41](../07-decisions.md#d-41)) — Étant donné un « Tout va bien » envoyé il y a 2 h 10 avec la durée par défaut, quand un ami ouvre la page, alors il lit d'abord le signe de vie, puis « Tout va bien » avec son heure ; avec une durée réglée à 3 heures, « Tout va bien » reste en tête.
- **TS-SOR-04** ([RG-SOR-08](../02-regles-metier.md#rg-sor-08)) — Étant donné un téléphone sans réseau, quand le voyageur touche « Je suis rentré » et confirme, alors la sortie se termine sur le téléphone et l'arrivée part au retour du réseau avec son heure réelle.
- **TS-SOR-05** ([RG-SOR-10](../02-regles-metier.md#rg-sor-10)) — Étant donné une arrivée à 16:20 et un arrêt oublié jusqu'à 18:05, quand le voyageur arrête et confirme l'heure proposée, alors la durée s'arrête à 16:20 et le logbook dit « Corrigée : arrêt oublié jusqu'à 18:05 ».
- **TS-SOR-06** ([RG-SOR-09](../02-regles-metier.md#rg-sor-09)) — Étant donné une sortie en cours et un téléphone immobile depuis 2 heures, quand le rappel d'arrêt part, alors seul le voyageur le reçoit et la sortie reste en cours.
- **TS-SOR-08** ([RG-SOR-02](../02-regles-metier.md#rg-sor-02)) — Étant donné un départ en balade sans nom le 17 décembre, quand la sortie commence, alors elle s'appelle « Balade du 17 décembre », et son nom peut être changé.
- **TS-SOR-10** ([RG-SOR-02](../02-regles-metier.md#rg-sor-02), [D-38](../07-decisions.md#d-38)) — Étant donné une première sortie, quand le voyageur ouvre l'écran de départ, alors le délai « Pas de réseau » vaut 1 heure ; étant donné une sortie précédente à 1 h 30, alors il vaut 1 h 30, et sans point pendant 1 h 30 les amis lisent « Pas de réseau » et sont prévenus.
- **TS-SOR-09** ([RG-SOR-06](../02-regles-metier.md#rg-sor-06), [D-36](../07-decisions.md#d-36)) — Étant donné un voyageur réglé sur « Orange » sans point depuis 60 minutes, quand un ami ouvre la page de suivi, alors il lit « Pas de réseau », puis « Zone peu couverte par Orange d'après l'Arcep » si le dernier point est en couverture limitée ou absente, « Zone couverte par Orange d'après l'Arcep » s'il est en bonne ou très bonne couverture, et aucune ligne hors de France.
- **TS-SOR-07** ([RG-SOR-12](../02-regles-metier.md#rg-sor-12)) — Étant donné une navigation NautiLink en cours sur le téléphone, quand le voyageur part avec Roadlink, alors les deux sont en cours et gardent chacune leurs points.

### 4.1 Veille

- **TS-VEI-01** ([RG-VEI-02](../02-regles-metier.md#rg-vei-02)) — Étant donné un voyageur arrêté pour déjeuner, quand le téléphone demande « Tout va bien ? » et qu'il répond, alors aucun ami n'est prévenu.
- **TS-VEI-02** ([RG-VEI-03](../02-regles-metier.md#rg-vei-03), [RG-VEI-05](../02-regles-metier.md#rg-vei-05)) — Étant donné un ami décoché au départ, quand le voyageur ne répond pas, alors cet ami est prévenu comme les autres ; le message dit « ne répond pas », donne le dernier point et le 112, et ne s'appelle pas « SOS ».
- **TS-VEI-03** ([RG-VEI-04](../02-regles-metier.md#rg-vei-04)) — Étant donné un téléphone éteint pendant une sortie, quand 1 heure passe, alors tous les amis sont prévenus une seule fois, et pas de nouveau 1 heure plus tard.
- **TS-VEI-04** ([RG-VEI-06](../02-regles-metier.md#rg-vei-06)) — Étant donné des amis prévenus après 1 heure sans réseau, quand un point arrive, alors ces amis, et eux seuls, reçoivent la fin de l'alerte avec cette position.
- **TS-VEI-05** ([RG-VEI-01](../02-regles-metier.md#rg-vei-01)) — Étant donné la veille coupée dans « Paramètres », quand le téléphone reste immobile puis s'éteint, alors aucun ami n'est prévenu ; le bouton SOS marche toujours.
- **TS-VEI-06** ([RG-VEI-05](../02-regles-metier.md#rg-vei-05), [D-36](../07-decisions.md#d-36)) — Étant donné une sortie sans point depuis 1 heure, quand l'alerte « Aucune position » part, alors elle dit que c'est fréquent dans une zone sans réseau, puis donne le paragraphe « Réseau mobile » de NautiLink avec « points » et « sortie », sans mot marin.
- **TS-SOR-12** ([RG-SOR-01](../02-regles-metier.md#rg-sor-01), [RG-SOR-13](../02-regles-metier.md#rg-sor-13)) — Étant donné l'application fermée de force pendant une sortie, quand elle est rouverte, alors la sortie est toujours en cours et les points reprennent ; aucune sortie ne démarre sans appui sur « Partir ».
- **TS-SOR-13** ([RG-SOR-04](../02-regles-metier.md#rg-sor-04), [RG-SOR-07](../02-regles-metier.md#rg-sor-07), [RG-SOR-11](../02-regles-metier.md#rg-sor-11)) — Étant donné la sortie en cours, alors l'écran montre l'heure du dernier point, la durée, la distance et les boutons de RG-SOR-04 ; une note ne part qu'au partage, à son point ; « Réglages » ne change que cette sortie.
- **TS-SOR-14** ([RG-SOR-14](../02-regles-metier.md#rg-sor-14)) — Sans objet : règle abandonnée, remplacée par la veille ([RG-VEI-01](../02-regles-metier.md#rg-vei-01) à [RG-VEI-06](../02-regles-metier.md#rg-vei-06)), testée par TS-VEI-01 à TS-VEI-06.
- **TS-SOR-15** ([RG-SOR-15](../02-regles-metier.md#rg-sor-15)) — Étant donné une sortie en cours avec position GPS, quand le voyageur touche « Carte », alors une carte plein écran s'ouvre avec la mention d'OpenStreetMap, un point bleu sur sa position et un trait rouge dans la direction suivie ; rien n'est envoyé ; « Retour » la ferme.
- **TS-CAR-01** ([RG-CAR-01](../02-regles-metier.md#rg-car-01), [RG-CAR-02](../02-regles-metier.md#rg-car-02)) — Étant donné une carte affichée, alors la mention OpenStreetMap est visible, sans balisage marin ; en mode avion, le tracé s'affiche sur fond uni.
- **TS-CAR-02** ([RG-CAR-03](../02-regles-metier.md#rg-car-03)) — Étant donné l'accueil, quand le voyageur ouvre le menu ⋮, alors « Couverture réseau » est avant « Assistance » et ouvre la carte publique de couverture dans le navigateur Internet.

## 5. Vitesse et cap

- **TS-VIT-01** ([RG-VIT-04](../02-regles-metier.md#rg-vit-04)) — Étant donné l'écran ouvert, quand le voyageur marche puis s'arrête et tourne sur lui-même, alors le cap suit d'abord la direction de marche (« GPS »), puis celle du téléphone (« Boussole »).
- **TS-VIT-02** ([RG-VIT-07](../02-regles-metier.md#rg-vit-07)) — Étant donné l'unité « mph » choisie sur un téléphone, quand le même compte ouvre l'écran sur un autre téléphone, alors l'unité y est km/h.
- **TS-VIT-03** ([RG-VIT-01](../02-regles-metier.md#rg-vit-01)) — Étant donné l'écran ouvert pendant 10 minutes, quand on lit le logbook, alors aucune ligne n'a été ajoutée à part les points habituels.
- **TS-VIT-04** ([RG-VIT-02](../02-regles-metier.md#rg-vit-02), [RG-VIT-03](../02-regles-metier.md#rg-vit-03)) — Étant donné l'écran « Vitesse et cap » ouvert, quand le voyageur touche la vitesse, alors elle s'affiche en pleine page ; un nouvel appui rend la vitesse en haut et la boussole en bas ; la vitesse a une décimale et la barre « Vitesse » est deux fois plus longue que la barre « GPS ».
- **TS-VIT-05** ([RG-VIT-05](../02-regles-metier.md#rg-vit-05), [RG-VIT-06](../02-regles-metier.md#rg-vit-06)) — Étant donné la boussole en pleine page, quand le voyageur change de direction pendant 10 minutes, alors la courbe de cap passe derrière la boussole ; le bouton passe de « Réactif » à « Stable » puis « Mixte ».
- **TS-VIT-06** ([RG-VIT-08](../02-regles-metier.md#rg-vit-08)) — Étant donné le mode nuit, quand l'écran est ouvert plusieurs minutes, alors il est rouge sur fond noir et ne s'éteint pas.

## 6. Logbook et book

- **TS-LOG-01** ([RG-LOG-02](../02-regles-metier.md#rg-log-02)) — Étant donné une note dans le logbook, quand une personne ouvre le lien de l'aventure sans compte, alors elle lit cette note.
- **TS-LOG-02** ([RG-LOG-03](../02-regles-metier.md#rg-log-03)) — Étant donné une heure sans réseau avec deux notes et une photo, quand le réseau revient, alors tout arrive une seule fois, aux heures du téléphone.
- **TS-LOG-03** ([RG-LOG-01](../02-regles-metier.md#rg-log-01), [RG-LOG-04](../02-regles-metier.md#rg-log-04)) — Étant donné une aventure terminée, quand le voyageur ouvre le logbook, alors il peut modifier ses notes et ses photos, et ne peut modifier ni un point, ni un « Tout va bien », ni un SOS.
- **TS-BOK-01** ([RG-BOK-03](../02-regles-metier.md#rg-bok-03)) — Étant donné trois balades et deux sorties à vélo dans l'année, quand le voyageur choisit « Vélo », alors la liste et les chiffres ne comptent que les deux sorties à vélo.
- **TS-BOK-02** ([RG-BOK-01](../02-regles-metier.md#rg-bok-01), [RG-BOK-02](../02-regles-metier.md#rg-bok-02)) — Étant donné trois aventures terminées, quand le voyageur ouvre le book, alors chaque aventure a une page (carte, chiffres, logbook) et la carte générale montre les trois tracés.
- **TS-BOK-03** ([RG-BOK-05](../02-regles-metier.md#rg-bok-05)) — Étant donné une aventure terminée supprimée, quand 29 jours passent, alors elle se restaure depuis la corbeille ; après 30 jours, non.
- **TS-BOK-04** ([RG-BOK-04](../02-regles-metier.md#rg-bok-04)) — Étant donné une sortie à vélo dont l'altitude du GPS oscille de 3 m autour de 100 m sur le plat, quand l'altitude du terrain est demandée au service d'altitude, alors le dénivelé est la somme des montées du terrain, sans les oscillations du GPS.

## 7. Partage

- **TS-PAR-01** ([RG-PAR-02](../02-regles-metier.md#rg-par-02)) — Étant donné une aventure en cours, quand une personne sans lien ni accès essaie l'adresse de l'aventure, alors elle ne voit rien ; l'aventure n'apparaît dans aucune liste ni moteur de recherche.
- **TS-PAR-02** ([RG-PAR-04](../02-regles-metier.md#rg-par-04)) — Étant donné un lien envoyé, quand le voyageur crée un nouveau lien, alors l'ancien ne s'ouvre plus et le nouveau s'ouvre.
- **TS-PAR-03** ([RG-PAR-05](../02-regles-metier.md#rg-par-05)) — Étant donné un ami décoché pour les e-mails et les SMS, quand la sortie démarre, alors il ne reçoit rien mais peut ouvrir l'aventure.
- **TS-PAR-04** ([RG-PAR-01](../02-regles-metier.md#rg-par-01), [RG-PAR-03](../02-regles-metier.md#rg-par-03)) — Étant donné un ami qui suit toutes les aventures, quand le voyageur part, alors l'ami voit la sortie ; il n'existe pas de sortie privée.
- **TS-PAR-05** ([RG-PAR-06](../02-regles-metier.md#rg-par-06)) — Étant donné « Envoyer le lien » touché, alors l'application rappelle que celui qui reçoit le lien peut le transmettre.
- **TS-GRP-01** ([RG-GRP-01](../02-regles-metier.md#rg-grp-01), [RG-GRP-02](../02-regles-metier.md#rg-grp-02)) — Étant donné deux comptes dans une même aventure, quand chacun écrit une note, alors le logbook est unique, chaque ligne porte le prénom de son auteur et chacun ne modifie que ses lignes.
- **TS-GRP-02** ([RG-GRP-03](../02-regles-metier.md#rg-grp-03)) — Étant donné trois participants, quand l'un supprime son compte, alors ses lignes et son tracé sont retirés ; seul le créateur termine l'aventure pour tous.
- **TS-WEB-01** ([RG-WEB-01](../02-regles-metier.md#rg-web-01), [RG-WEB-02](../02-regles-metier.md#rg-web-02), [RG-WEB-03](../02-regles-metier.md#rg-web-03)) — Étant donné un lien d'aventure ouvert sur un téléphone sans l'application, alors la page est en lecture seule, aux couleurs et au vocabulaire de Roadlink, et explique qu'un point arrive toutes les 5 minutes.
- **TS-WEB-02** ([RG-WEB-04](../02-regles-metier.md#rg-web-04)) — Étant donné l'Application web ouverte avec un compte Roadlink, quand on cherche un moyen de partir, alors aucun bouton ne démarre une sortie.

## 8. Abonnement et paramètres

- **TS-ECO-01** ([RG-ECO-02](../02-regles-metier.md#rg-eco-02), [RG-ECO-03](../02-regles-metier.md#rg-eco-03)) — Étant donné un abonnement acheté dans NautiLink, quand le même compte ouvre « Offre et abonnement » dans Roadlink, alors l'abonnement est actif avec sa date de fin et aucun achat n'est proposé.
- **TS-PRM-01** ([RG-PRM-02](../02-regles-metier.md#rg-prm-02)) — Étant donné le nom changé dans Roadlink, quand le compte ouvre NautiLink, alors le nouveau nom y est affiché.
- **TS-PRM-02** ([RG-PRM-01](../02-regles-metier.md#rg-prm-01)) — Étant donné un réglage changé dans « Paramètres » sur un téléphone, quand le même compte ouvre « Paramètres » sur un autre, alors le réglage y est le même et n'apparaît qu'à un seul endroit.
- **TS-ECO-02** ([RG-ECO-01](../02-regles-metier.md#rg-eco-01)) — Étant donné un compte sans abonnement, quand il part, alors il n'est limité ni en durée ni en nombre de sorties ; seuls photos, messages vocaux et SMS du serveur le sont.

