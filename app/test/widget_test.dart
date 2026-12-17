import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadlink/data.dart';
import 'package:roadlink/l10n/app_localizations.dart';

/// Textes de `lib/data.dart`. Les essais d'écran de la démonstration héritée de
/// NautiLink sont retirés avec elle (RG-APP-07) ; les écrans de la vraie
/// application ont leurs essais sur un faux serveur.
void main() {
  test('fréquences de 15 minutes à 10 jours (NL-RG-NAV-05, NL-D-310)', () {
    final l = lookupAppLocalizations(const Locale('fr'));
    expect(frequencies.map((f) => frequencyLabel(l, f)).toList(), [
      '15 minutes',
      '30 minutes',
      '1 heure',
      '2 heures',
      '3 heures',
      '6 heures',
      '12 heures',
      '1 jour',
      '2 jours',
      '10 jours',
    ]);
  });

  test(
    'textes de data.dart traduits : fréquences, événements (NL-TODO-9.2)',
    () {
      final en = lookupAppLocalizations(const Locale('en'));
      expect(frequencyLabel(en, 60), '1 hour');
      expect(frequencyLabel(en, 14400), '10 days');
      expect(
        LogEvent(EventKind.start, DateTime.now(), frequency: 30).details(en),
        'Frequency: 30 minutes',
      );
      expect(smsTypeLabel(en, SmsType.note), 'Written notes');
    },
  );
}
