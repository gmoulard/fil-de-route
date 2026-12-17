# Étude : une API commune avec NautiLink

Faite le 2026-12-17 en lisant le code du serveur de NautiLink (version 0.2.114, API 0.2.38), pour [D-21](../07-decisions.md#d-21) à [D-24](../07-decisions.md#d-24).

## 1. Conclusion

L'essentiel de ce qu'il faut à Fil de Route existe déjà et s'utilise sans rien changer. Le reste demande onze ajouts, tous compatibles avec les applications NautiLink installées.

L'ajout central est un seul champ, **l'application**, porté par le bateau et par la navigation. Sans ce champ, une requête est une requête de NautiLink.

## 2. Ce qui sert tel quel

| Besoin | Opérations |
|--------|------------|
| Comptes, sessions, compte par défaut, Google, Apple | `/v1/comptes…`, `/v1/sessions…`, `/v1/compte…` ; le serveur accepte déjà plusieurs identifiants Google et Apple |
| Amis, invitations, accès | `/v1/contacts…`, `/v1/invitations…`, `/v1/acces…` |
| Départ, fin, points, notes, photos, messages vocaux | `PUT /v1/navigations/{id}`, `…/fin`, `…/evenements/{id}`, `/v1/fichiers/{id}` |
| Envoi différé | `POST /v1/synchronisation` |
| SOS et son historique | `PUT /v1/alertes-sos/{id}`, `GET /v1/alertes-sos` |
| Lien de l'aventure | champ du lien public de la navigation, page `/public/<jeton>` |
| Paramètres, langue | `/v1/parametres`, `PATCH /v1/compte` |
| Abonnement | `/v1/quota`, `/v1/abonnement/…` |
| Corbeille, export | `/v1/corbeille`, `…/pdf`, `…/trace.gpx` |

## 3. Ce qu'il faut ajouter

| N° | Constat dans le code | Ajout proposé | Action |
|----|----------------------|---------------|--------|
| A1 | Rien ne dit quelle application appelle. | Champ facultatif `application` (`nautilink` par défaut, `fil_de_route`) sur le bateau, la navigation et l'appareil, et filtre `application` sur les listes | TODO-4.1 |
| A2 | Une navigation et un SOS exigent un bateau ; son type est `voilier` ou `moteur` (`bateaux.go`). | Un type de sortie est un bateau d'application `fil_de_route`, sans fiche. On garde ainsi le départ, le SOS, la numérotation et la file d'attente tels quels. Supprimer un bateau supprime ses navigations : un type se retire donc par un champ « masqué », jamais par une suppression. | TODO-4.2 |
| A3 | Les types d'événements sont une liste fermée. | Événement `tout_va_bien`, avec position et heure | TODO-4.3 |
| A4 | L'alerte de retard vise toutes les navigations en cours (`retard.go`) et s'intitule « PAN PAN PAN », avec les mots de la mer. | Gardée pour `fil_de_route` ([RG-VEI-04](../02-regles-metier.md#rg-vei-04)), avec un texte à terre ([RG-VEI-05](../02-regles-metier.md#rg-vei-05)) ; aucune quand le voyageur a coupé la veille | TODO-4.4 |
| A5 | Le message de SOS parle du bateau, de la VHF et du CROSS. | Texte de SOS à terre ([RG-SOS-03](../02-regles-metier.md#rg-sos-03)) | TODO-4.4 |
| A6 | Le serveur relève la météo en mer au départ et l'envoie aux amis. | Rien pour `fil_de_route` | TODO-4.4 |
| A7 | Le nom NautiLink, ses couleurs et ses mots sont écrits dans une cinquantaine de fichiers, en cinq langues. | Une « marque » par application : nom, couleurs, logo, adresse, expéditeur, vocabulaire, pour les e-mails, les notifications, les SMS et les pages Web | TODO-4.5 |
| A8 | Un seul paquet Android, un seul identifiant iPhone et un seul produit payant sont réglés. | Réglages par application ; l'achat reste rattaché au compte, donc commun | TODO-4.6 |
| A9 | Aucune altitude n'est enregistrée. | Champ facultatif `altitude` de la position, dénivelé calculé ([Q-07](../06-questions-ouvertes.md#q-07)) | TODO-4.7 |
| A10 | « Rejoindre » ne marche qu'entre les téléphones d'un même compte. | Participants de comptes différents, auteur de chaque événement ([RG-GRP-03](../02-regles-metier.md#rg-grp-03)) | TODO-4.8 |
| A11 | Aucune alerte ne part du téléphone sans être un SOS. | Alerte « ne répond pas » envoyée par le téléphone, avec sa fin ; réglage de la veille ; notification « Tout va bien » que l'ami peut couper ([RG-VEI-03](../02-regles-metier.md#rg-vei-03), [RG-SOR-05](../02-regles-metier.md#rg-sor-05)) | TODO-4.9 |

## 4. Ce qu'un ami voit

Un accès « toutes les navigations » du serveur couvre toutes celles du compte, quelle que soit l'application : c'est ce que demande [D-23](../07-decisions.md#d-23), sans rien ajouter. Chaque application affiche seulement les siennes ([RG-APP-08](../02-regles-metier.md#rg-app-08)).

Les applications NautiLink déjà installées ne connaissent pas les sorties à terre. Sans précaution, elles les afficheraient comme des navigations d'un bateau nommé « Balade ». C'est pourquoi une liste demandée sans le filtre `application` ne doit rendre que les navigations de NautiLink.

## 5. Risques

- **Panne commune** : une panne du serveur touche les deux applications.
- **Mise en production** : la branche `main` du dépôt NautiLink met le serveur de production à jour toute seule. D'où la branche à part et l'accord demandé ([D-25](../07-decisions.md#d-25)).
- **Retour en arrière** : une colonne ajoutée à la base ne gêne pas une version plus ancienne du serveur ; aucune colonne existante n'est changée ni retirée.
- **Charge** : des points toutes les 5 minutes pour deux applications ; à mesurer avant le lancement (TODO-8.2).
