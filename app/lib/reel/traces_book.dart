import 'package:latlong2/latlong.dart' show LatLng;

import 'api.dart';

/// Tracé simplifié d'une sortie terminée, pour la carte générale du book
/// (RG-BOK-02, D-65) : `GET /v1/navigations/traces`.
class TraceBook {
  const TraceBook({required this.id, required this.nom, required this.points});
  final String id;
  final String nom;
  final List<LatLng> points;

  static TraceBook? depuisJson(Object? j) {
    if (j is! Map || j['id'] is! String) return null;
    final pts = <LatLng>[];
    for (final p in (j['points'] as List?) ?? const []) {
      if (p is Map && p['latitude'] is num && p['longitude'] is num) {
        pts.add(
          LatLng(
            (p['latitude'] as num).toDouble(),
            (p['longitude'] as num).toDouble(),
          ),
        );
      }
    }
    return TraceBook(
      id: j['id'] as String,
      nom: (j['nom'] as String?) ?? '',
      points: pts,
    );
  }
}

/// Lit toutes les pages de tracés du compte (50 par page, `curseur`), les
/// sorties du voyageur seulement ; une seule requête par page, jamais une par
/// sortie.
Future<List<TraceBook>> chargerTracesBook(ClientApi api) async {
  final traces = <TraceBook>[];
  String? curseur;
  do {
    final r = await api.appelObjet(
      'GET',
      '/v1/navigations/traces',
      parametres: {
        'application': 'fil_de_route',
        'role': 'navigateur',
        'curseur': ?curseur,
      },
    );
    for (final t in (r['traces'] as List?) ?? const []) {
      final trace = TraceBook.depuisJson(t);
      if (trace != null && trace.points.isNotEmpty) traces.add(trace);
    }
    curseur = r['curseurSuivant'] as String?;
  } while (curseur != null && curseur.isNotEmpty);
  return traces;
}
