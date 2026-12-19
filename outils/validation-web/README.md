# Validation visuelle sans téléphone

Construit l'application Flutter pour le Web, la sert en local, la pilote avec Playwright (Chromium) contre un faux serveur et prend des captures de chaque écran des parcours dans `docs/validation/<langue>/`. Ce qui se voit et ce qui ne se voit pas : [docs/validation/README.md](../../docs/validation/README.md).

## Lancer

```bash
outils/validation-web/construire.sh        # flutter build web (1 à 2 minutes)
cd outils/validation-web
node valider.js                            # fr en de es it
node valider.js fr --parcours=sos,arret    # une langue, certains parcours
```

Prérequis : Flutter (`/opt/flutter/bin`), Node avec `playwright` et Chromium déjà installés. Rien n'est réinstallé.

## Comment ça marche

- `construire.sh` : `flutter build web --no-web-resources-cdn` (CanvasKit local, sans Internet) avec `ROADLINK_API=http://localhost:8099/…` (même origine que la page, donc pas de CORS) et `ROADLINK_VALIDATION_WEB=true`, qui donne au navigateur le GPS que le script simule (sinon la version Web n'a pas de GPS). Ce réglage n'existe que pour cette validation.
- `faux-serveur.js` : répond aux appels de l'API interceptés par `page.route` (compte par défaut, sorties, amis, SOS, synchronisation…), sur le modèle de `app/test/faux_serveur.dart`.
- `pilote.js` : serveur statique de `app/build/web`, navigateur 390 × 844 à `deviceScaleFactor` 2, langue du navigateur = langue de l'application, accessibilité Flutter activée pour toucher les boutons par leur texte (tiré des fichiers `app/lib/l10n/*.arb`), GPS simulé (`deplacer`), heure décalable (`avancer` : seul `Date` change, minuteries et animations restent en temps réel).
- `valider.js` : les parcours. « Tout va bien ? » et l'arrêt oublié attendent le contrôle de l'application, qui passe chaque minute : compter 1 à 2 minutes par parcours.

## Limites du script

- Le sélecteur d'heure de l'arrêt oublié n'est pas dans l'arbre d'accessibilité : « OK » est touché par ses coordonnées.
- Si l'interface change, un parcours échoue en nommant le libellé introuvable : le script ne contourne rien en silence.
