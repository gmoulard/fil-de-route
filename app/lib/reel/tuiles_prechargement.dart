import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;

import '../config.dart';

/// Fond de carte de l'application mobile (RG-CAR-05, D-74 ; reprise de
/// NL-RG-PRM-13, NL-D-445, NL-D-446, NL-D-450) : dalles OpenStreetMap prises
/// au serveur commun (relais de NautiLink), gardées sur le téléphone sans
/// limite de temps, préchargées au démarrage à [rayonPrechargementKm]
/// autour de la position actuelle, au zoom le plus précis
/// ([zoomMaxPrechargement]), en arrière-plan, quand elles manquent au cache
/// ou n'y sont plus fraîches (demande conditionnelle : le serveur ne
/// renvoie que ce qui a changé).

/// Taille maximale du cache des fonds de carte, en Mo (RG-CAR-05, D-74) :
/// lue dans « Paramètres » au démarrage de l'application.
int tailleCacheCarteMo = tailleCacheCarteParDefautMo;
const tailleCacheCarteParDefautMo = 500;

/// Tailles proposées dans « Paramètres ».
const taillesCacheCarteMo = [100, 250, 500, 1000, 2000];

/// Cache disque des fonds de carte (RG-CAR-05, D-74) : les dalles sont
/// gardées sans limite de temps, les moins récemment écrites sortent
/// quand la taille maximale est dépassée (au démarrage suivant) ; une
/// dalle de plus de 30 jours est redemandée au serveur quand le réseau
/// est là, et reste affichée sans réseau. Sur le Web, rien : c'est le
/// cache du navigateur.
MapCachingProvider? cacheCarte() => kIsWeb
    ? null
    : BuiltInMapCachingProvider.getOrCreateInstance(
        overrideFreshAge: const Duration(days: 30),
        maxCacheSize: tailleCacheCarteMo * 1024 * 1024,
      );

/// Q-87 (non tranchée) : 5 milles de NautiLink (9,26 km), en kilomètres.
const rayonPrechargementKm = 9.26;
const zoomMinPrechargement = 14;
const zoomMaxPrechargement = 14;

/// Racine du serveur commun, qui relaie les dalles de carte (NL-D-446,
/// NL-RG-NAV-69) : demande directe à OpenStreetMap seulement en secours.
final racineCarte = kApiUrl.replaceFirst(RegExp(r'/api$'), '');

/// Fond OpenStreetMap relayé par le serveur ; pas de balisage marin
/// (RG-CAR-01).
final modeleFondCarte = '$racineCarte/dalles/osm/{z}/{x}/{y}.png';

/// Fonds de carte de l'application (mêmes adresses que les cartes).
final modelesFondsCarte = [modeleFondCarte];

/// En-tête des demandes, le même que les cartes (`userAgentPackageName`).
const agentCarte = 'flutter_map (org.moulard.roadlink)';

int _dalleX(double lon, int z) =>
    ((lon + 180) / 360 * (1 << z)).floor().clamp(0, (1 << z) - 1);

int _dalleY(double lat, int z) {
  final r = lat.clamp(-85.0, 85.0) * pi / 180;
  return ((1 - log(tan(r) + 1 / cos(r)) / pi) / 2 * (1 << z)).floor().clamp(
    0,
    (1 << z) - 1,
  );
}

/// Dalles (zoom, x, y) qui couvrent le carré de [km] autour du point.
List<(int, int, int)> dallesAutour(
  double latitude,
  double longitude, {
  double km = rayonPrechargementKm,
  int zoomMin = zoomMinPrechargement,
  int zoomMax = zoomMaxPrechargement,
}) {
  final dLat = km / 111.32;
  final dLon = km / 111.32 / max(cos(latitude * pi / 180), 0.05);
  return [
    for (var z = zoomMin; z <= zoomMax; z++)
      for (
        var x = _dalleX(longitude - dLon, z);
        x <= _dalleX(longitude + dLon, z);
        x++
      )
        for (
          var y = _dalleY(latitude + dLat, z);
          y <= _dalleY(latitude - dLat, z);
          y++
        )
          (z, x, y),
  ];
}

