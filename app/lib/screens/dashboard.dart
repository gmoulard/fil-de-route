import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' show LatLng;

import '../data.dart';
import '../reel/tuiles_prechargement.dart';
import '../theme.dart';
import 'suivi_reel.dart' show fondsEnCache;

/// Carte simplifiée du tracé, sans fond cartographique (navigation sans point).
class TrackMap extends StatelessWidget {
  const TrackMap({super.key, required this.voyage});
  final Voyage voyage;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: CustomPaint(painter: _TrackPainter(voyage)),
    );
  }
}

class _TrackPainter extends CustomPainter {
  _TrackPainter(this.v) : count = v.track.length;
  final Voyage v;
  final int count;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFDCEFF3),
    );
    final grid = Paint()
      ..color = const Color(0xFFB9DCE3)
      ..strokeWidth = 1;
    for (var i = 1; i < 6; i++) {
      canvas.drawLine(
        Offset(size.width * i / 6, 0),
        Offset(size.width * i / 6, size.height),
        grid,
      );
      canvas.drawLine(
        Offset(0, size.height * i / 6),
        Offset(size.width, size.height * i / 6),
        grid,
      );
    }
    final t = v.track;
    if (t.isEmpty) return;
    var minLat = t.map((p) => p.lat).reduce(min),
        maxLat = t.map((p) => p.lat).reduce(max);
    var minLon = t.map((p) => p.lon).reduce(min),
        maxLon = t.map((p) => p.lon).reduce(max);
    final span = max(max(maxLat - minLat, maxLon - minLon), 0.01) * 1.3;
    final cLat = (minLat + maxLat) / 2, cLon = (minLon + maxLon) / 2;
    Offset at(Position p) => Offset(
      size.width / 2 + (p.lon - cLon) / span * size.width,
      size.height / 2 - (p.lat - cLat) / span * size.height,
    );
    final path = Path()..moveTo(at(t.first).dx, at(t.first).dy);
    for (final p in t.skip(1)) {
      path.lineTo(at(p).dx, at(p).dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = NlColors.navy
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round,
    );
    for (final p in t) {
      canvas.drawCircle(at(p), 3, Paint()..color = NlColors.teal);
    }
    canvas.drawCircle(at(t.first), 7, Paint()..color = NlColors.navy);
    canvas.drawCircle(
      at(t.last),
      9,
      Paint()..color = v.inProgress ? NlColors.alert : NlColors.teal,
    );
    canvas.drawCircle(at(t.last), 4, Paint()..color = NlColors.white);
  }

  @override
  bool shouldRepaint(covariant _TrackPainter old) =>
      old.v != v || old.count != count;
}

/// Carte de la page d'une navigation : fond OpenStreetMap et balisage
/// OpenSeaMap, avec leurs mentions de source (NL-RG-NAV-29). Données du SHOM : NL-D-354.
class SeaMap extends StatelessWidget {
  const SeaMap({super.key, required this.voyage});
  final Voyage voyage;

  /// Les tests désactivent les tuiles (aucun accès réseau) : seul le tracé est dessiné.
  static bool tilesEnabled = true;

  @override
  Widget build(BuildContext context) {
    final pts = [for (final p in voyage.track) LatLng(p.lat, p.lon)];
    if (pts.isEmpty) return TrackMap(voyage: voyage);
    final bounds = LatLngBounds.fromPoints(
      pts.length == 1 ? [pts.first, pts.first] : pts,
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: FlutterMap(
        options: MapOptions(
          initialCameraFit: CameraFit.bounds(
            bounds: bounds,
            padding: const EdgeInsets.all(36),
            maxZoom: 14,
          ),
          backgroundColor: const Color(0xFFDCEFF8),
        ),
        children: [
          if (tilesEnabled) ...[
            TileLayer(
              urlTemplate: modeleFondCarte,
              tileProvider: fondsEnCache(),
              userAgentPackageName: 'org.moulard.roadlink',
            ),
          ],
          PolylineLayer(
            polylines: [
              Polyline(points: pts, strokeWidth: 3.5, color: NlColors.ink),
            ],
          ),
          MarkerLayer(
            markers: [
              Marker(
                point: pts.first,
                width: 16,
                height: 16,
                child: const _Dot(color: NlColors.ink),
              ),
              Marker(
                point: pts.last,
                width: 22,
                height: 22,
                child: _Dot(
                  color: voyage.inProgress ? NlColors.alert : NlColors.accent,
                  ring: true,
                ),
              ),
            ],
          ),
          const Align(
            alignment: Alignment.bottomRight,
            child: Padding(
              padding: EdgeInsets.all(6),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Color(0xCCFFFFFF),
                  borderRadius: BorderRadius.all(Radius.circular(6)),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  child: Text(
                    '© OpenStreetMap · © OpenSeaMap',
                    style: TextStyle(fontSize: 10, color: NlColors.ink),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color, this.ring = false});
  final Color color;
  final bool ring;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: color,
      shape: BoxShape.circle,
      border: ring ? Border.all(color: NlColors.white, width: 4) : null,
    ),
  );
}
