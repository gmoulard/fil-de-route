# Fil de Route — Architecture

## 1. Vue d'ensemble

| Élément | Où | Technique |
|---------|----|-----------|
| Application mobile | `app/` de ce dépôt | Flutter 3.47.9, un seul code pour Android et iPhone, parti d'une copie de l'application NautiLink |
| Serveur commun | `server/` du [dépôt NautiLink](https://github.com/gmoulard/nautilink/tree/main/server) | Go, PostgreSQL |
| Page de suivi et pages Web | servies par le serveur commun, aux couleurs de Fil de Route | Go, HTML |
| Site de présentation | `site/` de ce dépôt | Page statique |

## 2. Serveur commun

- L'adresse de l'API est celle de NautiLink : `https://app.nautilink.org/nautilink/api`. Elle est fixée à la construction de l'application, pour pouvoir changer.
- Le contrat est [`docs/api/openapi.yaml`](https://github.com/gmoulard/nautilink/blob/main/docs/api/openapi.yaml) du dépôt NautiLink. Il n'est pas recopié ici.
- Ce que l'API fait déjà, ce qu'il faut y ajouter et comment : [étude de l'API commune](etudes/api-commune.md).

### Règles de modification du serveur

1. Le travail se fait dans le dépôt NautiLink, avec ses propres règles, décisions et versions.
2. Chaque ajout est compatible : nouveau champ facultatif, nouvelle valeur, nouvelle opération. Une requête sans application est une requête de NautiLink.
3. Les essais existants du serveur passent sans être modifiés ; chaque ajout a les siens, dont un qui vérifie que NautiLink n'a pas changé.
4. Le travail est sur une branche. La fusion dans `main` met la production à jour : elle demande l'accord de l'utilisateur ([D-25](07-decisions.md#d-25)).

## 3. Application mobile

L'application garde l'organisation de celle de NautiLink : base locale et file d'attente (`lib/reel/`), écrans (`lib/screens/`), textes en cinq langues (`lib/l10n/`). Les noms internes hérités de l'API (`navigation`, `bateau`) restent dans le code, pour que l'échange avec le serveur se lise sans traduction. Les textes affichés suivent le [glossaire](00-glossaire.md).

Identifiants, clés et secrets sont propres à Fil de Route et ne sont jamais écrits dans le dépôt.

## 4. Vérifications automatiques

Workflow « AppVerification » : analyse et essais de l'application à chaque envoi sur `main` qui touche `app/`. La construction de l'APK et de l'IPA, puis l'envoi aux stores, arrivent avec LOT-9.