/// Télécharge, [simultanes] à la fois, les dalles autour du point qui
/// manquent à [cache] ou n'y sont plus fraîches ; rend le nombre de dalles
/// écrites. Une erreur (pas de réseau, serveur) passe à la suivante.
Future<int> prechargerTuiles({
  required double latitude,
  required double longitude,
  required MapCachingProvider cache,
  required http.Client client,
  int simultanes = 2,
}) async {
  if (!cache.isSupported) return 0;
  final adresses = [
    for (final m in modelesFondsCarte)
      for (final (z, x, y) in dallesAutour(latitude, longitude))
        m
            .replaceFirst('{z}', '$z')
            .replaceFirst('{x}', '$x')
            .replaceFirst('{y}', '$y'),
  ];
  var suivante = 0, ecrites = 0;
  Future<void> travailler() async {
    while (suivante < adresses.length) {
      if (await _une(adresses[suivante++], cache, client)) ecrites++;
    }
  }

  await Future.wait([for (var i = 0; i < simultanes; i++) travailler()]);
  return ecrites;
}

/// Date au format des en-têtes HTTP (RFC 7231), sans `dart:io`, absent du
/// Web.
String dateHttp(DateTime d) {
  final u = d.toUtc();
  const jours = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  const mois = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  String n(int v) => v.toString().padLeft(2, '0');
  return '${jours[u.weekday - 1]}, ${n(u.day)} ${mois[u.month - 1]} ${u.year} '
      '${n(u.hour)}:${n(u.minute)}:${n(u.second)} GMT';
}

Future<bool> _une(
  String adresse,
  MapCachingProvider cache,
  http.Client client,
) async {
  try {
    CachedMapTile? gardee;
    try {
      gardee = await cache.getTile(adresse);
    } catch (_) {
      gardee = null;
    }
    if (gardee != null && !gardee.metadata.isStale) return false;
    final r = await client
        .get(
          Uri.parse(adresse),
          headers: {
            'User-Agent': agentCarte,
            'If-None-Match': ?gardee?.metadata.etag,
            if (gardee?.metadata.lastModified case final d?)
              'If-Modified-Since': dateHttp(d),
          },
        )
        .timeout(const Duration(seconds: 30));
    CachedMapTileMetadata meta;
    try {
      meta = CachedMapTileMetadata.fromHttpHeaders(r.headers);
    } catch (_) {
      // En-têtes incomplets (sans date) : fraîche 7 jours.
      meta = CachedMapTileMetadata(
        staleAt: DateTime.timestamp().add(const Duration(days: 7)),
        lastModified: null,
        etag: r.headers['etag'],
      );
    }
    if (r.statusCode == 304 && gardee != null) {
      await cache.putTile(url: adresse, metadata: meta);
      return true;
    }
    if (r.statusCode != 200 || r.bodyBytes.isEmpty) return false;
    await cache.putTile(url: adresse, metadata: meta, bytes: r.bodyBytes);
    return true;
  } catch (_) {
    return false;
  }
}

/// Adresse directe chez OpenStreetMap d'une dalle relayée par le serveur
/// (NL-D-450) ; `null` pour toute autre adresse.
String? adresseDirecteDalle(String adresse) {
  final m = RegExp(r'/dalles/osm/(\d+)/(\d+)/(\d+)\.png$').firstMatch(adresse);
  if (m == null) return null;
  return 'https://tile.openstreetmap.org/${m[1]}/${m[2]}/${m[3]}.png';
}

/// Client des cartes de l'application mobile (NL-D-450, RG-CAR-05) : demande
/// la dalle au serveur commun ; quand il la refuse (503, plafond) ou ne
/// répond pas, la télécharge directement chez OpenStreetMap,
/// en s'identifiant. La dalle ainsi obtenue va dans le cache du téléphone
/// (sous l'adresse du serveur) et n'est jamais envoyée au serveur. Le
/// préchargement n'utilise pas ce client : il passe par le serveur seul.
class ClientDallesSecours extends http.BaseClient {
  ClientDallesSecours([http.Client? interne])
    : _interne = interne ?? http.Client();
  final http.Client _interne;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final directe = adresseDirecteDalle(request.url.toString());
    if (directe == null || request is! http.Request) {
      return _interne.send(request);
    }
    try {
      final r = await _interne
          .send(_copie(request, request.url))
          .timeout(const Duration(seconds: 15));
      if (r.statusCode < 500) return r;
      await r.stream.drain<void>();
    } catch (_) {}
    return _interne.send(_copie(request, Uri.parse(directe)));
  }

  http.Request _copie(http.Request r, Uri url) => http.Request(r.method, url)
    ..headers.addAll(r.headers)
    ..headers['User-Agent'] = agentDirect
    ..bodyBytes = r.bodyBytes;

  @override
  void close() => _interne.close();
}

/// Identification de Roadlink auprès d'OpenStreetMap (NL-D-450) ; contact à
/// confirmer (Q-88).
const agentDirect = 'Roadlink/1.0 (+https://nautilink.org; $agentCarte)';
