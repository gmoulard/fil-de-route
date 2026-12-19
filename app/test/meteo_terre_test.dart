import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:roadlink/l10n/app_localizations.dart';
import 'package:roadlink/reel/conduite.dart';
import 'package:roadlink/screens/navigation_reel.dart';

void main() {
  test(
    'météo de terre : vent en km/h, température et pluie (RG-SOR-16)',
    () async {
      final m = MeteoSortie.depuisJson(
        vent: {'vitesseNoeuds': 10.0},
        meteoTerre: {
          'temperatureCelsius': 12.5,
          'pluieMmHeure': 0.4,
          'heurePrevision': '2026-12-19T10:00:00Z',
        },
      )!;
      expect(m.ventKmh, closeTo(18.52, 0.001));
      final fr = await AppLocalizations.delegate.load(const Locale('fr'));
      expect(ligneMeteo(fr, m), 'Vent 19 km/h · 12,5 °C · Pluie 0,4 mm/h');
      final en = await AppLocalizations.delegate.load(const Locale('en'));
      expect(ligneMeteo(en, m), 'Wind 19 km/h · 12.5 °C · Rain 0.4 mm/h');
      // Valeurs absentes : seulement celles qui existent ; rien sans relevé.
      final t = MeteoSortie.depuisJson(
        meteoTerre: {
          'temperatureCelsius': -1.0,
          'heurePrevision': '2026-12-19T10:00:00Z',
        },
      )!;
      expect(ligneMeteo(fr, m.avec(t)), contains('-1,0 °C'));
      expect(ligneMeteo(fr, t), '-1,0 °C');
      expect(MeteoSortie.depuisJson(), isNull);
      expect(ligneMeteo(fr, null), isNull);
      // Gardée sur le téléphone.
      final relue = MeteoSortie.depuisJsonLocal(m.versJson())!;
      expect(relue.temperature, 12.5);
      expect(relue.ventKmh, closeTo(18.52, 0.001));
    },
  );
}
