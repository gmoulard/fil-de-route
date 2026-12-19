import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

import '../depot/depot.dart';
import '../l10n/app_localizations.dart';
import '../reel/depot_reel.dart';
import '../reel/traces_book.dart';
import '../reel/tuiles_prechargement.dart';
import '../theme.dart';
import 'dashboard.dart' show SeaMap;
import 'suivi_reel.dart' show MentionCarte, fondsEnCache;

/// Carte générale du book (RG-BOK-02, D-65) : tous les tracés des sorties
/// terminées du compte sur une seule carte, demandés au serveur en une
/// requête par page (`GET /v1/navigations/traces`). Sans réseau, fond uni
/// (RG-CAR-02).
class CarteGeneraleBookScreen extends StatefulWidget {
  const CarteGeneraleBookScreen({super.key});

  @override
  State<CarteGeneraleBookScreen> createState() =>
      _CarteGeneraleBookScreenState();
}

class _CarteGeneraleBookScreenState extends State<CarteGeneraleBookScreen> {
  Future<List<TraceBook>>? _traces;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final d = DepotScope.of(context);
    _traces ??= d is DepotReel
        ? chargerTracesBook(d.api)
        : Future.value(const <TraceBook>[]);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.bookMap)),
      body: FutureBuilder<List<TraceBook>>(
        future: _traces,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(l.bookMapError, key: const Key('book-map-error')),
              ),
            );
          }
          final traces = snap.data!;
          if (traces.isEmpty) {
            return Center(
              child: Text(l.bookMapEmpty, key: const Key('book-map-empty')),
            );
          }
          final tous = [for (final t in traces) ...t.points];
          return FlutterMap(
            key: const Key('book-map'),
            options: MapOptions(
              initialCameraFit: CameraFit.bounds(
                bounds: LatLngBounds.fromPoints(
                  tous.length == 1 ? [tous.first, tous.first] : tous,
                ),
                padding: const EdgeInsets.all(36),
                maxZoom: 14,
              ),
              backgroundColor: const Color(0xFFDCEFF8),
            ),
            children: [
              if (SeaMap.tilesEnabled)
                TileLayer(
                  urlTemplate: modeleFondCarte,
                  tileProvider: fondsEnCache(),
                  userAgentPackageName: 'org.moulard.roadlink',
                ),
              PolylineLayer(
                polylines: [
                  for (final t in traces)
                    Polyline(
                      points: t.points,
                      strokeWidth: 3,
                      color: NlColors.foret,
                    ),
                ],
              ),
              const MentionCarte(),
            ],
          );
        },
      ),
    );
  }
}
