import 'dart:math';

import 'package:intl/intl.dart';

import 'l10n/app_localizations.dart';

/// Données d'exemple et état du prototype. Rien n'est envoyé : chaque
/// « envoi » est simulé et seulement ajouté au journal (NL-D-57).

class Boat {
  const Boat({
    required this.name,
    required this.type,
    required this.length,
    required this.registration,
    required this.homePort,
  });
  final String name;
  final String type;
  final String length;
  final String registration;
  final String homePort;
}

class Contact {
  Contact({
    required this.name,
    this.phone,
    this.email,
    this.follower = true,
    bool sos = true,
  }) : sos = sos && phone != null;
  String name;
  String? phone;
  String? email;
  bool follower;
  bool sos; // NL-RG-CTC-05 : SMS SOS seulement avec un numéro.
}

class Position {
  const Position(this.lat, this.lon, this.time);
  final double lat;
  final double lon;
  final DateTime time;

  String get text => '${_dms(lat, 'N', 'S')}, ${_dms(lon, 'E', 'W')}';

  static String _dms(double v, String pos, String neg) {
    final a = v.abs();
    final d = a.floor();
    final m = (a - d) * 60;
    return '$d° ${m.toStringAsFixed(2)}\' ${v >= 0 ? pos : neg}';
  }
}

enum EventKind {
  start,
  autoPosition,
  manualPosition,
  note,
  photo,
  voice,
  sos,
  end,
}

class LogEvent {
  LogEvent(this.kind, this.time, {this.text, this.position, this.frequency});
  final EventKind kind;
  final DateTime time;
  final String? text;
  final Position? position;

  /// Fréquence choisie, pour l'événement de début (NL-RG-NAV-05).
  final int? frequency;

  /// Libellé du type d'événement, dans la langue de l'interface.
  String label(AppLocalizations l) => switch (kind) {
    EventKind.start => l.eventStart,
    EventKind.autoPosition => l.eventAutoPosition,
    EventKind.manualPosition => l.eventManualPosition,
    EventKind.note => l.eventNote,
    EventKind.photo => l.eventPhoto,
    EventKind.voice => l.eventVoice,
    EventKind.sos => l.eventSos,
    EventKind.end => l.eventEnd,
  };

  /// Détail affiché sous le libellé : texte saisi, ou fréquence du début.
  String? details(AppLocalizations l) => frequency != null
      ? l.eventFrequency(frequencyLabel(l, frequency!))
      : text;
}

class Voyage {
  Voyage({
    required this.name,
    required this.boat,
    required this.start,
    this.end,
    this.destination,
    this.navigator,
    this.asFollower = false,
    this.personsOnBoard = 1,
    this.weatherStart,
    this.weatherEnd,
    Set<String>? alerted,
    List<Position>? track,
    List<LogEvent>? log,
  }) : alerted = alerted ?? {},
       track = track ?? [],
       log = log ?? [];
  String name;
  final Boat boat;
  final DateTime start;
  DateTime? end;
  String? destination;
  final String? navigator; // null : le navigateur est l'utilisateur lui-même
  final bool asFollower;
  final int personsOnBoard; // NL-RG-NAV-27
  String? weatherStart; // NL-RG-NAV-28
  String? weatherEnd;
  final Set<String> alerted; // noms des contacts alertés (NL-RG-NAV-25)
  final List<Position> track;
  final List<LogEvent> log;

  bool get inProgress => end == null;
  Duration get duration => (end ?? DateTime.now()).difference(start);

  double get distanceNm {
    var total = 0.0;
    for (var i = 1; i < track.length; i++) {
      total += _haversineNm(track[i - 1], track[i]);
    }
    return total;
  }

  static double distanceMeters(Position a, Position b) =>
      _haversineNm(a, b) * 1852;

  static double _haversineNm(Position a, Position b) {
    const r = 3440.065; // rayon de la Terre en milles nautiques
    double rad(double d) => d * pi / 180;
    final dLat = rad(b.lat - a.lat);
    final dLon = rad(b.lon - a.lon);
    final h =
        pow(sin(dLat / 2), 2) +
        cos(rad(a.lat)) * cos(rad(b.lat)) * pow(sin(dLon / 2), 2);
    return 2 * r * asin(sqrt(h));
  }
}

