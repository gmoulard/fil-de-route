import '../depot/modeles.dart';

/// Totaux d'un groupe de sorties terminées (RG-BOK-03, D-61).
class TotauxBook {
  const TotauxBook({this.nombre = 0, this.metres = 0, this.minutes = 0});
  final int nombre;
  final double metres;
  final int minutes;

  TotauxBook plus(ResumeNavigation n) => TotauxBook(
    nombre: nombre + 1,
    metres: metres + (n.distanceMetres ?? 0),
    minutes: minutes + (n.dureeMinutes ?? 0),
  );
  String get kilometres => (metres / 1000).toStringAsFixed(1);
}

/// Statistiques du book : sorties terminées du voyageur, au total, par année
/// et par type de sortie (RG-BOK-03). Le dénivelé attend le service
/// d'altitude (D-53, TODO-4.7).
class StatistiquesBook {
  StatistiquesBook(Iterable<ResumeNavigation> sorties) {
    for (final n in sorties) {
      if (n.enCours || n.commeAmi) continue;
      total = total.plus(n);
      parAnnee.update(
        n.debut.year,
        (t) => t.plus(n),
        ifAbsent: () => const TotauxBook().plus(n),
      );
      parType.update(
        n.bateauNom ?? '',
        (t) => t.plus(n),
        ifAbsent: () => const TotauxBook().plus(n),
      );
    }
  }
  TotauxBook total = const TotauxBook();
  final Map<int, TotauxBook> parAnnee = {};
  final Map<String, TotauxBook> parType = {};
}
