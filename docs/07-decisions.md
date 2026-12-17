# Fil de Route — Journal des décisions

Chaque arbitrage est tracé ici avec un identifiant `D-nn`, sa date, le problème posé et le choix retenu. Une décision n'est jamais modifiée après coup : celle qui en remplace une autre reçoit un nouvel identifiant et indique « remplace D-nn ».

Toute décision est reportée dans le même changement dans les [règles métier](02-regles-metier.md) et les documents concernés, et la question correspondante est retirée des [questions ouvertes](06-questions-ouvertes.md).

## 2026-12-17 — Naissance du projet

Choix du porteur du projet, sauf D-18 et D-20, tirés du cahier des charges et à infirmer si besoin.

| Id | Sujet | Question | Décision | Règles |
|----|-------|----------|----------|--------|
| <a id="d-01"></a>D-01 | Nature du projet | Faire un clone de NautiLink pour partager une aventure à terre. | Nouvelle application, nouveau dépôt, nouveau nom. Le code de l'application part d'une copie de celui de NautiLink. | [RG-APP-01](02-regles-metier.md#rg-app-01) |
| <a id="d-02"></a>D-02 | But | À quoi sert l'application ? | Rassurer ses proches sans se sentir pisté, être secouru, partager un moment fort quand on en a envie, garder un « book » de ses aventures. | [RG-SOR-07](02-regles-metier.md#rg-sor-07), [RG-BOK-01](02-regles-metier.md#rg-bok-01) |
| <a id="d-03"></a>D-03 | Rien d'automatique | Que faire si la personne oublie d'arrêter, ne bouge plus ou ne répond plus ? | L'application ne prévient jamais un proche à la place du voyageur. Un oubli d'arrêt donne seulement un rappel au voyageur. | [RG-SOR-09](02-regles-metier.md#rg-sor-09), [RG-SOR-14](02-regles-metier.md#rg-sor-14), [RG-SOS-05](02-regles-metier.md#rg-sos-05) |
| <a id="d-04"></a>D-04 | « Tout va bien » | Bouton, ou signe de vie du téléphone ? | Les deux : le bouton écrit « Tout va bien », le téléphone donne un signe de vie. | [RG-SOR-05](02-regles-metier.md#rg-sor-05), [RG-SOR-06](02-regles-metier.md#rg-sor-06) |
| <a id="d-05"></a>D-05 | Modèle économique | Gratuit sans photo et payant avec, publicité, ou le modèle de NautiLink ? | Le même modèle que NautiLink (NL-D-367). Refusés : photo de couverture gardée en gratuit, SMS de SOS offert à tous. | [RG-ECO-01](02-regles-metier.md#rg-eco-01) |
| <a id="d-06"></a>D-06 | Nom et accroche | Plusieurs noms étudiés ; « Échappée » refusé. | « Fil de Route », avec l'accroche « Fil de Route, le road book gratuit de vos aventures. » | [charte](05-identite-marque.md) |
| <a id="d-07"></a>D-07 | Logbook | « Logbook » souhaité, sans alourdir le nom. | « Logbook » est le journal d'une sortie, heure par heure ; « book » réunit toutes les aventures. | [RG-LOG-01](02-regles-metier.md#rg-log-01), [RG-BOK-01](02-regles-metier.md#rg-bok-01) |
| <a id="d-08"></a>D-08 | Précision des positions | Une zone de 2 km avait été proposée pour les proches. | Points précis, toutes les 5 minutes, pour tous les types de sortie. | [RG-SOR-03](02-regles-metier.md#rg-sor-03) |
| <a id="d-09"></a>D-09 | Types de sortie | Liste fermée, ou choix de l'utilisateur ? | Balade, marche, roller, vélo, et les types ajoutés par l'utilisateur, retenus ; les derniers utilisés en premier, le dernier par défaut. | [RG-TYP-01](02-regles-metier.md#rg-typ-01) à [RG-TYP-07](02-regles-metier.md#rg-typ-07) |
| <a id="d-10"></a>D-10 | Partage | Un mode public avait été proposé. | Le même système que NautiLink : seuls les amis et ceux qui ont le lien voient la position. | [RG-PAR-01](02-regles-metier.md#rg-par-01) à [RG-PAR-06](02-regles-metier.md#rg-par-06) |
| <a id="d-11"></a>D-11 | Sortie privée | Faut-il pouvoir partir sans que personne ne voie ? | Non, pas de sortie privée ; aucune ligne privée dans le logbook. | [RG-PAR-03](02-regles-metier.md#rg-par-03), [RG-LOG-02](02-regles-metier.md#rg-log-02) |
| <a id="d-12"></a>D-12 | Vitesse et cap | Reprendre l'écran de NautiLink. | Oui, dans sa version du 2026-12-17 (NL-D-368), en km/h par défaut. | [RG-VIT-01](02-regles-metier.md#rg-vit-01) à [RG-VIT-08](02-regles-metier.md#rg-vit-08) |
| <a id="d-13"></a>D-13 | Boussole | À l'arrêt, le GPS ne donne pas de direction. | Boussole du téléphone à l'arrêt, GPS en mouvement. | [RG-VIT-04](02-regles-metier.md#rg-vit-04) |
| <a id="d-14"></a>D-14 | Paramètres | Ajouter la gestion des paramètres. | Une page à rubriques, chaque réglage à un seul endroit. | [RG-PRM-01](02-regles-metier.md#rg-prm-01) |
| <a id="d-15"></a>D-15 | Style | Thème des écrans. | Nature, forêt, montagne. Maquettes de 13 écrans. | [charte](05-identite-marque.md), [RG-SOR-04](02-regles-metier.md#rg-sor-04) |
| <a id="d-16"></a>D-16 | Cartes | OpenStreetMap ou cartes IGN au 1:25 000 ? | OpenStreetMap. Les cartes IGN au 1:25 000 demandent une licence payante pour une application grand public. | [RG-CAR-01](02-regles-metier.md#rg-car-01) |
| <a id="d-17"></a>D-17 | Aventure à plusieurs | Dès la première version, ou plus tard ? | Dès la première version, avec un seul book commun. | [RG-GRP-01](02-regles-metier.md#rg-grp-01), [RG-GRP-02](02-regles-metier.md#rg-grp-02) |
| <a id="d-18"></a>D-18 | SOS à terre | Le SOS de NautiLink parle de VHF, de CROSS et de Mayday. | 112, et 114 par SMS pour qui ne peut pas téléphoner. Choix tiré du cahier des charges ; le texte reste à valider ([Q-11](06-questions-ouvertes.md#q-11)). | [RG-SOS-03](02-regles-metier.md#rg-sos-03), [RG-SOS-04](02-regles-metier.md#rg-sos-04) |
| <a id="d-19"></a>D-19 | Licence | Quelle licence pour le dépôt ? | La même que NautiLink : tous droits réservés, code visible pour information. | [`LICENSE`](../LICENSE) |
| <a id="d-20"></a>D-20 | Fonctions de NautiLink non reprises | Météo marine, cartes et balisage marins, mémo en mer, « PAN - Incident », chef de bord, personnes à bord, fiche bateau, destination, forum, alerte de retard. | Non reprises. Choix tiré du cahier des charges. | [RG-APP-07](02-regles-metier.md#rg-app-07) |
| <a id="d-21"></a>D-21 | Serveur commun | Le cahier des charges prévoyait un serveur séparé, copié de NautiLink. | API communes avec NautiLink : un seul serveur et une seule base pour les deux applications. L'API n'évolue que par ajouts, NautiLink ne change pas. | [RG-APP-01](02-regles-metier.md#rg-app-01), [RG-APP-04](02-regles-metier.md#rg-app-04), [RG-APP-05](02-regles-metier.md#rg-app-05) |
| <a id="d-22"></a>D-22 | Compte | Un ou deux comptes ? | Un seul compte pour les deux applications. | [RG-APP-02](02-regles-metier.md#rg-app-02), [RG-PRM-02](02-regles-metier.md#rg-prm-02) |
| <a id="d-23"></a>D-23 | Amis | Les amis de NautiLink voient-ils les sorties à terre ? | Oui, ils voient tout : en mer et à terre, sans réglage à part. | [RG-APP-03](02-regles-metier.md#rg-app-03) |
| <a id="d-24"></a>D-24 | Abonnement | Un abonnement par application, ou un seul ? | Un seul abonnement pour les deux applications. | [RG-ECO-02](02-regles-metier.md#rg-eco-02), [RG-ECO-03](02-regles-metier.md#rg-eco-03) |
| <a id="d-25"></a>D-25 | Méthode | Comment conduire le projet ? | Comme NautiLink : spécification qui fait foi, règles `RG-`, questions `Q-`, décisions `D-`, feuille de route `TODO-` en lots, une action par commit poussé sur `main`. Les modifications du serveur se font sur une branche du dépôt NautiLink, car sa branche `main` met la production à jour. | [`CLAUDE.md`](../CLAUDE.md), [TODO](todo/TODO.md) |

## 2026-12-17 — Décisions avant le code

| Id | Sujet | Question | Décision | Règles |
|----|-------|----------|----------|--------|
| <a id="d-26"></a>D-26 | Listes | Avec un serveur commun, chaque application montre-t-elle les sorties de l'autre (ancienne question 04) ? | Non : chacune affiche les siennes ; l'ami suit le reste par le lien reçu. | [RG-APP-08](02-regles-metier.md#rg-app-08) |
| <a id="d-27"></a>D-27 | Rappel d'arrêt | Quand rappeler d'arrêter (ancienne question 05) ? | Après 2 heures sans bouger, ou 20 minutes après un retour près du départ. | [RG-SOR-09](02-regles-metier.md#rg-sor-09) |
| <a id="d-28"></a>D-28 | Aventure sans nom | Quel nom (ancienne question 14) ? | Le type et la date : « Balade du 17 décembre », modifiable ensuite. | [RG-SOR-02](02-regles-metier.md#rg-sor-02) |
| <a id="d-29"></a>D-29 | Notification « Tout va bien » | Notification à chaque envoi, ou lecture sur la page seulement (ancienne question 15) ? | Une notification à chaque envoi, que chaque ami peut couper. | [RG-SOR-05](02-regles-metier.md#rg-sor-05), [RG-PRM-01](02-regles-metier.md#rg-prm-01) |
| <a id="d-30"></a>D-30 | SOS impossible à presser | La proposition de ne rien faire seul est refusée (ancienne question 02). | L'application veille, d'office à chaque sortie : elle demande « Tout va bien ? » quand le téléphone ne bouge plus et prévient tous les amis sans réponse ; le serveur les prévient aussi après 1 heure sans position, comme dans NautiLink. Se coupe dans « Paramètres ». Remplace [D-03](07-decisions.md#d-03) pour l'absence d'alerte, et [D-20](07-decisions.md#d-20) pour l'alerte de retard ; l'application n'arrête toujours pas la sortie elle-même. | [RG-VEI-01](02-regles-metier.md#rg-vei-01) à [RG-VEI-06](02-regles-metier.md#rg-vei-06), [RG-SOR-14](02-regles-metier.md#rg-sor-14), [RG-SOS-05](02-regles-metier.md#rg-sos-05) |
| <a id="d-31"></a>D-31 | « Tout va bien ? » | Quand demander, combien de temps pour répondre (ancienne question 16) ? | Après 1 heure à moins de 50 mètres ; sonne et vibre toutes les 2 minutes ; 10 minutes pour répondre ; boutons « Tout va bien », « Je suis rentré », « SOS » ; reposée après chaque nouvelle heure sans bouger ; jamais à moins de 200 mètres du départ, où seul le rappel d'arrêt s'applique. | [RG-VEI-02](02-regles-metier.md#rg-vei-02) |
