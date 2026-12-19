import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadlink/main.dart';
import 'package:roadlink/reel/base_locale.dart';
import 'package:roadlink/reel/stockage_session.dart';
import 'package:roadlink/screens/compte.dart' show SettingsScreen;
import 'package:shared_preferences/shared_preferences.dart';

import 'faux_serveur.dart';
import 'reel_widget_test.dart' show setPhone;

/// « Paramètres » de l'application mobile, page à rubriques (NL-RG-CPT-15,
/// NL-D-252) : « Langue », « Mon compte » (adresse e-mail affichée, nom et
/// téléphone modifiables, « Recevoir les SMS », lien public, NL-RG-PAR-15),
/// « Bateaux » (NL-RG-BAT-06), « Quand je suis une navigation » (e-mail du début,
/// notifications, NL-D-241) et « Supprimer mon compte » (NL-RG-CPT-14).
/// Fait paraître le champ [cle] de « Paramètres », plus bas ou plus haut.
Future<void> voir(WidgetTester tester, String cle) async {
  final champ = find.byKey(Key(cle));
  if (champ.evaluate().isEmpty) {
    final liste = find
        .descendant(
          of: find.byType(SettingsScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    // Retour en haut de l'écran, puis descente jusqu'au champ.
    await tester.drag(liste, const Offset(0, 5000));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(champ, 200, scrollable: liste);
  }
  await tester.ensureVisible(champ);
}

void main() {
  Future<(FauxServeur, StockageSession)> ouvrir(
    WidgetTester tester,
    Locale locale,
  ) async {
    SharedPreferences.setMockInitialValues({
      // Téléphone qui a déjà porté un compte : écran de connexion (NL-RG-CPT-18).
      'roadlink.compteEmail': 'ancien@exemple.fr',
    });
    tester.platformDispatcher.localeTestValue = locale;
    tester.platformDispatcher.localesTestValue = [locale];
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final serveur = FauxServeur()
      ..navigationEnCours = false
      ..emailVerifie = false;
    setPhone(tester);
    final session = await tester.runAsync(StockageSession.ouvrir);
    await tester.pumpWidget(
      RoadlinkApp(
        depot: serveur.depot(session!, BaseMemoire()),
        langueDuTelephone: true,
      ),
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
    await tester.tap(find.byType(FilledButton).first);
    await tester.pumpAndSettle();
    return (serveur, session);
  }

  Future<void> parametres(WidgetTester tester) async {
    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Paramètres'));
    await tester.pumpAndSettle();
  }

  testWidgets('« Mon compte » dans « Paramètres » : e-mail, nom, langue, lien '
      'public, « Supprimer mon compte » (NL-D-252)', (tester) async {
    final (serveur, session) = await ouvrir(tester, const Locale('fr', 'FR'));
    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    // Plus d'entrée « Mon compte » dans le menu ⋮ (NL-D-252).
    expect(find.text('Mon compte'), findsNothing);
    await tester.tap(find.text('Paramètres'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('settings-account')), findsOneWidget);

    // Adresse e-mail affichée, pas modifiable.
    final email = tester.widget<Text>(find.byKey(const Key('account-email')));
    expect(
      email.textSpan!.toPlainText(),
      'Adresse e-mail : marin@example.org (pas encore confirmée)',
    );

    // Nom : « Enregistrer » seulement après un changement.
    final enregistrer = find.byKey(const Key('account-save'));
    await voir(tester, 'account-save');
    expect(tester.widget<FilledButton>(enregistrer).onPressed, isNull);
    await voir(tester, 'account-name');
    await tester.enterText(find.byKey(const Key('account-name')), ' Marine ');
    await tester.pump();
    await voir(tester, 'account-save');
    await tester.tap(enregistrer);
    await tester.pumpAndSettle();
    expect(serveur.corps['PATCH /v1/compte'], {'nom': 'Marine'});
    expect(serveur.nomNavigateur, 'Marine');
    expect(tester.widget<FilledButton>(enregistrer).onPressed, isNull);

    // Case du lien public, une seule fois.
    expect(serveur.lienPublic, isTrue);
    await voir(tester, 'lien-public');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('lien-public')), findsOneWidget);
    await tester.tap(find.byKey(const Key('lien-public')));
    await tester.pumpAndSettle();
    expect(serveur.lienPublic, isFalse);

    // Téléphone : enregistré au format donné, vidé pour le retirer (NL-D-241).
    await voir(tester, 'account-phone');
    await tester.enterText(
      find.byKey(const Key('account-phone')),
      '+33612345678',
    );
    await tester.pump();
    await voir(tester, 'account-save');
    await tester.tap(enregistrer);
    await tester.pumpAndSettle();
    expect(serveur.corps['PATCH /v1/compte'], {'telephone': '+33612345678'});
    expect(serveur.telephoneNavigateur, '+33612345678');
    await voir(tester, 'account-phone');
    await tester.enterText(find.byKey(const Key('account-phone')), '');
    await tester.pump();
    await voir(tester, 'account-save');
    await tester.tap(enregistrer);
    await tester.pumpAndSettle();
    expect(serveur.corps['PATCH /v1/compte'], {'telephone': null});
    expect(serveur.telephoneNavigateur, isNull);

    // « Recevoir les SMS des navigations que je suis ».
    await voir(tester, 'account-receive-sms');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('account-receive-sms')));
    await tester.pumpAndSettle();
    expect(serveur.recevoirSms, isFalse);

    // « Quand je suis une navigation » : e-mail du début, notifications.
    await voir(tester, 'account-emails-start');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('account-emails-start')));
    await tester.pumpAndSettle();
    expect(serveur.emailsDebut, isFalse);
    await voir(tester, 'push-photo');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('push-photo')), findsOneWidget);
    await tester.tap(find.byKey(const Key('push-photo')));
    await tester.pumpAndSettle();
    expect(serveur.push, {'photo': false});

    // « Langue » en dernier : drapeau anglais (NL-D-255).
    await voir(tester, 'language-en');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('settings-language')), findsOneWidget);
    await tester.tap(find.byKey(const Key('language-en')));
    await tester.pumpAndSettle();
    expect(session.langue, 'en');
    expect(find.widgetWithText(AppBar, 'Settings'), findsOneWidget);
    expect(serveur.corps['PATCH /v1/compte'], {'langue': 'en'});

    // « Supprimer mon compte » ouvre l'écran de suppression.
    await voir(tester, 'account-delete');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('account-delete')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('delete-account-confirm')), findsOneWidget);
  });

  testWidgets('« Mes types de sortie » : un type ajouté se retire, sans '
      'suppression (RG-TYP-06, RG-PRM-01)', (tester) async {
    final (serveur, _) = await ouvrir(tester, const Locale('fr', 'FR'));
    await parametres(tester);
    await voir(tester, 'type-b1');
    await tester.pumpAndSettle();
    expect(find.text('Mes types de sortie'), findsOneWidget);
    expect(find.text('Alizé'), findsOneWidget);
    await tester.tap(find.byKey(const Key('type-remove-b1')));
    await tester.pumpAndSettle();
    expect(find.text('Retirer ce type ?'), findsOneWidget);
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(serveur.corps['PATCH /v1/bateaux/b1'], isNull);
    await tester.tap(find.byKey(const Key('type-remove-b1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('type-remove-confirm')));
    await tester.pumpAndSettle();
    expect(serveur.corps['PATCH /v1/bateaux/b1'], {'masque': true});
    expect(find.byKey(const Key('type-b1')), findsNothing);
    expect(serveur.appels, isNot(contains('DELETE /v1/bateaux/b1')));
  });

  testWidgets('« Rappel d\'arrêt » dans « Paramètres » : activé par défaut, se coupe (RG-SOR-09)', (tester) async {
    await ouvrir(tester, const Locale('fr', 'FR'));
    await parametres(tester);
    await voir(tester, 'stop-reminder');
    await tester.pumpAndSettle();
    Switch interrupteur() => tester.widget<Switch>(
      find.descendant(
        of: find.byKey(const Key('stop-reminder')),
        matching: find.byType(Switch),
      ),
    );
    expect(interrupteur().value, isTrue);
    await tester.tap(find.byKey(const Key('stop-reminder')));
    await tester.pumpAndSettle();
    expect(interrupteur().value, isFalse);
  });

  testWidgets('menu ⋮ en anglais : plus de « My account » (NL-D-252)', (
    tester,
  ) async {
    await ouvrir(tester, const Locale('en', 'US'));
    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    expect(find.text('My account'), findsNothing);
    expect(find.text('Settings'), findsOneWidget);
    // « Supprimer mon compte » reste aussi dans « Assistance ».
    await tester.tap(find.text('Help'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('assistance-delete-account')), findsOneWidget);
  });
}
