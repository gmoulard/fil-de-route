import 'package:flutter_test/flutter_test.dart';
import 'package:roadlink/depot/modeles.dart';
import 'package:roadlink/reel/statistiques_book.dart';

ResumeNavigation n(
  String id,
  String type,
  DateTime d,
  double m,
  int min, {
  bool cours = false,
  bool ami = false,
}) => ResumeNavigation(
  id: id,
  nom: id,
  enCours: cours,
  debut: d,
  bateauNom: type,
  distanceMetres: m,
  dureeMinutes: min,
  commeAmi: ami,
);

void main() {
  test('statistiques par année et par type, sorties terminées du compte', () {
    final s = StatistiquesBook([
      n('a', 'Vélo', DateTime(2026, 5, 1), 12000, 60),
      n('b', 'Vélo', DateTime(2025, 5, 1), 8000, 30),
      n('c', 'Marche', DateTime(2026, 6, 1), 3000, 45),
      n('d', 'Marche', DateTime(2026, 6, 2), 9000, 45, cours: true),
      n('e', 'Marche', DateTime(2026, 6, 3), 9000, 45, ami: true),
    ]);
    expect(s.total.nombre, 3);
    expect(s.total.kilometres, '23.0');
    expect(s.total.minutes, 135);
    expect(s.parAnnee[2026]!.nombre, 2);
    expect(s.parType['Vélo']!.kilometres, '20.0');
  });
}
