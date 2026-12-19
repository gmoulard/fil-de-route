# Roadlink

**Roadlink, le road book gratuit de vos aventures.**

Français · [English](README.en.md)

Roadlink est une application mobile pour partir l'esprit tranquille, à pied, en roller, à vélo ou autrement. Vos amis voient où vous êtes et savent que tout va bien. Vous partagez un moment quand vous en avez envie, et chaque sortie rejoint votre book d'aventures.

![Départ, sortie en cours, page de suivi et book](docs/maquettes/apercu.png)

*Maquettes : l'application est en cours de développement, rien n'est encore à installer.*

Roadlink utilise le même serveur que [NautiLink](https://github.com/gmoulard/nautilink), son application sœur pour la mer : un seul compte, une seule liste d'amis et un seul abonnement pour les deux.

## Versions

| Composant | Version | Modifications majeures |
|-----------|---------|------------------------|
| Application mobile (Android, iPhone) | 0.3.0, à essayer, rien n'est validé sur téléphone | Cartes comme NautiLink : journal GPS et trajet, préchargement des tuiles, petite carte qui s'ouvre en plein écran ; avant : Couverture du réseau mobile, cartes par le relais du serveur, historique des sorties corrigé ; avant : Sorties à terre, « Tout va bien ? » et veille, SOS à terre, arrêt oublié, book et statistiques, aventure à plusieurs, abonnement commun |
| Site de présentation | 0.3.0, sur [GitHub Pages](https://gmoulard.github.io/roadlink/) | Page unique à sections, sur le modèle du site de NautiLink, en français et en anglais ; cas d'usage, FAQ, avertissement, conditions et confidentialité (textes non validés) |
| Serveur commun | voir [NautiLink](https://github.com/gmoulard/nautilink#versions) | |

## Télécharger l'application mobile

L'APK Android et l'IPA iPhone (non signée) sont dans la [dernière release](https://github.com/gmoulard/roadlink/releases/latest), avec leurs empreintes `SHA256SUMS.txt` : `roadlink-android.apk`, `roadlink-iphone.ipa`. Pas encore à installer pour de vrai (écrans encore marins) ; construction décrite dans [publication-stores.md](docs/etudes/publication-stores.md).

Compatibilité : [docs/09-versions.md](docs/09-versions.md).

## Documents

| Fichier | Contenu |
|---------|---------|
| [`docs/00-glossaire.md`](docs/00-glossaire.md) | Vocabulaire commun à tous les documents. |
| [`docs/01-cahier-des-charges.md`](docs/01-cahier-des-charges.md) | But, périmètre, architecture, écrans, risques. |
| [`docs/02-regles-metier.md`](docs/02-regles-metier.md) | Règles détaillées numérotées `RG-…`. **Fait foi en cas d'écart.** |
| [`docs/03-parcours-utilisateur.md`](docs/03-parcours-utilisateur.md) | Parcours pas à pas du voyageur et de ses amis. |
| [`docs/04-modele-economique.md`](docs/04-modele-economique.md) | Ce qui est gratuit, abonnement commun. |
| [`docs/05-identite-marque.md`](docs/05-identite-marque.md) | Nom, accroche, couleurs, polices, ton. |
| [`docs/06-questions-ouvertes.md`](docs/06-questions-ouvertes.md) | Tout ce qui n'est pas décidé, numéroté `Q-…`. |
| [`docs/07-decisions.md`](docs/07-decisions.md) | Journal des choix, numérotés `D-…`. |
| [`docs/08-architecture.md`](docs/08-architecture.md) | Application, serveur commun, vérifications. |
| [`docs/09-versions.md`](docs/09-versions.md) | Versions et compatibilité. |
| [`docs/etudes/api-commune.md`](docs/etudes/api-commune.md) | Étude : ce que l'API de NautiLink fait déjà, ce qu'il faut y ajouter. |
| [`docs/etudes/cartes.md`](docs/etudes/cartes.md) | Étude : fonds de carte. |
| [`docs/etudes/couverture-reseau.md`](docs/etudes/couverture-reseau.md) | Étude : couverture du réseau mobile à terre, dans les alertes, sur la page de suivi et dans l'application ; partie commune dans NautiLink. |
| [`docs/textes/conduite-apres-sos.md`](docs/textes/conduite-apres-sos.md) | Texte montré après un SOS. |
| [`docs/tests/scenarios-fonctionnels.md`](docs/tests/scenarios-fonctionnels.md) | Scénarios de tests `TS-…`. |
| [`docs/maquettes/`](docs/maquettes/README.md) | Maquettes des écrans. |
| [`docs/todo/TODO.md`](docs/todo/TODO.md) | Feuille de route : actions, lots, critères d'acceptation. |
| [`docs/todo/Todo-done.md`](docs/todo/Todo-done.md) | Actions réalisées. |
| [`app/`](app/README.md) | Application mobile Flutter. |
| `outils/` | Vérification des documents, fabrication de l'icône. |

## Licence

Copyright (c) 2026 gmoulard. Tous droits réservés, comme NautiLink : le code et les documents sont visibles pour information, sans licence d'utilisation. Voir [`LICENSE`](LICENSE).
