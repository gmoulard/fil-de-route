import 'package:flutter_test/flutter_test.dart';

import 'dart:ui';

import 'package:roadlink/l10n/app_localizations.dart';
import 'package:roadlink/screens/navigation_reel.dart';

void main() {
  test(
    'types de base traduits à l\'affichage, identité inchangée (D-68)',
    () async {
      final en = await AppLocalizations.delegate.load(const Locale('en'));
      final de = await AppLocalizations.delegate.load(const Locale('de'));
      expect(nomTypeAffiche(en, 'Vélo'), 'Bike ride');
      expect(nomTypeAffiche(en, 'balade'), 'Walk');
      expect(nomTypeAffiche(de, 'Marche'), 'Wanderung');
      expect(nomTypeAffiche(en, 'Alizé'), 'Alizé');
      expect(cleType('Vélo'), 'velo');
    },
  );
}
