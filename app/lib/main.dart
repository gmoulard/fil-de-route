import 'dart:async';

import 'package:flutter/material.dart';

import 'depot/depot.dart';
import 'l10n/app_localizations.dart';
import 'reel/depot_reel.dart';
import 'screens/compte_par_defaut.dart';
import 'screens/connexion.dart';
import 'screens/home.dart';
import 'screens/langue.dart';
import 'screens/navigation_reel.dart';
import 'screens/pied.dart';
import 'screens/suivi_reel.dart';
import 'theme.dart';

/// Toujours la vraie application : pas de mode démonstration à terre
/// (RG-APP-07).
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    RoadlinkApp(
      depot: await DepotReel.creer(),
      langueDuTelephone: !const bool.hasEnvironment('ROADLINK_LANG'),
    ),
  );
}

/// Langue de l'interface : français par défaut (langue de référence, NL-TODO-9.2).
/// Essai d'une autre langue : `--dart-define=ROADLINK_LANG=en`.
const kDefaultLanguage = String.fromEnvironment(
  'ROADLINK_LANG',
  defaultValue: 'fr',
);

/// Navigation de l'application, pour ouvrir une navigation depuis une
/// notification push (NL-RG-AND-09).
final navigateurApp = GlobalKey<NavigatorState>();

class RoadlinkApp extends StatefulWidget {
  const RoadlinkApp({
    super.key,
    this.locale = const Locale(kDefaultLanguage),
    required this.depot,
    this.langueDuTelephone = false,
  });
  final Locale locale;

  /// Vraie application : langue du téléphone par défaut, ou celle choisie
  /// dans les paramètres (NL-RG-PRM-03) ; français si le téléphone est dans une
  /// autre langue.
  final bool langueDuTelephone;

  /// Dépôt de données : le vrai, ou celui d'un faux serveur dans les essais.
  final Depot depot;

  @override
  State<RoadlinkApp> createState() => _RoadlinkAppState();
}

class _RoadlinkAppState extends State<RoadlinkApp> with WidgetsBindingObserver {
  late final Depot depot = widget.depot;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    depot.ouvrir();
    if (widget.langueDuTelephone) depot.addListener(_langueChangee);
    _ecouterNotifications();
  }

  StreamSubscription<String>? _touchees;

  /// Notification touchée : la navigation s'ouvre dans l'application, sur
  /// Android comme sur iPhone (NL-RG-AND-09, NL-D-143) ; celle qui est en cours
  /// sur ce téléphone, dans l'écran de navigation (avis de clôture,
  /// NL-RG-ECO-05).
  Future<void> _ecouterNotifications() async {
    final d = depot;
    final n = d is DepotReel ? d.notifications : null;
    if (n == null) return;
    void ouvrir(String id) => navigateurApp.currentState?.push(
      MaterialPageRoute(
        builder: (_) => d is DepotReel && d.conduite.enCours?.id == id
            ? const NavigationReelScreen()
            : NavigationSuivieScreen(navigationId: id),
      ),
    );
    _touchees = n.navigationsTouchees.listen(ouvrir);
    final initiale = await n.navigationInitiale();
    if (initiale != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => ouvrir(initiale));
    }
  }

  String? _langue;

  /// Langue changée dans les paramètres : l'application se redessine (NL-RG-PRM-03).
  void _langueChangee() {
    final d = depot;
    if (d is DepotReel && d.langueChoisie != _langue && mounted) {
      setState(() => _langue = d.langueChoisie);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    depot.removeListener(_langueChangee);
    _touchees?.cancel();
    super.dispose();
  }

  /// Retour au premier plan : relecture du serveur et relance de la file
  /// (08-architecture.md §5, NL-D-135).
  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed) {
      depot.actualiser();
      depot.envois.relancer();
    }
  }

  /// Vide : langue du téléphone, résolue par [MaterialApp.localeResolutionCallback].
  Locale? _locale() {
    final d = depot;
    if (!widget.langueDuTelephone || d is! DepotReel) return widget.locale;
    final l = d.langueChoisie;
    return l == null ? null : Locale(l);
  }

  @override
  Widget build(BuildContext context) {
    return DepotScope(
      depot: depot,
      child: MaterialApp(
        navigatorKey: navigateurApp,
        onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
        locale: _locale(),
        // Langue du téléphone : le français, ou l'anglais pour toute autre
        // langue (NL-RG-PRM-03, NL-D-255).
        localeResolutionCallback: (l, supportees) =>
            Locale(langueParDefaut(l?.languageCode)),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        theme: nlTheme(Brightness.light, reel: true),
        darkTheme: nlTheme(Brightness.dark, reel: true),
        // Pied de page de tous les écrans : licence, dépôt, version (NL-D-128).
        builder: (context, child) => AppFrame(child: child!),
        home: const _Root(),
      ),
    );
  }
}

class _Root extends StatelessWidget {
  const _Root();

  @override
  Widget build(BuildContext context) {
    final depot = DepotScope.of(context);
    // Connexion d'abord ; une session ouverte reste ouverte hors connexion,
    // sur les données locales (NL-RG-COM-06).
    return switch (depot.etatSession) {
      EtatSession.chargement => const Scaffold(
        body: PageAvecPied(child: CircularProgressIndicator()),
      ),
      // Premier lancement : avertissement bêta, puis compte par défaut
      // créé d'office (NL-RG-CPT-18) ; un compte protégé déjà ouvert sur ce
      // téléphone revient à la connexion (NL-D-279).
      EtatSession.deconnecte =>
        depot is DepotReel && depot.premierLancement
            ? const PremierLancementScreen()
            : const ConnexionScreen(),
      EtatSession.connecte => const HomeScreen(),
    };
  }
}
