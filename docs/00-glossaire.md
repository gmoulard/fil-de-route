# Roadlink — Glossaire

Ces termes ont le même sens dans tous les documents du dépôt. Un document qui emploie un autre mot pour la même notion doit être corrigé.

Le serveur est commun à Roadlink et à NautiLink ([RG-APP-01](02-regles-metier.md#rg-app-01)). Son API garde ses mots d'origine ; la dernière colonne donne le mot de l'API quand il est différent.

| Terme | Définition | Mot de l'API |
|-------|------------|--------------|
| **Roadlink** | Nom de l'application, appelée « Fil de Route » jusqu'au 2026-12-17 ([D-37](07-decisions.md#d-37)). Dépôt `gmoulard/roadlink`, identifiant `org.moulard.roadlink` ; seule la valeur `fil_de_route` du champ `application` de l'API garde l'ancien nom ([D-40](07-decisions.md#d-40)). | — |
| **Utilisateur** | Personne qui a un compte. Le même compte sert dans Roadlink et dans NautiLink ([RG-APP-02](02-regles-metier.md#rg-app-02)). | `utilisateur` |
| **Compte par défaut** | Compte créé d'office au premier lancement, sans e-mail ni mot de passe, jusqu'à « Protéger mon compte » (NL-RG-CPT-18). | `par-defaut` |
| **Voyageur** | Rôle d'un utilisateur pendant ses propres sorties. | `navigateur` |
| **Ami** | Personne de la liste unique du voyageur. Il suit ses aventures et reçoit ses messages et ses SOS ([RG-PAR-01](02-regles-metier.md#rg-par-01)). | `ami`, `contact` |
| **Participant** | Utilisateur qui a rejoint l'aventure d'un autre et y écrit ([RG-GRP-01](02-regles-metier.md#rg-grp-01)). À ne pas confondre avec un ami, qui regarde seulement. | à créer |
| **Sortie** | Période entre « Partir » et « Je suis rentré ». États : *en cours*, *terminée*, *dans la corbeille*. | `navigation` |
| **Aventure** | La sortie telle qu'elle est nommée, partagée et racontée. Même objet que la *sortie* : « aventure » est le mot des écrans pour le nom, le lien et le book. | `navigation` |
| **Liste des sorties** | Écran des sorties enregistrées, du voyageur et de ses amis, ouvert depuis l'accueil ([RG-APP-09](02-regles-metier.md#rg-app-09)). Remplace « Log de nav » de NautiLink ([D-47](07-decisions.md#d-47)). | `navigations` |
| **Type de sortie** | Façon de partir : balade, marche, roller, vélo, ou un type ajouté par le voyageur, par exemple moto ([RG-TYP-01](02-regles-metier.md#rg-typ-01)). | `bateau` d'application `fil_de_route` (proposition, [étude](etudes/api-commune.md)) |
| **Point** | Coordonnées GPS précises, avec l'heure de leur acquisition. Un point part toutes les 5 minutes ([RG-SOR-03](02-regles-metier.md#rg-sor-03)). | `position_automatique` |
| **« Tout va bien »** | Message envoyé d'un geste par le voyageur, avec son heure et son point ([RG-SOR-05](02-regles-metier.md#rg-sor-05)). | à créer |
| **Signe de vie** | Phrase déduite des points reçus : « En mouvement », « En pause », « Pas de réseau ». Elle décrit le téléphone, pas la personne ([RG-SOR-06](02-regles-metier.md#rg-sor-06)). | calculé |
| **Moment** | Note, photo ou message vocal partagé pendant ou après la sortie ([RG-SOR-07](02-regles-metier.md#rg-sor-07)). | `note`, `photo`, `note_vocale`, `ajout` |
| **Logbook** | Journal d'une sortie, heure par heure ([RG-LOG-01](02-regles-metier.md#rg-log-01)). | `evenements` |
| **Book** | Ensemble des aventures d'un voyageur : pages, carte générale et statistiques ([RG-BOK-01](02-regles-metier.md#rg-bok-01)). | liste des `navigations` |
| **Amis alertés** | Liste des amis au départ, avec leurs cases « E-mail » et « SMS » ([RG-PAR-05](02-regles-metier.md#rg-par-05)). | `personnesAlertees` |
| **Lien de l'aventure** | Adresse secrète qui ouvre une aventure sans compte, en lecture seule ([RG-PAR-04](02-regles-metier.md#rg-par-04)). À ne pas confondre avec un lien d'invitation. | `lienPublic` |
| **Page de suivi** | Page Web de l'aventure, ouverte par les amis et par le lien ([RG-WEB-01](02-regles-metier.md#rg-web-01)). | `/public/<jeton>` |
| **Rappel d'arrêt** | Notification au voyageur, et à lui seul, quand il semble avoir oublié d'arrêter ([RG-SOR-09](02-regles-metier.md#rg-sor-09)). | aucun |
| **Veille** | Surveillance activée d'office pendant une sortie : question « Tout va bien ? » quand le téléphone ne bouge plus, et alerte aux amis sans réponse ou sans position ([RG-VEI-01](02-regles-metier.md#rg-vei-01)). À ne pas confondre avec le *rappel d'arrêt*, qui ne prévient que le voyageur. | alerte de retard, pour l'absence de position |
| **SOS** | Alerte que le voyageur envoie lui-même à tous ses amis ([RG-SOS-01](02-regles-metier.md#rg-sos-01)). | `alerte-sos` |
| **Offre gratuite**, **Abonnement** | Les mêmes que dans NautiLink ; un seul abonnement vaut pour les deux applications ([RG-ECO-01](02-regles-metier.md#rg-eco-01)). | `abonnement` |
| **Serveur commun** | Serveur de NautiLink (dossier `server/` de son dépôt), utilisé par les deux applications. | |
| **Couverture** | Possibilité pour le téléphone de capter le réseau mobile de son opérateur à un endroit, selon les cartes théoriques de l'Arcep : très bonne, bonne, limitée ou pas de couverture (NL-RG-NOT-11, [D-36](07-decisions.md#d-36), [étude](etudes/couverture-reseau.md)). | proposé : `couverture` |
| **Opérateur** | Réseau mobile du téléphone du voyageur (Orange, SFR, Bouygues Telecom, Free…), réglé par téléphone dans « Réseau de mon téléphone » (NL-RG-PRM-10, NL-D-379). | proposé : `operateur` |
| **NL-…** | Préfixe d'un identifiant du dépôt NautiLink : `NL-RG-PAR-15` est la règle de même numéro de [ses règles métier](https://github.com/gmoulard/nautilink/blob/main/docs/02-regles-metier.md), `NL-D-367` la décision de même numéro de [son journal](https://github.com/gmoulard/nautilink/blob/main/docs/07-decisions.md). | |