String fmtDuration(AppLocalizations l, Duration d) {
  final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return d.inHours > 0 ? l.durationHoursMinutes(d.inHours, m) : '$m:$s';
}

/// Durée en heures et minutes, « 0 h 01 min » sous l'heure : temps consommé
/// et disponible de « Offre et abonnement » (NL-RG-ECO-09), dans le même format.
String fmtHeuresMinutes(AppLocalizations l, Duration d) {
  final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
  return l.durationHoursMinutes(d.inHours, m);
}

/// Chronomètre de la sortie en cours, sans zéros non significatifs
/// (TODO-5.21, NL-D-441) : « 57 », « 4:05 », « 1:02:03 ».
String fmtChrono(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes.remainder(60);
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  if (h > 0) return '$h:${m.toString().padLeft(2, '0')}:$s';
  if (m > 0) return '$m:$s';
  return '${d.inSeconds.remainder(60)}';
}

/// Distance du chronomètre en kilomètres (TODO-5.21, RG-BOK-03), au
/// dixième, sans décimale nulle, virgule ou point selon la langue.
String fmtKmChrono(AppLocalizations l, double metres) {
  final v = (metres / 100).round() / 10;
  var n = v == v.truncateToDouble()
      ? v.toStringAsFixed(0)
      : v.toStringAsFixed(1);
  if (!l.localeName.startsWith('en')) n = n.replaceAll('.', ',');
  return l.distanceKm(n);
}

String fmtClock(Duration d) {
  final h = d.inHours.toString().padLeft(2, '0');
  final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$h:$m:$s';
}

/// Date et heure, au format de la langue de l'interface.
String fmtDate(AppLocalizations l, DateTime t) =>
    l.dateTime(DateFormat.yMMMd(l.localeName).format(t), fmtTime(t));

String fmtTime(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

/// Minutes entre deux positions automatiques de la vraie application, la
/// même pour toutes les navigations (NL-RG-NAV-05, NL-D-342).
const frequenceAutomatique = 5;

/// Fréquences de la démonstration, figée (NL-D-144).
const frequencies = [15, 30, 60, 120, 180, 360, 720, 1440, 2880, 14400];

String frequencyLabel(AppLocalizations l, int minutes) => minutes % 1440 == 0
    ? l.frequencyDays(minutes ~/ 1440)
    : minutes % 60 == 0
    ? l.frequencyHours(minutes ~/ 60)
    : l.frequencyMinutes(minutes);

/// Types de messages réglables un par un (NL-RG-SMS-02).
enum SmsType {
  start,
  autoPosition,
  manualPosition,
  note,
  photo,
  voice,
  incident, // NL-RG-SMS-02, NL-RG-JRN-11
  end,
}

String smsTypeLabel(AppLocalizations l, SmsType t) => switch (t) {
  SmsType.start => l.smsTypeStart,
  SmsType.autoPosition => l.smsTypeAutoPosition,
  SmsType.manualPosition => l.smsTypeManualPosition,
  SmsType.note => l.smsTypeNote,
  SmsType.photo => l.smsTypePhoto,
  SmsType.voice => l.smsTypeVoice,
  SmsType.incident => l.smsTypeIncident,
  SmsType.end => l.smsTypeEnd,
};

/// Page qui explique l'abonnement ; document du dépôt en attendant le site (TODO-6.3).
const subscriptionInfoUrl =
    'https://github.com/gmoulard/roadlink/blob/main/docs/04-modele-economique.md';

/// Site de présentation, cité en pied de page ; le dépôt en attendant le site (TODO-6.3).
const siteUrl = 'https://github.com/gmoulard/roadlink';

/// Politique de confidentialité, section du site (NL-D-195).
const privacyUrl = '$siteUrl#confidentialite';

/// Milles avec une décimale, virgule sauf en anglais (« 1,2 »).
String fmtMilles(AppLocalizations l, double metres) {
  final t = (metres / 1852).toStringAsFixed(1);
  // Virgule décimale en français, espagnol, italien et allemand (NL-D-356).
  return l.localeName.startsWith('en') ? t : t.replaceAll('.', ',');
}
