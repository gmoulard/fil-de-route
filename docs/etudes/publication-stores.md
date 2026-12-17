# Construction et publication de l'application (TODO-8.1)

Texte proposé, non validé : le build n'a pas été vérifié avant son premier passage sur GitHub.

## Ce que font les workflows

| Workflow | Déclenchement | Résultat |
|----------|---------------|----------|
| `AppAndroidAPK.yml` | push sur `main` touchant `app/`, ou lancement manuel | `roadlink-android.apk` (et la copie `roadlink-android-<version>-<commit>.apk`), release GitHub `app-v<version>-<build>` avec `SHA256SUMS.txt` |
| `AppIphoneIPA.yml` | idem | `roadlink-iphone.ipa` non signée (AltStore, Sideloadly), même release |

Identifiant : `org.moulard.roadlink`. Version : `app/pubspec.yaml` ; build : nombre de commits de `main`. Aucun secret n'est dans le dépôt ; sans secret, les étapes de signature et d'envoi sont sautées (APK signé par la clé de débogage, pas d'AAB, rien envoyé à Apple).

## À créer par l'utilisateur (non fait)

Secrets GitHub (Settings → Secrets and variables → Actions) :

- Android : `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD` (clé de signature propre à Roadlink, produit aussi l'AAB pour Google Play).
- iPhone, envoi à TestFlight (lancement manuel avec la case « envoyer_app_store », sur le modèle de NL-D-365) : `APPLE_TEAM_ID`, `APP_STORE_CONNECT_KEY_ID`, `APP_STORE_CONNECT_ISSUER_ID`, `APP_STORE_CONNECT_KEY_P8`.

Variables du dépôt (publiques, facultatives) : `ROADLINK_GOOGLE_SERVEUR`, `ROADLINK_GOOGLE_IOS`, `ROADLINK_APPLE_SERVICE`, `ROADLINK_APPLE`.

Comptes : application « Roadlink » dans App Store Connect et dans la Google Play Console.
