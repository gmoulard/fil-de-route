# Roadlink — Règles métier

Chaque règle a un identifiant stable `RG-<DOMAINE>-<nn>`. On cite une règle par son identifiant dans les autres documents, le code, les essais et les tickets. Un identifiant n'est jamais réutilisé : une règle abandonnée est barrée et renvoie à la décision qui l'a remplacée.

Ce fichier ne contient que les règles propres à Roadlink. Les règles communes restent dans les règles métier de NautiLink et sont citées avec le préfixe `NL-` ([RG-APP-06](#rg-app-06)). Les sujets ouverts renvoient à une question `Q-nn` de [06-questions-ouvertes.md](06-questions-ouvertes.md), les arbitrages à [07-decisions.md](07-decisions.md). Vocabulaire : [00-glossaire.md](00-glossaire.md).

## 1. Deux applications, un serveur

- <a id="rg-app-01"></a>**RG-APP-01** — Roadlink et NautiLink utilisent le même serveur : même API, même base de données, même espace administrateur ([D-21](07-decisions.md#d-21)). Le code du serveur est dans le dépôt NautiLink et suit ses règles.
- <a id="rg-app-02"></a>**RG-APP-02** — Un seul compte sert dans les deux applications, avec la même connexion : e-mail et mot de passe, Google, Apple, ou compte par défaut (NL-RG-CPT-01, NL-RG-CPT-02, NL-RG-CPT-18) ([D-22](07-decisions.md#d-22)).
- <a id="rg-app-03"></a>**RG-APP-03** — La liste d'amis est commune. Un ami qui suit toutes les aventures d'une personne suit ses navigations en mer et ses sorties à terre, sans réglage à part ([D-23](07-decisions.md#d-23)). Un accès donné pour une seule navigation ou une seule sortie ne vaut que pour elle (NL-RG-PAR-02).
- <a id="rg-app-04"></a>**RG-APP-04** — Chaque sortie porte l'application qui l'a créée. Le nom, les textes, les liens, les e-mails, les SMS et les notifications d'une sortie sont ceux de Roadlink ; ceux d'une navigation restent ceux de NautiLink ([D-21](07-decisions.md#d-21)).
- <a id="rg-app-05"></a>**RG-APP-05** — Rien ne change pour NautiLink : une version de NautiLink déjà installée garde exactement le même comportement. Toute évolution de l'API est un ajout ([D-21](07-decisions.md#d-21)).
- <a id="rg-app-08"></a>**RG-APP-08** — Chaque application n'affiche que ce qu'elle a créé : Roadlink les sorties à terre, NautiLink les navigations en mer. Un ami reçoit toujours le message avec le lien, qui ouvre la page de suivi dans son navigateur Internet, sans installer l'autre application ([D-26](07-decisions.md#d-26)).
- <a id="rg-app-06"></a>**RG-APP-06** — Règles de NautiLink qui valent aussi pour Roadlink, avec les mots du [glossaire](00-glossaire.md) :

| Sujet | Règles communes |
|-------|-----------------|
| Comptes, connexion, compte par défaut, suppression | NL-RG-CPT-01, NL-RG-CPT-02, NL-RG-CPT-06 à NL-RG-CPT-25, NL-RG-CPT-27 |
| Positions, batterie, GPS | NL-RG-NAV-05, NL-RG-GPS-01 à NL-RG-GPS-07 |
| Envoi différé, hors connexion | NL-RG-COM-01 à NL-RG-COM-08 |
| SMS du téléphone et du serveur | NL-RG-SMS-01 à NL-RG-SMS-09, NL-RG-SMS-11 à NL-RG-SMS-16 |
| Amis, invitations, accès, lien | NL-RG-CTC-01 à NL-RG-CTC-06, NL-RG-PAR-01 à NL-RG-PAR-15 |
| SOS : destinataires, position transmise, historique | NL-RG-SOS-03 à NL-RG-SOS-06, NL-RG-SOS-09 à NL-RG-SOS-16, NL-RG-SOS-18 à NL-RG-SOS-21 |
| Offre gratuite et abonnement | NL-RG-ECO-06 à NL-RG-ECO-09, NL-RG-ECO-11, NL-RG-ECO-13 à NL-RG-ECO-15 |
| E-mails, notifications, alerte sans position | NL-RG-NOT-01 à NL-RG-NOT-06, NL-RG-NOT-08 à NL-RG-NOT-10 |
| Conservation des données | NL-RG-DON-01 à NL-RG-DON-03 |
| iPhone, Android | NL-RG-IOS-01 à NL-RG-IOS-10, NL-RG-AND-01 à NL-RG-AND-09 |

- <a id="rg-app-07"></a>**RG-APP-07** — Ne valent pas pour Roadlink : la météo marine (la météo de terre vaut, [D-52](07-decisions.md#d-52)), les cartes et le balisage marins, le mémo sécurité en mer, « PAN - Incident », le chef de bord, les personnes à bord, la fiche bateau, la destination et le forum ([D-20](07-decisions.md#d-20)).
- <a id="rg-app-09"></a>**RG-APP-09** — La liste des sorties enregistrées s'ouvre par le bouton « Liste des sorties » de l'accueil et porte ce titre ; chaque groupe s'intitule « Sorties : {type de sortie} », ou « Sorties de {voyageur} : {type de sortie} » quand le serveur donne le nom du voyageur ([D-47](07-decisions.md#d-47)).

## 2. Types de sortie

- <a id="rg-typ-01"></a>**RG-TYP-01** — L'application propose quatre types : « Balade », « Marche », « Roller » et « Vélo » ([D-09](07-decisions.md#d-09)).
- <a id="rg-typ-02"></a>**RG-TYP-02** — « Autre » ouvre un champ de 20 caractères au plus, qui ajoute un type au compte. Un type déjà présent n'est pas créé deux fois : la comparaison ignore les majuscules, les accents et les espaces en trop ([D-09](07-decisions.md#d-09)).
- <a id="rg-typ-03"></a>**RG-TYP-03** — Les types déjà utilisés viennent en premier, du plus récent au plus ancien. Les autres suivent, dans l'ordre de [RG-TYP-01](#rg-typ-01) ([D-09](07-decisions.md#d-09)).
- <a id="rg-typ-04"></a>**RG-TYP-04** — Le type de la dernière sortie est déjà sélectionné. À la première sortie, c'est « Balade » ([D-09](07-decisions.md#d-09)).
- <a id="rg-typ-05"></a>**RG-TYP-05** — Les types et leur historique sont liés au compte : ils sont les mêmes sur tous les appareils. Sans réseau, l'application utilise la dernière liste reçue, complétée de ce qui a été fait sur le téléphone ([D-09](07-decisions.md#d-09)).
- <a id="rg-typ-06"></a>**RG-TYP-06** — Un type ajouté se retire dans « Paramètres » ([RG-PRM-01](#rg-prm-01)). Il n'est plus proposé, mais les sorties déjà faites le gardent. Les quatre types de [RG-TYP-01](#rg-typ-01) ne se retirent pas ([D-14](07-decisions.md#d-14)).
- <a id="rg-typ-07"></a>**RG-TYP-07** — Tous les types fonctionnent de la même façon : un point toutes les 5 minutes, et dans le book le tracé, la distance, la durée et le dénivelé ([D-09](07-decisions.md#d-09)).
- <a id="rg-typ-08"></a>**RG-TYP-08** — Les noms des quatre types de [RG-TYP-01](#rg-typ-01) s'affichent dans la langue de l'application ; le nom français enregistré par le serveur reste l'identité du type ([D-68](07-decisions.md#d-68)).

## 3. Sorties

- <a id="rg-sor-01"></a>**RG-SOR-01** — Une sortie commence quand le voyageur touche « Partir ». Rien ne démarre tout seul ([D-03](07-decisions.md#d-03)).
- <a id="rg-sor-02"></a>**RG-SOR-02** — L'écran de départ demande le type de sortie, le nom de l'aventure et les amis alertés, et propose « Ajouter un ami » et « Partir à plusieurs ». Le nom est facultatif : sans nom, l'aventure s'appelle d'après son type et sa date, « Balade du 17 décembre », modifiable ensuite ([D-15](07-decisions.md#d-15), [D-28](07-decisions.md#d-28)). Il demande aussi le délai sans point au bout duquel les amis lisent « Pas de réseau » et sont prévenus ([RG-SOR-06](#rg-sor-06), [RG-VEI-04](#rg-vei-04)) : un menu déroulant de 15 minutes à 12 heures, de quart d'heure en quart d'heure ([D-39](07-decisions.md#d-39)), qui propose le délai de la sortie précédente, 1 heure à la première sortie ([D-38](07-decisions.md#d-38)).
- <a id="rg-sor-03"></a>**RG-SOR-03** — Pendant la sortie, un point précis part toutes les 5 minutes, quel que soit le type (NL-RG-NAV-05). Aucune zone floue ne l'arrondit ([D-08](07-decisions.md#d-08)).
- <a id="rg-sor-04"></a>**RG-SOR-04** — L'écran de la sortie en cours montre l'heure du dernier point envoyé, la durée et la distance, puis « Tout va bien », « Envoyer position » et « Carte » ([RG-SOR-15](#rg-sor-15)), les moments (« Note », « Photo », « Voix »), « Logbook », « Envoyer le lien », « Réglages », « SOS » et « Je suis rentré » ([D-15](07-decisions.md#d-15) ; « Vitesse et cap » retiré par [D-45](07-decisions.md#d-45), « Carte » ajoutée par [D-48](07-decisions.md#d-48)). La distance est affichée en kilomètres, comme dans les statistiques ([RG-BOK-03](#rg-bok-03), [D-61](07-decisions.md#d-61)).
- <a id="rg-sor-05"></a>**RG-SOR-05** — « Tout va bien » s'envoie en un geste, sans confirmation, avec l'heure et le point. Il s'inscrit dans le logbook. Il part par SMS si le voyageur a activé ce message ([RG-PRM-01](#rg-prm-01)). Chaque ami qui suit l'aventure reçoit une notification, qu'il peut couper dans ses « Paramètres » ([D-04](07-decisions.md#d-04), [D-29](07-decisions.md#d-29)).
- <a id="rg-sor-06"></a>**RG-SOR-06** — Les amis lisent deux phrases, chacune avec son heure : d'abord le dernier « Tout va bien » de la sortie, s'il y en a eu un, puis le signe de vie du téléphone. Passé la durée que le voyageur règle dans « Paramètres » ([RG-PRM-01](#rg-prm-01)), 2 heures par défaut, le « Tout va bien » passe sous le signe de vie ([D-41](07-decisions.md#d-41)). Un SOS passe avant tout. « En pause » s'affiche quand les points restent au même endroit depuis 30 minutes, « Pas de réseau » quand aucun point n'est arrivé depuis le délai choisi au départ ([RG-SOR-02](#rg-sor-02)) ; le voyageur règle le délai de « En pause » dans « Paramètres » ([RG-PRM-01](#rg-prm-01)) ([D-04](07-decisions.md#d-04), [D-34](07-decisions.md#d-34), [D-38](07-decisions.md#d-38)). Sous « Pas de réseau », une ligne dit si la zone du dernier point est couverte par l'opérateur du voyageur (NL-RG-PRM-10) d'après les cartes de l'Arcep : « Zone couverte par <opérateur> d'après l'Arcep » pour une très bonne ou une bonne couverture Internet, « Zone peu couverte par <opérateur> d'après l'Arcep » pour une couverture limitée ou absente ; pas de ligne hors des cartes ([D-36](07-decisions.md#d-36)).

| Situation | Phrase |
|-----------|--------|
| Le voyageur a touché « Tout va bien » | « Tout va bien », « Envoyé par <voyageur> il y a 20 min, à 15:12 » |
| Les points reçus avancent | « En mouvement, il y a 5 min » |
| Les points reçus restent au même endroit depuis le délai réglé | « En pause depuis 40 min » |
| Aucun point reçu depuis le délai réglé | « Pas de réseau depuis 1 h », avec le dernier point connu |
| SOS envoyé | « SOS », avec la position et l'heure |

- <a id="rg-sor-07"></a>**RG-SOR-07** — Un moment (note, photo, message vocal) part seulement quand le voyageur le partage, à son point précis. Une photo ou un message vocal suit les limites de NL-RG-JRN-04 et NL-RG-JRN-08 ([D-02](07-decisions.md#d-02)).
- <a id="rg-sor-08"></a>**RG-SOR-08** — « Je suis rentré » termine la sortie après une confirmation, envoie l'arrivée aux amis alertés et ouvre la page de l'aventure dans le book. Sans réseau, l'arrivée est gardée avec son heure réelle et envoyée au retour du réseau (NL-RG-NAV-14) ([D-15](07-decisions.md#d-15)).
- <a id="rg-sor-09"></a>**RG-SOR-09** — Rappel d'arrêt : l'application propose d'arrêter quand le téléphone ne s'est pas éloigné de plus de 20 mètres pendant 2 heures, ou quand il est revenu à moins de 200 mètres du départ depuis 20 minutes. La notification va au voyageur seul, et revient toutes les 2 heures. L'application n'arrête jamais la sortie elle-même. Le rappel se désactive dans « Paramètres » ([D-03](07-decisions.md#d-03), [D-27](07-decisions.md#d-27)).
- <a id="rg-sor-10"></a>**RG-SOR-10** — À l'arrêt, après un oubli, l'application propose l'heure réelle de retour. Le voyageur la confirme ou la corrige ; la durée et le tracé s'arrêtent à cette heure, et le logbook dit « Corrigée : arrêt oublié jusqu'à <heure> », événement ajouté au serveur ([D-03](07-decisions.md#d-03), [D-63](07-decisions.md#d-63)).
- <a id="rg-sor-11"></a>**RG-SOR-11** — « Réglages » change, pour cette sortie seulement, le nom de l'aventure, les amis alertés et le lien (champ `lienPublic` de la sortie, [D-63](07-decisions.md#d-63)) ([D-14](07-decisions.md#d-14)).
- <a id="rg-sor-12"></a>**RG-SOR-12** — Un téléphone a au plus une sortie en cours dans Roadlink. Une navigation NautiLink peut être en cours en même temps ([D-21](07-decisions.md#d-21)).
- <a id="rg-sor-13"></a>**RG-SOR-13** — Après une fermeture forcée ou un redémarrage du téléphone, la sortie reste en cours et les points reprennent à la réouverture de l'application (NL-RG-NAV-12).
- <a id="rg-sor-14"></a>**RG-SOR-14** — ~~L'application ne prévient jamais un proche à la place du voyageur : ni alerte de retard, ni alerte d'immobilité.~~ Remplacée par la veille, [RG-VEI-01](#rg-vei-01) à [RG-VEI-06](#rg-vei-06) ([D-30](07-decisions.md#d-30)).
- <a id="rg-sor-15"></a>**RG-SOR-15** — Sur l'écran de la sortie en cours, « Carte », à côté d'« Envoyer position », ouvre une carte plein écran (fond OpenStreetMap, avec sa mention, [RG-CAR-01](#rg-car-01)). Un point bleu marque la position actuelle, lue en direct sur le GPS du téléphone, sans rien envoyer ; la carte ne se recentre pas d'elle-même : « Recentrer », au-dessus de + et −, la ramène sur le point (NL-D-442) ; un trait bleu foncé trace le trajet déjà fait, d'après le journal des positions du GPS de la sortie : toutes les mesures reçues pendant la sortie, écran ouvert ou non, gardées sur le téléphone, jamais envoyées, relues après un redémarrage et remises à zéro quand une autre sortie commence (NL-RG-NAV-67, NL-RG-NAV-68, NL-D-443, NL-D-444, [D-76](07-decisions.md#d-76)). Les mesures du GPS se font toutes les 5 secondes quand « Vitesse et cap » ou « Carte » est ouvert, toutes les 5 minutes sur les autres écrans ; l'envoi des positions au serveur ne change pas (NL-RG-NAV-70, NL-D-447) ; nord en haut. Un grand trait rouge part du point dans la direction suivie et sort de l'écran à tout zoom ; à l'arrêt, pas de trait. Zoom par pincement, double toucher, boutons + et −. Sans position, l'écran dit « En attente de la position… ». « Retour », en bas à droite, ferme la carte. Comme NL-RG-NAV-65, sans balisage marin ([D-48](07-decisions.md#d-48)).
- <a id="rg-sor-16"></a>**RG-SOR-16** — Le bloc chronomètre montre le vent en km/h, la température à 2 m et la pluie de l'heure, relevés par le serveur à chaque position avec le même modèle (Météo-France, AROME puis ARPEGE) pour les sorties de Roadlink ([D-64](07-decisions.md#d-64), [D-52](07-decisions.md#d-52)).

### 3.1 Veille

- <a id="rg-vei-01"></a>**RG-VEI-01** — Pendant une sortie, l'application veille sur le voyageur : s'il ne peut plus presser le SOS, tous ses amis sont prévenus. La veille est activée d'office à chaque sortie et se coupe dans « Paramètres » ([D-30](07-decisions.md#d-30)).
- <a id="rg-vei-02"></a>**RG-VEI-02** — Quand le téléphone ne bouge plus, il sonne et demande au voyageur « Tout va bien ? ». Répondre suffit : personne n'est prévenu. La question vient après 1 heure à moins de 50 mètres ; elle sonne et vibre toutes les 2 minutes et laisse 10 minutes pour répondre, avec trois boutons : « Tout va bien », « Je suis rentré », « SOS ». Elle revient après chaque nouvelle heure sans bouger. À moins de 200 mètres du départ, aucune question : seul le rappel d'arrêt s'applique ([RG-SOR-09](#rg-sor-09)) ([D-30](07-decisions.md#d-30), [D-31](07-decisions.md#d-31)). C'est une notification normale : téléphone en silencieux, elle ne sonne pas, ce que l'écran de départ dit au voyageur ([D-50](07-decisions.md#d-50)).
- <a id="rg-vei-03"></a>**RG-VEI-03** — Sans réponse, tous les amis sont prévenus par tous les moyens connus, cochés au départ ou non, comme pour un SOS (NL-RG-SOS-05, NL-RG-SOS-06) ([D-30](07-decisions.md#d-30)).
- <a id="rg-vei-04"></a>**RG-VEI-04** — Quand le serveur ne reçoit aucun point pendant le délai choisi au départ ([RG-SOR-02](#rg-sor-02), 1 heure à la première sortie), il prévient tous les amis, une seule fois jusqu'au point suivant, comme dans NautiLink (NL-RG-NOT-09). Cela couvre un téléphone éteint, cassé ou sans réseau ([D-30](07-decisions.md#d-30), [D-38](07-decisions.md#d-38)).
- <a id="rg-vei-05"></a>**RG-VEI-05** — Ces messages ne s'appellent pas « SOS ». Ils disent ce que l'on sait : « <voyageur> ne répond pas depuis <heure> » ou « Aucune position de <voyageur> depuis <heure> », avec le dernier point connu, puis la conduite à tenir de [RG-SOS-03](#rg-sos-03). Le second ajoute que c'est fréquent dans une zone sans réseau ([D-30](07-decisions.md#d-30)). Le second porte ensuite le paragraphe « Réseau mobile » de NautiLink (NL-RG-NOT-11), avec les mots de Roadlink ([D-36](07-decisions.md#d-36)).
- <a id="rg-vei-06"></a>**RG-VEI-06** — Dès que le voyageur répond, qu'un point arrive (même d'un téléphone immobile) ou que la sortie se termine, ceux qui ont été prévenus, et eux seuls, reçoivent la fin de l'alerte (NL-RG-NOT-09) ([D-30](07-decisions.md#d-30), [D-62](07-decisions.md#d-62)).

## 4. Vitesse et cap

- <a id="rg-vit-01"></a>**RG-VIT-01** — Plus de bouton « Vitesse et cap » sur la sortie en cours ([D-45](07-decisions.md#d-45)) : l'écran n'est plus proposé, et les règles [RG-VIT-02](#rg-vit-02) à [RG-VIT-08](#rg-vit-08) attendent qu'il revienne. Quand il revenait, il reprenait l'écran de NautiLink dans sa version du 2026-12-17 (NL-RG-NAV-44, NL-D-368). Il n'envoie rien et n'écrit rien dans le logbook ([D-12](07-decisions.md#d-12)).
- <a id="rg-vit-02"></a>**RG-VIT-02** — La vitesse est en haut, la boussole en bas. Toucher l'une des deux l'affiche en pleine page ; toucher de nouveau revient aux deux ([D-12](07-decisions.md#d-12)).
- <a id="rg-vit-03"></a>**RG-VIT-03** — Vitesse : un grand chiffre avec une décimale, devant sa courbe depuis l'ouverture de l'écran, sur deux heures au plus. Au bord de la courbe, la barre « GPS » montre la vitesse mesurée à l'instant ; la barre « Vitesse », deux fois plus longue, la vitesse lissée ([D-12](07-decisions.md#d-12)).
- <a id="rg-vit-04"></a>**RG-VIT-04** — Cap : en degrés sur trois chiffres, au centre d'une boussole, le nord en haut. En mouvement, c'est la direction suivie, d'après le GPS. À l'arrêt, sous 1 km/h environ, c'est la direction du téléphone, d'après sa boussole. L'écran dit laquelle des deux est affichée ([D-13](07-decisions.md#d-13)).
- <a id="rg-vit-05"></a>**RG-VIT-05** — En pleine page seulement, la courbe de cap des 10 dernières minutes passe derrière la boussole ([D-12](07-decisions.md#d-12)).
- <a id="rg-vit-06"></a>**RG-VIT-06** — Un bouton passe de « Réactif » à « Stable », puis à « Mixte », qui montre les deux. Le filtre est réglé pour la marche, le vélo et la moto, pas pour un voilier ([D-12](07-decisions.md#d-12)).
- <a id="rg-vit-07"></a>**RG-VIT-07** — Unité de vitesse : km/h par défaut, ou m/s, mph, nœuds. Elle se choisit dans « Paramètres » et reste sur le téléphone ([D-12](07-decisions.md#d-12)).
- <a id="rg-vit-08"></a>**RG-VIT-08** — Le mode nuit est rouge sur fond noir, en écriture fine. L'écran reste allumé tant qu'il est ouvert ([D-12](07-decisions.md#d-12)).

## 5. Logbook

- <a id="rg-log-01"></a>**RG-LOG-01** — Chaque ligne du logbook porte son heure et son lieu, dans l'ordre de l'heure du téléphone (NL-RG-JRN-03) ([D-07](07-decisions.md#d-07)).

| Ligne | Écrite par | Modifiable ensuite |
|-------|------------|--------------------|
| Départ, arrivée | L'application | L'heure d'arrivée seulement ([RG-SOR-10](#rg-sor-10)) |
| Point, pause, lieu traversé | L'application | Non |
| « Tout va bien » | Le voyageur | Non |
| Note, photo, message vocal | Le voyageur | Oui |
| SOS | Le voyageur | Non |

- <a id="rg-log-02"></a>**RG-LOG-02** — Les amis et ceux qui ont le lien voient tout le logbook. Aucune ligne n'est privée ([D-11](07-decisions.md#d-11)).
- <a id="rg-log-03"></a>**RG-LOG-03** — Sans réseau, le logbook s'écrit sur le téléphone, puis part dès que le réseau revient (NL-RG-COM-05).
- <a id="rg-log-04"></a>**RG-LOG-04** — Après la sortie, le voyageur complète, corrige ou retire ses notes, ses photos et ses messages vocaux (NL-RG-JRN-05, NL-RG-JRN-06).

## 6. Book

- <a id="rg-bok-01"></a>**RG-BOK-01** — Le book réunit toutes les aventures terminées du compte. Chaque aventure a une page : la carte, puis les chiffres, puis le logbook ([D-07](07-decisions.md#d-07)).
- <a id="rg-bok-02"></a>**RG-BOK-02** — La carte générale montre tous les tracés du compte sur une seule carte, demandés au serveur en une seule requête (tracés simplifiés des sorties terminées) ([D-02](07-decisions.md#d-02), [D-65](07-decisions.md#d-65)).
- <a id="rg-bok-03"></a>**RG-BOK-03** — Les statistiques donnent le nombre d'aventures, les kilomètres, le dénivelé et la durée, par année et par type de sortie ([D-02](07-decisions.md#d-02)).
- <a id="rg-bok-04"></a>**RG-BOK-04** — Dénivelé : somme des montées. Altitude du terrain donnée par un service d'altitude mondial gratuit, appelé par le serveur à la fin de la sortie ; essayé sur trois sorties au dénivelé connu avant d'être figé, l'IGN en France si l'écart est trop grand ([D-53](07-decisions.md#d-53), [D-67](07-decisions.md#d-67)).
- <a id="rg-bok-05"></a>**RG-BOK-05** — Une aventure terminée se supprime par la corbeille, restaurable pendant 30 jours (NL-RG-NAV-20).

## 7. Partage

- <a id="rg-par-01"></a>**RG-PAR-01** — Le partage est celui de NautiLink (NL-RG-PAR-01 à NL-RG-PAR-15) : une seule liste d'amis, sans rôle à choisir ; invitation par e-mail ou par SMS, valable un mois ; accès à toutes les aventures ou à une seule, retiré à tout moment avec effet immédiat ([D-10](07-decisions.md#d-10)).
- <a id="rg-par-02"></a>**RG-PAR-02** — Seuls les amis et ceux qui ont le lien de l'aventure voient la position. Il n'existe ni liste, ni recherche, ni carte publique des aventures ([D-10](07-decisions.md#d-10)).
- <a id="rg-par-03"></a>**RG-PAR-03** — Il n'y a pas de sortie privée : toute sortie est visible des amis qui suivent toutes les aventures du voyageur ([D-11](07-decisions.md#d-11)).
- <a id="rg-par-04"></a>**RG-PAR-04** — Lien de l'aventure : adresse secrète, absente des moteurs de recherche, qui montre la carte, le logbook et les SOS en lecture seule, sans compte et sans la liste des amis. Il vaut pendant la sortie et jusqu'à trois mois après. Le voyageur le copie, le remplace (l'ancien est coupé) ou le désactive (NL-RG-PAR-15) ([D-10](07-decisions.md#d-10)).
- <a id="rg-par-05"></a>**RG-PAR-05** — Au départ, chaque ami a deux cases, « E-mail » et « SMS », cochées par défaut : elles décident qui reçoit le départ et l'arrivée. Un ami décoché garde l'accès à l'aventure. Le SOS part toujours à tous ([D-10](07-decisions.md#d-10)).
- <a id="rg-par-06"></a>**RG-PAR-06** — Au moment d'envoyer le lien, l'application rappelle que celui qui le reçoit peut le transmettre ([D-10](07-decisions.md#d-10)).

## 8. Aventure à plusieurs

- <a id="rg-grp-01"></a>**RG-GRP-01** — Des utilisateurs qui ont chacun leur compte rejoignent une même aventure. Elle forme un seul logbook et une seule page, commune à leurs books ([D-17](07-decisions.md#d-17)).
- <a id="rg-grp-02"></a>**RG-GRP-02** — Chaque ligne du logbook porte le prénom de son auteur. Chacun modifie ou retire seulement ce qu'il a écrit ([D-17](07-decisions.md#d-17)).
- <a id="rg-grp-03"></a>**RG-GRP-03** — Le créateur de l'aventure invite les participants et la termine pour tous ; chacun peut la quitter avant. La carte montre un tracé par participant. Les amis de chaque participant voient toute l'aventure. Quand un participant supprime son compte, ses lignes et son tracé sont retirés ([D-33](07-decisions.md#d-33)).

## 9. SOS

- <a id="rg-sos-01"></a>**RG-SOS-01** — Le bouton rouge « SOS - Problème » est sur l'écran de départ et sur la sortie en cours ; sa confirmation demande « Envoyer un SOS - Problème ? » ([D-43](07-decisions.md#d-43)). Il est toujours disponible, avec ou sans abonnement, et ne se désactive jamais, ni à l'envoi ni à la réception (NL-RG-SOS-03, NL-RG-SOS-14) ([D-18](07-decisions.md#d-18)).
- <a id="rg-sos-02"></a>**RG-SOS-02** — L'appui ouvre une confirmation, avec un champ facultatif « Que se passe-t-il ? ». L'alerte part à la confirmation, à tous les amis et par tous les moyens connus (NL-RG-SOS-05, NL-RG-SOS-06) ([D-18](07-decisions.md#d-18)).
- <a id="rg-sos-03"></a>**RG-SOS-03** — Le message donne le nom et le téléphone du voyageur, le type de sortie, ce qui se passe, la position avec son heure et un lien vers une carte. Puis la conduite à tenir : appeler le voyageur, et sans réponse prévenir les secours au 112, en donnant cette position. Aucune mention de la VHF, du CROSS ni du Mayday ([D-18](07-decisions.md#d-18)).
- <a id="rg-sos-04"></a>**RG-SOS-04** — Après l'envoi, l'écran « Que faire maintenant » rappelle au voyageur que son SOS ne remplace pas les secours, et propose d'appeler le 112, ou en France d'écrire au 114 par SMS pour qui ne peut pas téléphoner. L'écran reprend les consignes de la page [Ma Sécurité « Famille et aides aux victimes »](https://www.masecurite.interieur.gouv.fr/fr/fiches-pratiques/famille-et-aides-aux-victimes) et y renvoie ; la conduite à tenir envoyée aux amis ([RG-SOS-03](#rg-sos-03)) y renvoie aussi ([D-42](07-decisions.md#d-42)). Texte : [textes/conduite-apres-sos.md](textes/conduite-apres-sos.md) ([D-18](07-decisions.md#d-18), [D-49](07-decisions.md#d-49)). Quand l'opérateur du voyageur (NL-RG-PRM-10) n'a pas de couverture pour les appels au point du SOS d'après l'Arcep, l'écran ajoute : « Le 112 passe par le réseau de tous les opérateurs. » ([D-36](07-decisions.md#d-36)).
- <a id="rg-sos-05"></a>**RG-SOS-05** — Un message « SOS » part seulement quand le voyageur le confirme. S'il ne peut plus le faire, la veille prévient ses amis ([RG-VEI-01](#rg-vei-01)) ([D-03](07-decisions.md#d-03), [D-30](07-decisions.md#d-30)).

## 10. Paramètres

- <a id="rg-prm-01"></a>**RG-PRM-01** — « Paramètres » réunit les réglages ci-dessous, chacun à un seul endroit. Les réglages du compte sont gardés par le serveur (champs facultatifs de `Parametres`, `toutVaBien` dans `smsParType`) et les mêmes sur tous les appareils ([D-14](07-decisions.md#d-14), [D-66](07-decisions.md#d-66)). « En pause » : 15, 30, 45, 60 ou 120 min ; « Tout va bien » en tête : 1, 2, 4, 8 ou 12 h.

| Rubrique | Réglages | Par défaut |
|----------|----------|------------|
| Mon compte | Nom, téléphone, offre et abonnement | Version gratuite |
| Mes sorties | Mes amis ; un lien pour chaque nouvelle aventure ; rappel d'arrêt ; prévenir mes amis si je ne réponds plus ; délai de « En pause » vu par mes amis ; durée du « Tout va bien » en tête | Lien, rappel et veille activés ; « En pause » après 30 min ; « Tout va bien » en tête 2 h |
| Mes types de sortie | Retirer un type ajouté | Les quatre types toujours proposés |
| Vitesse et cap | Unité de vitesse (sur le téléphone) | km/h |
| Cartes | Taille du cache des cartes (sur le téléphone, [RG-CAR-06](#rg-car-06)) | 500 Mo |
| SMS à mes amis | Interrupteur général ; départ, arrivée, « Tout va bien », notes, photos, messages vocaux | Départ et arrivée activés, le reste désactivé |
| Quand je suis un ami | Notifications de départ, d'arrivée, de photo et de « Tout va bien » ; e-mail ; SMS | Tout activé |
| Langue | Français, anglais, espagnol, italien, allemand | Celle du téléphone, sinon l'anglais |
| Compte | « Me déconnecter », « Supprimer mon compte » | Aucun |

- <a id="rg-prm-02"></a>**RG-PRM-02** — Un réglage commun aux deux applications (nom, téléphone, langue, SMS, notifications) vaut aussi dans NautiLink : le changer dans l'une le change dans l'autre ([D-22](07-decisions.md#d-22)).

## 11. Cartes

- <a id="rg-car-01"></a>**RG-CAR-01** — Toutes les cartes utilisent OpenStreetMap, avec la mention « © les contributeurs d'OpenStreetMap » toujours visible. Pas de balisage marin ([D-16](07-decisions.md#d-16)).
- <a id="rg-car-02"></a>**RG-CAR-02** — Pas de carte hors ligne téléchargée ni de serveur de cartes : l'application garde en cache les tuiles déjà vues et précharge celles autour de la position au démarrage ([RG-CAR-06](#rg-car-06)), sans limite de temps ([D-72](07-decisions.md#d-72), [D-76](07-decisions.md#d-76), [RG-CAR-06](#rg-car-06)). Sans réseau, le tracé s'affiche sur un fond uni ([D-16](07-decisions.md#d-16), [étude](etudes/cartes.md)). La couverture du réseau gardée autour du départ (NL-RG-NAV-58) s'affiche sur ce fond uni ([D-36](07-decisions.md#d-36)).
- <a id="rg-car-03"></a>**RG-CAR-03** — Le menu ⋮ de l'accueil porte « Couverture réseau », avant « Assistance » : il ouvre dans le navigateur Internet la carte publique de couverture du réseau mobile de l'Application web (NL-RG-NAV-64) ([D-46](07-decisions.md#d-46)).
- <a id="rg-car-04"></a>**RG-CAR-04** — En France, le plan IGN est proposé comme second fond de carte (couches libres sans clé, Licence ouverte), avec la mention « © IGN » toujours visible ; hors de France, l'application repasse seule sur OpenStreetMap. Conditions d'usage à revérifier en ligne avant la mise en service ([D-71](07-decisions.md#d-71)).
- <a id="rg-car-05"></a>**RG-CAR-05** — Dans l'application, les tuiles du fond OpenStreetMap sont demandées au serveur commun (relais de tuiles de NautiLink : `/dalles/osm/{z}/{x}/{y}.png`, NL-D-446), jamais directement à OpenStreetMap, sauf en secours : quand le serveur refuse une tuile (503, plafond de NL-D-424) ou ne répond pas, l'application la télécharge chez OpenStreetMap en s'identifiant comme Roadlink, la garde dans son cache et ne l'envoie jamais au serveur (NL-D-450). Le relais ne sert que le fond OpenStreetMap : pas de balisage marin ([RG-CAR-01](#rg-car-01)). Les plafonds du relais ne sont pas modifiés par Roadlink ([Q-88](06-questions-ouvertes.md#q-88), [Q-89](06-questions-ouvertes.md#q-89)) ([D-74](07-decisions.md#d-74)).
- <a id="rg-car-06"></a>**RG-CAR-06** — Les tuiles vues sont gardées sur le téléphone sans limite de temps (une tuile de plus de 30 jours est redemandée quand le réseau est là, et reste affichée sans réseau) ; les moins récemment écrites sortent quand la taille choisie est dépassée. « Paramètres » propose cette taille (100, 250, 500, 1 000 ou 2 000 Mo, 500 par défaut), appliquée au démarrage suivant ; rien sur le Web, où le navigateur garde les tuiles. Pas de téléchargement de région ([D-72](07-decisions.md#d-72)) ; au démarrage de l'application, en arrière-plan et sans gêner l'utilisateur, les tuiles à 9,26 km (équivalent de 5 milles de NautiLink) autour de la position actuelle (sinon la dernière connue), au zoom le plus précis (14) seulement, sont téléchargées par le serveur commun si elles manquent ou redemandées si elles ont plus de 30 jours ; sans position, rien n'est préchargé ([D-76](07-decisions.md#d-76), NL-RG-PRM-13, NL-D-445, NL-D-446).
- <a id="rg-car-07"></a>**RG-CAR-07** — Petite carte d'une sortie ([D-76](07-decisions.md#d-76), NL-RG-NAV-66, NL-D-422) : dans le détail d'une sortie, le suivi d'un ami et le récapitulatif, la carte ne porte ni bouton (« Couverture ») ni légende, seulement le tracé et la mention du fond ([RG-CAR-01](#rg-car-01)). Un toucher l'ouvre en plein écran, où le bouton et la légende restent, avec « Retour » en bas à droite. Pas de balisage marin ni de milles : distances en kilomètres.

## 12. Offre et abonnement

- <a id="rg-eco-01"></a>**RG-ECO-01** — Le modèle économique est celui de NautiLink (NL-RG-ECO-13 à NL-RG-ECO-15, NL-D-367) : partir est gratuit, sans limite de temps ; seuls les photos, les messages vocaux et les SMS envoyés par le serveur sont limités sans abonnement ([D-05](07-decisions.md#d-05)).
- <a id="rg-eco-02"></a>**RG-ECO-02** — Un seul abonnement vaut pour les deux applications : 15 € payés une fois, pour 10 ans. Un abonné NautiLink l'est d'office dans Roadlink, et inversement ([D-24](07-decisions.md#d-24)). Chaque application vend le même produit par l'achat intégré de son store ; le serveur vérifie l'achat et le rattache au compte ([D-51](07-decisions.md#d-51)).
- <a id="rg-eco-03"></a>**RG-ECO-03** — L'écran « Offre et abonnement » dit que l'abonnement vaut aussi dans NautiLink, avant l'achat, et n'en propose pas un second à un abonné ([D-24](07-decisions.md#d-24)).

## 13. Page de suivi

- <a id="rg-web-01"></a>**RG-WEB-01** — Les amis et ceux qui ont le lien ouvrent l'aventure dans un navigateur Internet, sans installer l'application : les phrases de [RG-SOR-06](#rg-sor-06), la carte, les moments et le logbook, en lecture seule ([D-10](07-decisions.md#d-10)).
- <a id="rg-web-02"></a>**RG-WEB-02** — La page porte le nom, les couleurs et les textes de Roadlink, même si elle vient du serveur commun ([RG-APP-04](#rg-app-04)). En attendant le domaine de Roadlink ([D-55](07-decisions.md#d-55)), elle est à l'adresse du serveur de NautiLink ([D-32](07-decisions.md#d-32)).
- <a id="rg-web-03"></a>**RG-WEB-03** — La page explique qu'un point arrive toutes les 5 minutes et que, sans réseau, les points arrivent plus tard, tous ensemble ([D-04](07-decisions.md#d-04)).
- <a id="rg-web-04"></a>**RG-WEB-04** — Pas de départ d'une sortie depuis l'Application web, contrairement à NautiLink (NL-RG-WEB-01) ([D-57](07-decisions.md#d-57)).
