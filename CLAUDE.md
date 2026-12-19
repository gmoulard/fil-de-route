# CLAUDE.md — Roadlink

Dépôt de Roadlink : spécification fonctionnelle, application mobile (Flutter, Android et iPhone) et site de présentation. Tout est rédigé en français. La spécification fait foi sur le code. Le serveur est celui de NautiLink ([D-21](docs/07-decisions.md#d-21)) : son code et son API sont dans le dépôt `gmoulard/nautilink`.

## Où trouver quoi

| Besoin | Fichier |
|--------|---------|
| Présentation du dépôt | `README.md` (fait foi) et `README.en.md` (traduction, à modifier en même temps) |
| Sens d'un mot, mot correspondant de l'API | `docs/00-glossaire.md` |
| Périmètre, écrans, risques | `docs/01-cahier-des-charges.md` |
| Comportement exact, cas limites | `docs/02-regles-metier.md` (`RG-<DOMAINE>-<nn>`) |
| Enchaînement des écrans | `docs/03-parcours-utilisateur.md` |
| Prix, abonnement | `docs/04-modele-economique.md` |
| Couleurs, polices, ton | `docs/05-identite-marque.md` |
| Ce qui n'est pas décidé | `docs/06-questions-ouvertes.md` (`Q-nn`) |
| Pourquoi une règle est ainsi | `docs/07-decisions.md` (`D-nn`) |
| Architecture, règles de modification du serveur | `docs/08-architecture.md` |
| Versions, matrice de compatibilité | `docs/09-versions.md` |
| Scénarios de tests | `docs/tests/scenarios-fonctionnels.md` (`TS-<DOMAINE>-<nn>`) |
| Ce qu'il reste à faire, dans quel ordre | `docs/todo/TODO.md` (`TODO-x.y` ou horodaté), `docs/todo/Todo-done.md` |
| Demandes en vrac de l'utilisateur | `docs/todo/Todo-ithem-for-todo.md` |
| Textes de sécurité | `docs/textes/` |
| API commune : existant et ajouts | `docs/etudes/api-commune.md` |
| Fonds de carte | `docs/etudes/cartes.md` |
| Abonnement commun dans les stores | `docs/etudes/abonnement-commun.md` |
| Couverture du réseau mobile à terre (alertes, page de suivi, application) ; partie commune dans l'étude de NautiLink | `docs/etudes/couverture-reseau.md` |
| Maquettes des écrans | `docs/maquettes/` |
| Application mobile (Flutter 3.47.9) | `app/`, voir `app/README.md` |
| Icônes de l'application, images des stores | `outils/icones.py`, `outils/stores.py` (`docs/stores/`) |

## Ordre de priorité en cas d'écart

1. `02-regles-metier.md`
2. `07-decisions.md` (la plus récente l'emporte)
3. règles métier de NautiLink, pour les règles communes ([RG-APP-06](docs/02-regles-metier.md#rg-app-06))
4. `01-cahier-des-charges.md`, `03-parcours-utilisateur.md`, `04-modele-economique.md`
5. maquettes et `05-identite-marque.md`, pour l'apparence uniquement

Un écart entre documents est un défaut : le signaler et le corriger, ne pas choisir silencieusement.

## Règles de rédaction

- **Une information, un seul endroit.** Une règle est écrite dans `02-regles-metier.md` ; les autres documents la citent par son identifiant. Une règle commune reste dans NautiLink et se cite avec le préfixe `NL-` : `NL-RG-PAR-15`, `NL-D-367`. Le code copié de NautiLink suit la même convention ; ce qui est écrit pour Roadlink cite les règles de ce dépôt.
- **Ne rien inventer.** Un comportement non décidé va dans `06-questions-ouvertes.md`, avec une proposition marquée non validée, jamais directement dans les règles. Pour trancher, demander à l'utilisateur.
- **Identifiants stables.** `RG-…`, `Q-nn`, `D-nn`, `TODO-x.y` ne sont jamais renumérotés ni réutilisés. Règle abandonnée : la barrer avec un renvoi vers la décision.
- **Nouveaux `D-`, `Q-` et `TODO-` : horodatage, plus de numéro** (demande de l'utilisateur du 2026-12-19, comme dans NautiLink, pour ne plus avoir de conflit de numéro entre sessions et agents qui travaillent en parallèle). Forme `<jour><mois><année>-<heure:minute>-<aléa>`, par exemple (bloc ci-dessous) : jour sans zéro, mois en trois lettres anglaises minuscules, année sur deux chiffres, heure UTC, aléa de 0 à 999. Pris à la création avec `echo "$(LC_ALL=C date -u +%-d%b%y | tr A-Z a-z)-$(date -u +%H:%M)-$((RANDOM%1000))"`. Le TODO se range sous la section de son sujet. Les identifiants numérotés existants restent tels quels. `RG-<DOMAINE>-<nn>` reste numéroté par domaine. `outils/verifier-docs.py` accepte les deux formes.

  ```
  D-6may26-22:12-583
  ```
- **Ancres** : chaque identifiant porte une ancre HTML minuscule (`<a id="rg-sor-05"></a>`, `<a id="d-6may26-22:12-583"></a>`).
- **Vocabulaire** du glossaire uniquement. Nouveau terme : l'ajouter au glossaire.
- **Libellés d'interface** entre guillemets français, tels qu'affichés : « Partir », « Tout va bien ».
- Noms de fichiers : minuscules, sans accents ni espaces ; exception : les trois fichiers de `docs/todo/`.

## Feuille de route

Les actions sont groupées en lots (`LOT-n`), réalisés l'un après l'autre : une action = un commit poussé sur `main`. Lire `docs/todo/Todo-ithem-for-todo.md` avant de travailler : chaque demande devient une action du TODO, ou une question `Q-nn`, puis est retirée du fichier. Mettre le TODO à jour dans le même commit que le travail : `[~]` quand c'est fait mais pas validé, `[x]` et déplacement dans `Todo-done.md` quand les critères d'acceptation sont constatés.

## Trancher une question

Dans un même commit :

1. ajouter une ligne `D-nn` datée dans `07-decisions.md` ;
2. écrire ou modifier les règles dans `02-regles-metier.md` ;
3. mettre à jour les autres documents qui citent le sujet ;
4. supprimer la question de `06-questions-ouvertes.md` ;
5. cocher l'action correspondante du TODO et la déplacer dans `Todo-done.md`.

## Serveur commun

- Travailler dans le dépôt NautiLink, avec son `CLAUDE.md`, sur une branche. Sa branche `main` met le serveur de production à jour : ne jamais y fusionner sans l'accord de l'utilisateur ([D-25](docs/07-decisions.md#d-25)).
- N'ajouter que des éléments compatibles : une requête sans application est une requête de NautiLink ([RG-APP-05](docs/02-regles-metier.md#rg-app-05)).

## Versions

Application (`version:` de `app/pubspec.yaml`) et site (`site/VERSION`) ont chacun leur version. Changer une version : dans le même commit, une ligne dans la matrice de `docs/09-versions.md` et le tableau « Versions » des deux README.

## Vérifications avant commit

Documents : `python3 outils/verifier-docs.py` sans erreur (identifiants définis et uniques, liens et ancres valables).

Application (`app/`) : `flutter analyze` et `flutter test` sans erreur ; sans Flutter sur place, le workflow « AppVerification » les lance à chaque envoi.
