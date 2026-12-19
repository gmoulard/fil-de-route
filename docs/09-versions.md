# Roadlink — Versions et compatibilité

## 1. Composants

| Composant | Contenu | Version dans |
|-----------|---------|--------------|
| **Application** | Application Flutter, Android et iPhone | `version:` de `app/pubspec.yaml` |
| **Site** | Site de présentation | `site/VERSION` |
| **Serveur commun** | API, pages Web, administration | [`server/VERSION`](https://github.com/gmoulard/nautilink/blob/main/server/VERSION) du dépôt NautiLink |

Format `MAJEUR.MINEUR.CORRECTIF` : correctif sans changement de comportement, mineur pour une nouvelle fonction compatible, majeur pour une rupture.

Changer une version : dans le même commit, une ligne dans la matrice ci-dessous et le tableau « Versions » de [`README.md`](../README.md) et de [`README.en.md`](../README.en.md).

## 2. Matrice de compatibilité

La plus récente en haut.

| Date | Application | Site | Serveur commun nécessaire | Contenu |
|------|-------------|------|---------------------------|---------|
| 2026-12-19 | 0.1.0 | 0.3.0 | 0.2.178 et ajouts non encore versionnés | Première version à essayer : sorties à terre, « Tout va bien ? » et veille, SOS à terre, arrêt oublié, book et statistiques, aventure à plusieurs, lien par sortie, météo de terre, abonnement commun, types de base traduits. Le serveur doit porter les ajouts de la branche claude/blissful-gates-1hwwh8 de NautiLink (lien par sortie, météo de terre, tracés, réglages) : à versionner avant la mise en service. Rien n'est validé sur téléphone |
| 2026-12-19 | 0.0.1 | 0.3.0 | 0.2.114 | Site : « Pour qui », trois étapes, boutons des stores « Bientôt », FAQ, avertissement, conditions et confidentialité (textes non validés) (TODO-6.3, TODO-6.5) |
| 2026-12-17 | 0.0.1 | 0.2.0 | 0.2.114 | Workflows de construction de l'APK et de l'IPA avec release GitHub (TODO-8.1), non vérifiés avant leur premier passage |
| 2026-12-17 | 0.0.1 | 0.2.0 | 0.2.114 | Site sur le modèle de celui de NautiLink : accueil, fonctions, comment ça marche, installer (bientôt), tarifs, NautiLink, à propos ; pages fabriquées par `outils/site.py` |
| 2026-12-17 | 0.0.1 | 0.1.0 | 0.2.114 | Site de présentation sur GitHub Pages : une page en français et en anglais, reprise du README ; ni conditions, ni confidentialité, ni avertissement (TODO-6.3) |
| 2026-12-17 | 0.0.1 | aucun | 0.2.114 | Copie de l'application NautiLink 0.6.23 sous le nom Roadlink ; pas encore à installer : le serveur ne sait pas encore distinguer les deux applications (TODO-4.1) |
| 2026-12-17 | aucune | aucun | aucun | Spécification seule |
