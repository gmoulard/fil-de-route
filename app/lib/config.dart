/// Réglages choisis à la construction (NL-D-127).
///
/// - `--dart-define=FILDEROUTE_MODE=demo|reel` : démonstration (données
///   d'exemple, rien n'est envoyé ; par défaut, pour le site et le workflow
///   « vitrine ») ou vraie application branchée sur le serveur.
/// - `--dart-define=FILDEROUTE_API=<adresse>` : point d'entrée de l'API
///   (08-architecture.md §4), sans `/v1` final.
/// - `--dart-define=FILDEROUTE_WEB=<adresse>` : adresse de l'Application web,
///   chemin compris, domaine des liens mis dans les SMS (NL-D-237).
library;

enum ModeApplication { demo, reel }

const String _mode = String.fromEnvironment(
  'FILDEROUTE_MODE',
  defaultValue: 'demo',
);

/// Mode choisi à la construction ; toute valeur autre que `reel` donne la démonstration.
const ModeApplication kMode = _mode == 'reel'
    ? ModeApplication.reel
    : ModeApplication.demo;

/// Adresse de l'API du serveur central (NL-D-62, 08-architecture.md §4).
const String kApiUrl = String.fromEnvironment(
  'FILDEROUTE_API',
  defaultValue: 'https://app.nautilink.org/nautilink/api',
);

/// Adresse de l'Application web, chemin compris, sans `/` final : base des
/// liens des SMS (page d'une navigation), toujours sur `app.nautilink.org`
/// même quand l'API est appelée ailleurs (NL-D-237).
const String kWebUrl = String.fromEnvironment(
  'FILDEROUTE_WEB',
  defaultValue: 'https://app.nautilink.org/nautilink',
);

/// Achat unique de 10 ans, même identifiant sur Google Play et l'App Store
/// (NL-RG-ECO-06, `NAUTILINK_PRODUIT` du serveur).
const String kProduit = String.fromEnvironment(
  'FILDEROUTE_PRODUIT',
  defaultValue: 'fil_de_route_abonnement_10_ans',
);

/// Connexion par Google (NL-RG-CPT-02, NL-RG-CPT-11) : identifiant client OAuth de
/// type Web, que le serveur accepte (`NAUTILINK_GOOGLE_CLIENTS`) ; sur iPhone,
/// aussi l'identifiant client iOS. Vide : bouton désactivé.
const String kGoogleServeur = String.fromEnvironment(
  'FILDEROUTE_GOOGLE_SERVEUR',
);
const String kGoogleClientIos = String.fromEnvironment('FILDEROUTE_GOOGLE_IOS');

/// Connexion par Apple sur iPhone : `--dart-define=FILDEROUTE_APPLE=1` une
/// fois la capacité « Sign in with Apple » ajoutée à l'application.
const bool kAppleConnexion = bool.fromEnvironment('FILDEROUTE_APPLE');

/// Connexion par Apple sur Android (NL-D-263) : « Services ID » d'Apple, le même
/// que celui de l'Application web (`NAUTILINK_APPLE_WEB_CLIENT` du serveur).
/// Vide : bouton désactivé sur Android.
const String kAppleService = String.fromEnvironment('FILDEROUTE_APPLE_SERVICE');

/// Adresse de retour d'Apple vers l'application Android, déclarée sur le
/// Services ID : le serveur la renvoie à l'application (NL-D-263).
final Uri kAppleRetourAndroid = Uri.parse(
  '${kApiUrl.replaceFirst(RegExp(r'/api$'), '')}/connexion/apple/android',
);

/// Notifications push (NL-RG-IOS-06, NL-RG-AND-08) : application Firebase de la
/// plateforme ; vides : pas de notifications. Sur iPhone, le jeton APNs est
/// envoyé au serveur, qui passe par APNs (NL-D-86).
const String kFcmCle = String.fromEnvironment('FILDEROUTE_FCM_CLE');
const String kFcmApplication = String.fromEnvironment(
  'FILDEROUTE_FCM_APPLICATION',
);
const String kFcmExpediteur = String.fromEnvironment(
  'FILDEROUTE_FCM_EXPEDITEUR',
);
const String kFcmProjet = String.fromEnvironment('FILDEROUTE_FCM_PROJET');
