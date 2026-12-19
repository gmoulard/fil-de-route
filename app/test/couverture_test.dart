import 'package:flutter_test/flutter_test.dart';
import 'package:roadlink/depot/modeles.dart';
import 'package:roadlink/reel/suivi.dart';
import 'package:roadlink/screens/reglages_sortie.dart';
import 'package:roadlink/screens/suivi_reel.dart' show tronconsDeTrace;

/// Couverture du réseau mobile dans l'application (D-36, NL-RG-NAV-58,
/// NL-RG-NAV-59, NL-RG-PRM-10, NL-RG-PRM-11).
void main() {
  PositionGps p(double x, {bool retard = false}) => PositionGps(
    latitude: 45 + x,
    longitude: 6,
    heureAcquisition: DateTime(2026, 12, 19, 10),
    enRetard: retard,
  );

  test('les points arrivés en retard donnent un tronçon en pointillé', () {
    final t = tronconsDeTrace([
      p(0),
      p(.1),
      p(.2, retard: true),
      p(.3, retard: true),
      p(.4),
    ]);
    expect(t.map((e) => e.$2).toList(), [false, true, false]);
    expect(t[1].$1.length, 3);
  });

  test('enRetard de l\'événement passe à sa position', () {
    final e = EvenementSuivi.depuisJson({
      'id': 'e1',
      'type': 'position',
      'heureAcquisition': '2026-12-19T10:00:00Z',
      'position': {
        'latitude': 45.0,
        'longitude': 6.0,
        'heureAcquisition': '2026-12-19T10:00:00Z',
      },
      'enRetard': true,
    });
    expect(e!.position!.enRetard, isTrue);
  });

  test('contribution à la carte des trous : cochée par défaut', () {
    expect(
      ProfilNl.depuisJson({'email': 'a@b.c', 'nom': 'A'})!
          .contribuerTrousReseau,
      isTrue,
    );
    expect(
      ProfilNl.depuisJson({
        'email': 'a@b.c',
        'nom': 'A',
        'contribuerTrousReseau': false,
      })!.contribuerTrousReseau,
      isFalse,
    );
  });

  test('quatre opérateurs proposés', () {
    expect(operateursProposes.keys, ['orange', 'sfr', 'bouygues', 'free']);
  });
}
