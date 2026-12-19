import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:roadlink/l10n/app_localizations.dart';
import 'package:roadlink/screens/suivi_reel.dart';

void main() {
  test(
    '« Tout va bien » dans le logbook : texte traduit, pas le type brut',
    () async {
      for (final code in ['fr', 'en', 'es', 'it', 'de']) {
        final l = await AppLocalizations.delegate.load(Locale(code));
        final (_, titre) = iconeTitreEvenement(l, 'tout_va_bien');
        expect(titre, isNot('tout_va_bien'), reason: code);
      }
    },
  );
}
