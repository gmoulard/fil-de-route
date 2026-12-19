import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadlink/main.dart';
import 'package:roadlink/reel/base_locale.dart';
import 'package:roadlink/reel/stockage_session.dart';
import 'package:roadlink/screens/dashboard.dart' show SeaMap;
import 'package:shared_preferences/shared_preferences.dart';

import 'faux_serveur.dart';
import 'reel_widget_test.dart' show reveal, setPhone, tapText;

/// Écran de détail d'une navigation en lecture seule et son écran
/// « Modification » (NL-RG-NAV-41, NL-D-200 ; bateau : NL-D-199).
void main() {
  late FauxServeur serveur;

  setUp(() {
    SharedPreferences.setMockInitialValues({
      // Téléphone qui a déjà porté un compte : écran de connexion (NL-RG-CPT-18).
      'roadlink.compteEmail': 'ancien@exemple.fr',
    });
    serveur = FauxServeur();
    SeaMap.tilesEnabled = false;
  });

  Future<void> ouvrirListe(WidgetTester tester) async {
    setPhone(tester);
    final session = await tester.runAsync(StockageSession.ouvrir);
    await tester.pumpWidget(
      RoadlinkApp(depot: serveur.depot(session!, BaseMemoire())),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('login-email')),
      'marin@example.org',
    );
    await tester.enterText(
      find.byKey(const Key('login-password')),
      'secret123',
    );
    await tapText(tester, 'Se connecter');
    await tapText(tester, 'Liste des sorties');
  }

  Future<void> toucher(WidgetTester tester, Key cle) async {
    await reveal(tester, find.byKey(cle));
    await tester.tap(find.byKey(cle));
    await tester.pumpAndSettle();
  }

  testWidgets('note « Corrigée : arrêt oublié jusqu\'à » écrite par le serveur '
      'affichée dans le logbook (RG-SOR-10, D-63)', (tester) async {
    serveur.journalN0.insert(2, {
      'id': 'corr0',
      'type': 'note',
      'heureAcquisition': '2026-11-20T13:05:00+01:00',
      'texte': 'Corrigée : arrêt oublié jusqu\'à 12:40',
    });
    await ouvrirListe(tester);
    await tapText(tester, 'Alizé — Belle-Île');
    await tester.pumpAndSettle();
    expect(find.text('Corrigée : arrêt oublié jusqu\'à 12:40'), findsOneWidget);
  });

  testWidgets('carte générale du book : une requête par page de tracés '
      '(RG-BOK-02, D-65)', (tester) async {
    await ouvrirListe(tester);
    await tester.tap(find.byKey(const Key('book-map')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('book-map')), findsOneWidget);
    expect(find.byType(PolylineLayer), findsOneWidget);
    final lignes = tester.widget<PolylineLayer>(find.byType(PolylineLayer));
    expect(lignes.polylines.length, 2);
    expect(serveur.tracesDemandees.length, 2);
    expect(serveur.tracesDemandees.first, {
      'application': 'fil_de_route',
      'role': 'navigateur',
    });
    expect(serveur.tracesDemandees.last['curseur'], 'p2');
    // Aucune requête par sortie.
    expect(serveur.appels.where((a) => a.contains('/evenements')), isEmpty);
  });

  testWidgets(
    'navigation terminée : détail en lecture seule, informations en gras, « Modification »',
    (tester) async {
      await ouvrirListe(tester);
      await tapText(tester, 'Alizé — Belle-Île');
      // Écran de l'application, pas de page Web (NL-RG-NAV-41).
      expect(find.byKey(const Key('detail')), findsOneWidget);
      expect(find.byKey(const Key('detail-title')), findsOneWidget);
      final valeurs = <String>[];
      for (final w in tester.widgetList<Text>(find.byType(Text))) {
        for (final s in (w.textSpan as TextSpan?)?.children ?? const []) {
          if (s is TextSpan && s.style?.fontWeight == FontWeight.w700) {
            valeurs.add(s.text ?? '');
          }
        }
      }
      expect(valeurs, containsAll(['1', 'Alizé']));
      expect(
        valeurs,
        isNot(contains('Belle-Île')),
      ); // RG-APP-07 : pas de destination
      expect(
        valeurs,
        isNot(contains('Marin')),
      ); // RG-APP-07 : pas de chef de bord
      expect(find.text('Dauphins par le travers'), findsWidgets);
      // Lecture seule : aucun champ de saisie sur l'écran de détail.
      expect(find.byType(TextField), findsNothing);

      await toucher(tester, const Key('detail-edit'));
      expect(find.text('Modification de l\'aventure'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('detail-name')),
        'Sortie à Belle-Île',
      );
      await reveal(tester, find.byKey(const Key('detail-boat')));
      await tester.tap(find.byKey(const Key('detail-boat')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Petit Pingouin').last);
      await tester.pumpAndSettle();
      await toucher(tester, const Key('detail-save'));
      expect(serveur.modificationsN0, [
        {'nom': 'Sortie à Belle-Île', 'bateauId': 'b2'},
      ]);
      expect(find.text('Modifications enregistrées.'), findsOneWidget);

      // Texte d'une note du journal (NL-RG-JRN-06).
      await toucher(tester, const Key('detail-event-note0'));
      await tester.tap(find.text('Modifier'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('detail-event-text')),
        'Dauphins et fous de Bassan',
      );
      await tester.tap(find.text('Enregistrer').last);
      await tester.pumpAndSettle();
      expect(serveur.corps['PATCH /v1/navigations/n0/evenements/note0'], {
        'texte': 'Dauphins et fous de Bassan',
      });

      // Ajout au journal d'une navigation terminée (NL-RG-JRN-05).
      await reveal(tester, find.byKey(const Key('detail-add-text')));
      await tester.enterText(
        find.byKey(const Key('detail-add-text')),
        'Escale à Sauzon',
      );
      await toucher(tester, const Key('detail-add'));
      expect(serveur.ajoutsN0.single['type'], 'ajout');
      expect(serveur.ajoutsN0.single['texte'], 'Escale à Sauzon');
      expect(find.text('Ajout enregistré dans le logbook.'), findsOneWidget);

      // Suppression de la navigation, après confirmation (NL-RG-NAV-20).
      await toucher(tester, const Key('detail-delete'));
      await tester.tap(find.byKey(const Key('detail-confirm')));
      await tester.pumpAndSettle();
      expect(serveur.n0Supprimee, isTrue);
      expect(serveur.appels, contains('DELETE /v1/navigations/n0'));
      expect(find.text('Liste des sorties'), findsWidgets);
      expect(find.text('Sortie à Belle-Île'), findsNothing);
    },
  );

  testWidgets(
    'navigation en cours : ni bateau, ni heures, ni ajout, ni suppression (NL-D-199)',
    (tester) async {
      serveur.journaux['n1'] = [];
      await ouvrirListe(tester);
      await tapText(tester, 'Alizé — Houat');
      expect(find.byKey(const Key('detail')), findsOneWidget);
      expect(find.text('En direct'), findsOneWidget);
      await toucher(tester, const Key('detail-edit'));
      expect(find.byKey(const Key('detail-name')), findsOneWidget);
      expect(
        find.byKey(const Key('detail-skipper')),
        findsNothing,
      ); // RG-APP-07
      expect(find.byKey(const Key('detail-later')), findsOneWidget);
      for (final k in [
        'detail-boat',
        'detail-start',
        'detail-add',
        'detail-delete',
      ]) {
        expect(find.byKey(Key(k)), findsNothing, reason: k);
      }
    },
  );

  testWidgets(
    'flèches : suivante à gauche, précédente à droite (NL-RG-WEB-13)',
    (tester) async {
      serveur.n0['suivanteId'] = 'n1';
      await ouvrirListe(tester);
      await tapText(tester, 'Alizé — Belle-Île');
      expect(find.byKey(const Key('detail-previous')), findsNothing);
      final gauche = tester.getCenter(find.byKey(const Key('detail-next')));
      expect(gauche.dx, lessThan(200));
      expect(
        find.descendant(
          of: find.byKey(const Key('detail-next')),
          matching: find.byIcon(Icons.arrow_back),
        ),
        findsOneWidget,
      );
      await toucher(tester, const Key('detail-next'));
      expect(find.text('Alizé — Houat'), findsWidgets);
      expect(find.text('Alizé — Belle-Île'), findsNothing);
    },
  );

  testWidgets(
    'lien public du navigateur et « Copier le lien » (NL-RG-PAR-15)',
    (tester) async {
      String? copie;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copie = (call.arguments as Map)['text'] as String?;
          }
          return null;
        },
      );
      serveur.n0['lienPublic'] = 'https://essai.example/public/jeton1';
      await ouvrirListe(tester);
      await tapText(tester, 'Alizé — Belle-Île');
      expect(find.text('Lien public'), findsOneWidget);
      expect(find.text('https://essai.example/public/jeton1'), findsOneWidget);
      await toucher(tester, const Key('detail-copy-public-link'));
      expect(copie, 'https://essai.example/public/jeton1');
      expect(find.text('Lien copié.'), findsOneWidget);
    },
  );

  testWidgets('sans lien public : pas de section « Lien public »', (
    tester,
  ) async {
    await ouvrirListe(tester);
    await tapText(tester, 'Alizé — Belle-Île');
    expect(find.byKey(const Key('detail-public-link')), findsNothing);
  });
}
