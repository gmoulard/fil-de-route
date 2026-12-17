import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fil_de_route/l10n/app_localizations.dart';
import 'package:fil_de_route/theme.dart';

/// Palette unique des boutons (NL-D-207, docs/05-identite-marque.md §15
/// « Boutons ») : thème clair en turquoise (action et choisi en turquoise
/// foncé, non choisi en turquoise clair ; NL-D-232 annulée par NL-D-243), thème
/// sombre de NL-D-235 ; le bleu des
/// liens n'est jamais celui d'un bouton.
/// Rapport de contraste WCAG 2.1 entre deux couleurs opaques.
double contraste(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  // TODO-5.3 : contrastes AA (4,5:1) des couleurs de la charte
  // (docs/05-identite-marque.md §4) pour le texte et les boutons.
  test('contrastes AA de la charte', () {
    for (final (texte, fond) in [
      (NlColors.encre, NlColors.neige),
      (NlColors.encre, NlColors.lichen),
      (NlColors.encre, NlColors.ciel),
      (NlColors.encreDouce, NlColors.neige),
      (NlColors.encreDouce, NlColors.lichen),
      (NlColors.foret, NlColors.neige),
      (NlColors.white, NlColors.vertSapin),
      (NlColors.encre, NlColors.filJaune),
      (NlColors.white, NlColors.alert),
      // Thème sombre (D-35).
      (NlColors.inkDark, NlColors.skyDark),
      (NlColors.inkDark, NlColors.surfaceDark),
      (NlColors.ink2Dark, NlColors.skyDark),
      (NlColors.ink2Dark, NlColors.surfaceDark),
      (NlColors.accentDark, NlColors.skyDark),
      (NlColors.onAccentDark, NlColors.buttonDark),
      (NlColors.onChoiceDark, NlColors.choiceDark),
      (NlColors.alertDark, NlColors.skyDark),
    ]) {
      expect(contraste(texte, fond), greaterThanOrEqualTo(4.5),
          reason: '$texte sur $fond');
    }
  });

  const choisi = {WidgetState.selected};
  const rien = <WidgetState>{};

  for (final (luminosite, action, surAction, choix, surChoix) in [
    (
      Brightness.light,
      const Color(0xFF173B2D),
      const Color(0xFFFFFFFF),
      const Color(0xFFDCE7E0),
      const Color(0xFF14231C),
    ),
    (
      Brightness.dark,
      const Color(0xFFFFC61A),
      const Color(0xFF14231C),
      const Color(0xFF1D4234),
      const Color(0xFFF1F5F2),
    ),
  ]) {
    test('boutons de la vraie application, thème $luminosite', () {
      final t = nlTheme(luminosite, reel: true);
      final plein = t.filledButtonTheme.style!;
      expect(plein.backgroundColor!.resolve(rien), action);
      expect(plein.foregroundColor!.resolve(rien), surAction);
      final contour = t.outlinedButtonTheme.style!;
      expect(contour.backgroundColor!.resolve(rien), choix);
      expect(contour.foregroundColor!.resolve(rien), surChoix);
      expect(t.textButtonTheme.style!.foregroundColor!.resolve(rien), action);
      expect(
        t.elevatedButtonTheme.style!.backgroundColor!.resolve(rien),
        action,
      );
      final segments = t.segmentedButtonTheme.style!;
      expect(segments.backgroundColor!.resolve(choisi), action);
      expect(segments.foregroundColor!.resolve(choisi), surAction);
      expect(segments.backgroundColor!.resolve(rien), choix);
      expect(segments.foregroundColor!.resolve(rien), surChoix);
      expect(t.chipTheme.color!.resolve(choisi), action);
      expect(t.chipTheme.color!.resolve(rien), choix);
      for (final c in [action, choix]) {
        expect(c, isNot(NlColors.accent));
      }
    });

    // NL-TODO-5.21 : étiquette flottante lisible hors du fond du champ.
    testWidgets('étiquette flottante sur fond de champ, thème $luminosite', (
      tester,
    ) async {
      final t = nlTheme(luminosite, reel: true);
      await tester.pumpWidget(
        MaterialApp(
          theme: t,
          home: Scaffold(
            body: TextField(
              controller: TextEditingController(text: '2'),
              decoration: const InputDecoration(
                labelText: 'Personnes à bord',
                border: OutlineInputBorder(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final style = DefaultTextStyle.of(
        tester.element(find.text('Personnes à bord')),
      ).style;
      expect(style.backgroundColor, t.colorScheme.surface);
      expect(style.color, t.colorScheme.onSurface);
      expect(style.fontWeight, FontWeight.w700);
    });
  }

  // NL-D-325 : tous les boutons de la vraie application à la même taille de
  // police, SOS et PAN compris.
  for (final luminosite in Brightness.values) {
    test('même taille de police pour tous les boutons, $luminosite', () {
      final t = nlTheme(luminosite, reel: true);
      double? taille(ButtonStyle? s) => s?.textStyle?.resolve(rien)?.fontSize;
      expect(taille(t.filledButtonTheme.style), kTaillePoliceBouton);
      expect(taille(t.outlinedButtonTheme.style), kTaillePoliceBouton);
      expect(taille(t.textButtonTheme.style), kTaillePoliceBouton);
      expect(taille(t.elevatedButtonTheme.style), kTaillePoliceBouton);
      expect(taille(t.segmentedButtonTheme.style), kTaillePoliceBouton);
      expect(
        t.floatingActionButtonTheme.extendedTextStyle?.fontSize,
        kTaillePoliceBouton,
      );
    });
  }

  testWidgets('SOS à la taille des autres boutons (NL-D-325)', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: nlTheme(Brightness.light, reel: true),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('fr'),
        home: Scaffold(
          body: Column(
            children: [
              SosButton(onPressed: () {}),
            ],
          ),
        ),
      ),
    );
    for (final libelle in ['SOS - Mayday']) {
      final style = DefaultTextStyle.of(
        tester.element(find.text(libelle)),
      ).style;
      expect(style.fontSize, kTaillePoliceBouton);
    }
  });
}
