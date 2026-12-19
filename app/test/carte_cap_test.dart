import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_map/flutter_map.dart' show PolylineLayer;
import 'package:flutter_test/flutter_test.dart';
import 'package:roadlink/reel/base_locale.dart';
import 'package:roadlink/reel/stockage_session.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:roadlink/depot/depot.dart';
import 'package:roadlink/l10n/app_localizations.dart';
import 'package:roadlink/screens/carte_cap.dart';
import 'package:roadlink/screens/dashboard.dart' show SeaMap;
import 'package:roadlink/screens/suivi_reel.dart' show CarteSuivi;

import 'faux_serveur.dart';

/// Carte plein écran du bouton « Carte » de la sortie en cours (RG-SOR-15, D-48).
void main() {
  setUp(() => SeaMap.tilesEnabled = false);

  testWidgets('attente, point bleu, trait du cap, zoom et « Retour »', (
    tester,
  ) async {
    final gps = FauxGps();
    final journal = <MesureVitesse>[];
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (c) => TextButton(
            onPressed: () => Navigator.of(c).push(
              MaterialPageRoute(
                builder: (_) =>
                    CarteCapScreen(positions: gps, journal: () => journal),
              ),
            ),
            child: const Text('ouvrir'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('ouvrir'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('carte-attente')), findsOneWidget);
    final t0 = DateTime.now();
    for (var i = 0; i < 5; i++) {
      final m = MesureVitesse(
        heure: t0.add(Duration(seconds: i)),
        metresParSeconde: 3,
        degres: 90,
        latitude: 47.38,
        longitude: -2.95 + i * 0.0001,
      );
      if (i < 4) journal.add(m);
      gps.vitesses.add(m);
      await tester.pump();
    }
    await tester.pump();
    expect(find.byKey(const Key('carte-cap')), findsOneWidget);
    expect(find.byKey(const Key('carte-point')), findsOneWidget);
    expect(find.byKey(const Key('carte-trait')), findsOneWidget);
    // NL-D-442, NL-D-444 : « Recentrer » et trajet tracé.
    expect(find.byType(PolylineLayer), findsOneWidget);
    await tester.tap(find.byKey(const Key('carte-recentrer')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('carte-plus')));
    await tester.tap(find.byKey(const Key('carte-moins')));
    await tester.pump();
    final retour = tester.getCenter(find.byKey(const Key('carte-retour')));
    final ecran = tester.view.physicalSize / tester.view.devicePixelRatio;
    expect(retour.dx, greaterThan(ecran.width / 2));
    expect(retour.dy, greaterThan(ecran.height / 2));
    await tester.tap(find.byKey(const Key('carte-retour')));
    await tester.pumpAndSettle();
    expect(find.text('ouvrir'), findsOneWidget);
  });

  testWidgets('petite carte sans bouton ; un toucher l\'ouvre en plein écran', (
    tester,
  ) async {
    final trace = [
      for (var i = 0; i < 3; i++)
        PositionGps(
          latitude: 47.38,
          longitude: -2.95 + i * 0.001,
          heureAcquisition: DateTime(2026, 12, 19, 10, i),
        ),
    ];
    SharedPreferences.setMockInitialValues({});
    final session = await tester.runAsync(StockageSession.ouvrir);
    await tester.pumpWidget(
      DepotScope(
        depot: FauxServeur().depot(session!, BaseMemoire()),
        child: MaterialApp(
          locale: const Locale('fr'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SizedBox(
              height: 260,
              child: CarteSuivi(trace: trace, enCours: false, reduite: true),
            ),
          ),
        ),
      ),
    );
    expect(find.byKey(const Key('map-attribution')), findsOneWidget);
    expect(find.byKey(const Key('coverage-button')), findsNothing);
    await tester.tap(find.byKey(const Key('follow-map')));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('follow-map-full')), findsOneWidget);
    await tester.tap(find.byKey(const Key('follow-map-back')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('follow-map-full')), findsNothing);
  });
}
