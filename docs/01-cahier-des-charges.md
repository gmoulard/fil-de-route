# Fil de Route — Cahier des charges

Le comportement exact est dans les [règles métier](02-regles-metier.md), qui font foi. Ce document donne le périmètre et l'organisation.

## 1. But

**Fil de Route, le road book gratuit de vos aventures.** Le voyageur part l'esprit tranquille : ses proches voient où il est et savent que tout va bien. Il partage un moment fort quand il en a envie, et chaque sortie rejoint son book ([D-02](07-decisions.md#d-02)).

Quatre principes guident tous les écrans :

- **Rassurer sans pister** : des points précis et des « Tout va bien », pour des amis choisis, dont l'accès se retire à tout moment.
- **Partager par envie** : une photo, une note ou un message vocal part quand le voyageur le décide.
- **Veiller** : si le voyageur ne répond plus, ses amis sont prévenus. Sinon, l'application n'envoie rien à sa place.
- **Garder** : le logbook note chaque étape, le book réunit toutes les aventures.

## 2. Périmètre de la première version

| Domaine | Contenu | Règles |
|---------|---------|--------|
| Partir | Type de sortie, nom, amis alertés | RG-TYP, RG-SOR |
| Rassurer | Point toutes les 5 minutes, « Tout va bien », signe de vie, rappel d'arrêt | RG-SOR |
| Partager un moment | Note, photo, message vocal | RG-SOR-07 |
| Être secouru | SOS vers tous les amis, 112 et 114 ; veille quand le voyageur ne peut plus le presser | RG-SOS, RG-VEI |
| Vitesse et cap | Écran de NautiLink, en km/h, avec la boussole à l'arrêt | RG-VIT |
| Raconter | Logbook, book, carte générale, statistiques | RG-LOG, RG-BOK |
| Partager | Amis, invitations, lien de l'aventure, page de suivi | RG-PAR, RG-WEB |
| À plusieurs | Une aventure commune entre plusieurs comptes | RG-GRP |
| Régler | Paramètres, langues, abonnement | RG-PRM, RG-ECO |

Hors périmètre : [RG-APP-07](02-regles-metier.md#rg-app-07).

## 3. Architecture

Les deux applications partagent un seul serveur ([D-21](07-decisions.md#d-21)). Détail : [08-architecture.md](08-architecture.md).

```mermaid
flowchart LR
  F[Fil de Route<br>Android, iPhone] -->|API commune| S[Serveur commun<br>dépôt NautiLink]
  N[NautiLink<br>Android, iPhone] -->|API commune| S
  S --> B[(Base PostgreSQL<br>comptes, amis, sorties,<br>navigations, abonnements)]
  S --> P[Page de suivi<br>aux couleurs de l'application]
  S --> M[E-mails, notifications,<br>SMS des abonnés]
  A[Amis] --> P
```

## 4. Écrans

Maquettes : dossier [`maquettes/`](maquettes/README.md).

| Écran | Maquette | Règles |
|-------|----------|--------|
| Accueil | `Accueil` | [RG-APP-02](02-regles-metier.md#rg-app-02) |
| Départ, première fois et fois suivantes | `Main`, `DepartSuivant` | [RG-SOR-02](02-regles-metier.md#rg-sor-02), RG-TYP |
| Sortie en cours et ses réglages | `EnCours` | [RG-SOR-04](02-regles-metier.md#rg-sor-04), [RG-SOR-11](02-regles-metier.md#rg-sor-11) |
| Vitesse et cap, pleine page, nuit | `Vitesse`, `VitessePlein`, `CapPlein`, `VitesseNuit` | RG-VIT |
| Page de suivi | `Proches` | RG-WEB |
| Logbook, page de l'aventure | `Logbook` | RG-LOG, [RG-BOK-01](02-regles-metier.md#rg-bok-01) |
| Book | `Book` | RG-BOK |
| Mes amis | `Amis` | RG-PAR |
| Paramètres | `Parametres` | [RG-PRM-01](02-regles-metier.md#rg-prm-01) |
| SOS, « Que faire maintenant », « Tout va bien ? » | à dessiner | RG-SOS, RG-VEI |
| Partir à plusieurs | à dessiner | RG-GRP |

## 5. Risques

- **Production de NautiLink** : le serveur commun sert déjà une application publiée. Chaque ajout passe par une branche, par tous les essais du serveur, et n'est mis en service qu'avec l'accord de l'utilisateur ([D-25](07-decisions.md#d-25)).
- **App Store** : Apple peut refuser une application trop proche d'une autre. Les écrans et les fonctions doivent être vraiment différents de ceux de NautiLink.
- **SMS automatiques sur Android** : [Q-09](06-questions-ouvertes.md#q-09).
- **Zones sans réseau** : les points arrivent en retard. Après 1 heure, les amis sont prévenus même si tout va bien ([RG-VEI-04](02-regles-metier.md#rg-vei-04)) : le message doit dire que c'est fréquent, pour que l'alerte reste crédible ([RG-SOR-06](02-regles-metier.md#rg-sor-06)). Couverture du réseau dans les alertes et sur les cartes : [étude](etudes/couverture-reseau.md), [Q-19](06-questions-ouvertes.md#q-19).
- **Vie privée** : les amis actuels de NautiLink verront les sorties à terre dès la première ([D-23](07-decisions.md#d-23)). L'application le dit avant la première sortie d'un compte qui a déjà des amis (à écrire avec TODO-5.4).

## 6. Évolutions futures

- Plan IGN, gratuit, comme second fond de carte en France.
- Cartes hors ligne, avec un hébergeur de cartes.
- Partir depuis le Web ([Q-12](06-questions-ouvertes.md#q-12)).
- Publicité ([Q-03](06-questions-ouvertes.md#q-03)).
