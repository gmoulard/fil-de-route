# Roadlink — Application mobile

Application Flutter, un seul code pour Android et iPhone. Elle part d'une copie de l'application NautiLink 0.6.23 (commit `2ce98aa` de son dépôt) et parle au même serveur ([architecture](../docs/08-architecture.md)).

**État : pas encore à installer.** Le nom et l'identifiant sont ceux de Roadlink, mais les écrans sont encore ceux de la mer : leur remplacement est le sujet de TODO-5.2 à TODO-5.15 ([feuille de route](../docs/todo/TODO.md)).

## Organisation du code

- `lib/depot/` : modèles et accès aux données, communs aux écrans.
- `lib/reel/` : session, échanges avec le serveur, base locale, file d'attente, GPS, SMS, photos, notifications, achats.
- `lib/screens/` : écrans.
- `lib/l10n/` : textes en français (référence), anglais, espagnol, italien et allemand ; `flutter pub get` en fabrique `app_localizations*.dart`, qui ne sont pas dans le dépôt.
- `test/` : essais, avec un faux serveur (`faux_serveur.dart`).

Les noms internes hérités de l'API (`navigation`, `bateau`) restent dans le code. Une règle citée avec `NL-` est une règle de NautiLink.

## Réglages de construction

Tous facultatifs, donnés par `--dart-define=…` :

| Réglage | Rôle | Par défaut |
|---------|------|------------|
| `ROADLINK_API` | Adresse de l'API commune | `https://app.nautilink.org/nautilink/api` |
| `ROADLINK_WEB` | Adresse des pages Web, pour les liens des SMS | `https://app.nautilink.org/nautilink` |
| `ROADLINK_GOOGLE_SERVEUR`, `ROADLINK_GOOGLE_IOS` | Connexion par Google | vide : bouton désactivé |
| `ROADLINK_APPLE`, `ROADLINK_APPLE_SERVICE` | Connexion par Apple | désactivée |
| `ROADLINK_FCM_…` | Notifications | vide : aucune |
| `ROADLINK_PRODUIT` | Achat de l'abonnement | `roadlink_abonnement_10_ans` |

## Commandes

Flutter 3.47.9, version fixée aussi dans `.github/workflows/AppVerification.yml`.

```bash
flutter analyze
flutter test
```

Essai contre un serveur local, jamais contre la production : `--dart-define=ROADLINK_API=http://10.0.2.2:8080/nautilink/api`.
