/// Réglages choisis à la construction (NL-D-127).
///
/// - `--dart-define=ROADLINK_API=<adresse>` : point d'entrée de l'API
///   (08-architecture.md §4), sans `/v1` final.
/// - `--dart-define=ROADLINK_WEB=<adresse>` : adresse de l'Application web,
///   chemin compris, domaine des liens mis dans les SMS (NL-D-237).
library;

/// Validation visuelle sur le Web sans téléphone (`outils/validation-web/`) :
/// `--dart-define=ROADLINK_VALIDATION_WEB=true` donne au navigateur la
/// position GPS que Playwright simule. Jamais dans une application livrée.
const bool kValidationWeb = bool.fromEnvironment('ROADLINK_VALIDATION_WEB');

/// Adresse de l'API du serveur central (NL-D-62, 08-architecture.md §4).
const String kApiUrl = String.fromEnvironment(
  'ROADLINK_API',
  defaultValue: 'https://app.nautilink.org/nautilink/api',
);

/// Adresse de l'Application web, chemin compris, sans `/` final : base des
/// liens des SMS (page d'une navigation), toujours sur `app.nautilink.org`
/// même quand l'API est appelée ailleurs (NL-D-237).
const String kWebUrl = String.fromEnvironment(
  'ROADLINK_WEB',
  defaultValue: 'https://app.nautilink.org/nautilink',
);

/// Achat unique de 10 ans, même identifiant sur Google Play et l'App Store
/// (NL-RG-ECO-06, `NAUTILINK_PRODUIT` du serveur).
const String kProduit = String.fromEnvironment(
  'ROADLINK_PRODUIT',
  defaultValue: 'roadlink_abonnement_10_ans',
);

/// Connexion par Google (NL-RG-CPT-02, NL-RG-CPT-11) : identifiant client OAuth de
/// type Web, que le serveur accepte (`NAUTILINK_GOOGLE_CLIENTS`) ; sur iPhone,
/// aussi l'identifiant client iOS. Vide : bouton désactivé.
const String kGoogleServeur = String.fromEnvironment('ROADLINK_GOOGLE_SERVEUR');
const String kGoogleClientIos = String.fromEnvironment('ROADLINK_GOOGLE_IOS');

/// Connexion par Apple sur iPhone : `--dart-define=ROADLINK_APPLE=1` une
/// fois la capacité « Sign in with Apple » ajoutée à l'application.
const bool kAppleConnexion = bool.fromEnvironment('ROADLINK_APPLE');

/// Connexion par Apple sur Android (NL-D-263) : « Services ID » d'Apple, le même
/// que celui de l'Application web (`NAUTILINK_APPLE_WEB_CLIENT` du serveur).
/// Vide : bouton désactivé sur Android.
const String kAppleService = String.fromEnvironment('ROADLINK_APPLE_SERVICE');

/// Adresse de retour d'Apple vers l'application Android, déclarée sur le
/// Services ID : le serveur la renvoie à l'application (NL-D-263) ; adresse
/// propre à Roadlink, qui rend la main au paquet org.moulard.roadlink (NL-D-423).
final Uri kAppleRetourAndroid = Uri.parse(
  '${kApiUrl.replaceFirst(RegExp(r'/api$'), '')}/connexion/apple/android/roadlink',
);

/// Notifications push (NL-RG-IOS-06, NL-RG-AND-08) : application Firebase de la
/// plateforme ; vides : pas de notifications. Sur iPhone, le jeton APNs est
/// envoyé au serveur, qui passe par APNs (NL-D-86).
const String kFcmCle = String.fromEnvironment('ROADLINK_FCM_CLE');
const String kFcmApplication = String.fromEnvironment(
  'ROADLINK_FCM_APPLICATION',
);
const String kFcmExpediteur = String.fromEnvironment('ROADLINK_FCM_EXPEDITEUR');
const String kFcmProjet = String.fromEnvironment('ROADLINK_FCM_PROJET');
