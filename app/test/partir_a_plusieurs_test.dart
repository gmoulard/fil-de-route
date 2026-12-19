import 'package:flutter_test/flutter_test.dart';
import 'package:roadlink/reel/suivi.dart';

void main() {
  // RG-GRP-02 : chaque ligne d'une aventure à plusieurs porte son auteur.
  test('auteur d\'une ligne lu, absent pour le navigateur', () {
    final base = {
      'id': 'a',
      'type': 'note',
      'heureAcquisition': '2026-12-19T10:00:00Z',
    };
    expect(
      EvenementSuivi.depuisJson({...base, 'auteur': 'Léa'})!.auteur,
      'Léa',
    );
    expect(EvenementSuivi.depuisJson(base)!.auteur, isNull);
  });
}
