import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../data.dart' show frequenceAutomatique;
import '../depot/depot.dart';
import 'api.dart';
import 'base_locale.dart';
import 'file_attente.dart';

/// Événement du journal tenu sur le téléphone pendant la navigation, affiché
/// sur l'écran de navigation (schéma `Evenement`, champs utiles à l'écran).
class EvenementLocal {
  const EvenementLocal({
    required this.id,
    required this.type,
    required this.heure,
    this.position,
    this.texte,
    this.dureeSecondes,
  });

  final String id;

  /// debut, position_automatique, position_manuelle, note, photo,
  /// note_vocale, sos, fin (NL-RG-JRN-02).
  final String type;
  final DateTime heure;
  final PositionGps? position;
  final String? texte;
  final int? dureeSecondes;

  Map<String, Object?> versJson() => {
    'id': id,
    'type': type,
    'heure': heureRfc3339(heure),
    'position': position?.versJson(),
    'texte': texte,
    'dureeSecondes': dureeSecondes,
  };

  static EvenementLocal? depuisJson(Object? j) {
    if (j is! Map || j['id'] is! String || j['type'] is! String) return null;
    final h = j['heure'] is String ? DateTime.tryParse(j['heure']) : null;
    if (h == null) return null;
    return EvenementLocal(
      id: j['id'] as String,
      type: j['type'] as String,
      heure: h.toLocal(),
      position: PositionGps.depuisJson(j['position']),
      texte: j['texte'] as String?,
      dureeSecondes: (j['dureeSecondes'] as num?)?.toInt(),
    );
  }
}

/// Météo de la sortie en cours (RG-SOR-16, D-64) : vent, température à 2 m
/// et pluie de l'heure, relevés par le serveur pour la dernière position.
class MeteoSortie {
  const MeteoSortie({this.ventKmh, this.temperature, this.pluie, this.heure});

  /// Vent en km/h (le serveur le donne en nœuds).
  final double? ventKmh;
  final double? temperature;

  /// Pluie de l'heure, en mm.
  final double? pluie;

  /// Heure de la position à laquelle ces valeurs se rapportent.
  final DateTime? heure;

  bool get vide => ventKmh == null && temperature == null && pluie == null;

  /// Valeurs de [autre] (plus récent) par-dessus celles-ci, champ par champ.
  MeteoSortie avec(MeteoSortie autre) => MeteoSortie(
    ventKmh: autre.ventKmh ?? ventKmh,
    temperature: autre.temperature ?? temperature,
    pluie: autre.pluie ?? pluie,
    heure: autre.heure ?? heure,
  );

  /// Lit `vent` (nœuds) et `meteoTerre` d'un événement ou de la sortie
  /// (`derniereMeteoTerre`) ; null sans aucune valeur.
  static MeteoSortie? depuisJson({
    Object? vent,
    Object? meteoTerre,
    DateTime? heure,
  }) {
    double? kmh;
    if (vent is Map && vent['vitesseNoeuds'] is num) {
      kmh = (vent['vitesseNoeuds'] as num).toDouble() * 1.852;
    }
    double? t, p;
    if (meteoTerre is Map) {
      t = (meteoTerre['temperatureCelsius'] as num?)?.toDouble();
      p = (meteoTerre['pluieMmHeure'] as num?)?.toDouble();
      heure ??= DateTime.tryParse('${meteoTerre['heurePrevision']}')?.toLocal();
    }
    final m = MeteoSortie(ventKmh: kmh, temperature: t, pluie: p, heure: heure);
    return m.vide ? null : m;
  }

  Map<String, Object?> versJson() => {
    'ventKmh': ?ventKmh,
    'temperature': ?temperature,
    'pluie': ?pluie,
    if (heure != null) 'heure': heureRfc3339(heure!),
  };

  static MeteoSortie? depuisJsonLocal(Object? j) {
    if (j is! Map) return null;
    return MeteoSortie(
      ventKmh: (j['ventKmh'] as num?)?.toDouble(),
      temperature: (j['temperature'] as num?)?.toDouble(),
      pluie: (j['pluie'] as num?)?.toDouble(),
      heure: j['heure'] is String
          ? DateTime.tryParse(j['heure'] as String)?.toLocal()
          : null,
    );
  }
}

/// Cases `casesAmis` lues du serveur (NL-RG-NAV-25, schéma `CaseAmi`) :
/// personnes cochées « E-mail » et « SMS » (nulle : cochée) ; `null` sans
/// cases. « alerteSeulement », ancienne case (NL-D-210), est ignorée (NL-D-298).
({List<String> email, List<String> sms})? lireCasesAmis(Object? j) {
  if (j is! List) return null;
  final email = <String>[], sms = <String>[];
  for (final c in j) {
    if (c is! Map || c['contactId'] is! String) continue;
    final id = c['contactId'] as String;
    if (c['email'] != false) email.add(id);
    if (c['sms'] != false) sms.add(id);
  }
  return (email: email, sms: sms);
}

/// Navigation en cours sur ce téléphone, gardée dans la base locale : elle
/// survit à une fermeture forcée ou à un redémarrage (NL-RG-NAV-12).
class NavigationLocale {
  NavigationLocale({
    required this.id,
    required this.nom,
    required this.bateauId,
    required this.bateauNom,
    required this.debut,
    required this.personnesABord,
    this.destination,
    this.personnesAlertees = const [],
    this.personnesSms,
    this.parametres,
    List<EvenementLocal>? journal,
    this.derniereAutomatique,
    this.dernierePosition,
    this.refus,
    this.continuerLe,
    this.veilleLe,
    this.rejointe = false,
    this.parametresEnAttente,
    this.chefDeBord,
    this.lienPublic,
    this.smsParServeur = false,
    this.curseurJournal,
    this.destinationPosition,
    this.meteo,
  }) : journal = journal ?? [];

  /// Destination choisie sur une carte (NL-RG-NAV-04), changeable par
  /// « Paramètres navigation » (NL-D-221).
  PositionGps? destinationPosition;

  /// Dernière météo relevée par le serveur (RG-SOR-16).
  MeteoSortie? meteo;

  /// Curseur `depuis` du journal relu du serveur (événements « paramètres »,
  /// NL-D-221).
  String? curseurJournal;

  /// Chef de bord relu du serveur avec la navigation (NL-RG-NAV-36), pour le
  /// premier SMS SOS ; vide tant qu'il n'est pas connu (NL-D-221).
  String? chefDeBord;

  /// Lien public de la navigation relu du serveur (NL-RG-PAR-15, NL-D-233), pour
  /// les SMS de photo, de note vocale et d'incident (NL-RG-SMS-09) ; vide tant
  /// qu'il n'est pas connu ou qu'il n'est plus valable.
  String? lienPublic;

  /// Le serveur envoie par SMS le début et la fin que le téléphone ne déclare
  /// pas (NL-RG-SMS-11, NL-RG-SMS-12) : relu du serveur, faux tant qu'il n'est pas
  /// connu (NL-D-350).
  bool smsParServeur;

  /// Changements de « Paramètres navigation » faits sur ce téléphone, pas
  /// encore reçus par le serveur (corps de `PATCH …/parametres`), gardés
  /// hors connexion et envoyés au retour (NL-RG-NAV-42, NL-RG-COM-05).
  Map<String, Object?>? parametresEnAttente;

  /// Navigation rejointe depuis ce téléphone, démarrée par un autre téléphone
  /// du compte (NL-RG-NAV-39, NL-D-177, NL-D-184) : il y ajoute positions manuelles,
  /// notes, photos, notes vocales et SOS, sans positions automatiques ni fin.
  final bool rejointe;

  final String id;
  String nom;
  // Bateau, personnes à bord, destination et personnes alertées
  // changent par « Paramètres navigation » (NL-RG-NAV-42).
  String bateauId;
  String bateauNom;
  final DateTime debut;
  int personnesABord;
  String? destination;
  List<String> personnesAlertees;

  /// Personnes cochées « SMS » au démarrage (NL-D-166), gardées sur le
  /// téléphone ; `null` pour une navigation d'avant ce choix : celles de
  /// [personnesAlertees].
  List<String>? personnesSms;

  /// La personne [id] reçoit les SMS de cette navigation (NL-RG-NAV-25, NL-D-166).
  bool recoitSms(String id) => (personnesSms ?? personnesAlertees).contains(id);

  /// Cases de chaque personne [ids] pour le serveur (`casesAmis`,
  /// NL-RG-NAV-25) ; « SMS » nulle sans circuit SMS ([sms] faux : iPhone).
  /// « alerteSeulement » toujours vraie : aucun ami ne reçoit les positions
  /// automatiques (NL-D-298), pour un serveur ou une application d'avant.
  static List<Map<String, Object?>> cases(
    Iterable<String> ids, {
    required Set<String> email,
    required Set<String>? sms,
  }) => [
    for (final id in ids)
      {
        'contactId': id,
        'alerteSeulement': true,
        'email': email.contains(id),
        'sms': sms?.contains(id),
      },
  ];

  /// Paramètres de cette navigation (NL-RG-NAV-06) : réglages des SMS.
  final ParametresGeneraux? parametres;
  final List<EvenementLocal> journal;

  /// Heure de la dernière position automatique enregistrée (NL-RG-GPS-03).
  DateTime? derniereAutomatique;

  /// Heure d'acquisition de la dernière position (automatique ou
  /// manuelle) reçue par le serveur ; une position encore en file ne compte
  /// pas (NL-RG-NAV-10, NL-D-229).
  DateTime? dernierePosition;

  /// « Dernier envoi » de l'écran de navigation (NL-RG-NAV-10, NL-D-229) : la
  /// dernière position reçue par le serveur, sinon l'heure du début.
  DateTime get dernierEnvoi => dernierePosition ?? debut;

  /// Distance parcourue affichée sous « Dernier envoi » (NL-RG-NAV-10, NL-D-232) :
  /// somme des écarts entre les positions successives du journal, en mètres.
  double get distanceParcourue {
    var total = 0.0;
    PositionGps? avant;
    for (final e in journal) {
      final p = e.position;
      if (p == null) continue;
      if (avant != null) total += ConduiteNavigation.distanceMetres(avant, p);
      avant = p;
    }
    return total;
  }

  /// Dernière position connue du journal (NL-RG-JRN-10), pour « Prévision
  /// AROME » (NL-RG-NAV-37, NL-D-232).
  PositionGps? get dernierePositionConnue {
    for (final e in journal.reversed) {
      if (e.position != null) return e.position;
    }
    return null;
  }

  /// Message du serveur qui a refusé cette navigation ou ses envois
  /// (démarrage refusé après coup, clôture automatique : NL-D-140, NL-RG-ECO-12).
  String? refus;

  /// « Continuer » après la proposition de fin (NL-RG-NAV-24) : la proposition
  /// revient après 2 nouvelles heures sans éloignement.
  DateTime? continuerLe;

  /// Dernière réponse (ou dernier silence) à « Tout va bien ? » (RG-VEI-02) :
  /// la question revient après une nouvelle heure sans bouger.
  DateTime? veilleLe;

  Map<String, Object?> versJson() => {
    'id': id,
    'nom': nom,
    'bateauId': bateauId,
    'bateauNom': bateauNom,
    'debut': heureRfc3339(debut),
    'personnesABord': personnesABord,
    'destination': destination,
    'personnesAlertees': personnesAlertees,
    'personnesSms': ?personnesSms,
    'parametres': ?parametres?.versJson(),
    'journal': [for (final e in journal) e.versJson()],
    'derniereAutomatique': derniereAutomatique == null
        ? null
        : heureRfc3339(derniereAutomatique!),
    'dernierePosition': dernierePosition == null
        ? null
        : heureRfc3339(dernierePosition!),
    'refus': refus,
    'continuerLe': continuerLe == null ? null : heureRfc3339(continuerLe!),
    'veilleLe': veilleLe == null ? null : heureRfc3339(veilleLe!),
    if (rejointe) 'rejointe': true,
    'parametresEnAttente': ?parametresEnAttente,
    'chefDeBord': ?chefDeBord,
    'lienPublic': ?lienPublic,
    if (smsParServeur) 'smsParServeur': true,
    'curseurJournal': ?curseurJournal,
    'destinationPosition': ?destinationPosition?.versJson(),
    'meteo': ?meteo?.versJson(),
  };

  static DateTime? _h(Object? v) =>
      v is String ? DateTime.tryParse(v)?.toLocal() : null;

  static NavigationLocale? depuisJson(Object? j) {
    if (j is! Map || j['id'] is! String) return null;
    final debut = _h(j['debut']);
    if (debut == null) return null;
    return NavigationLocale(
      id: j['id'] as String,
      nom: (j['nom'] as String?) ?? '',
      bateauId: (j['bateauId'] as String?) ?? '',
      bateauNom: (j['bateauNom'] as String?) ?? '',
      debut: debut,
      personnesABord: (j['personnesABord'] as num?)?.toInt() ?? 1,
      destination: j['destination'] as String?,
      personnesAlertees: [
        for (final p in (j['personnesAlertees'] as List?) ?? const [])
          if (p is String) p,
      ],
      personnesSms: j['personnesSms'] is List
          ? [
              for (final p in j['personnesSms'] as List)
                if (p is String) p,
            ]
          : null,
      parametres: ParametresGeneraux.depuisJson(j['parametres']),
      journal: [
        for (final e in (j['journal'] as List?) ?? const [])
          ?EvenementLocal.depuisJson(e),
      ],
      derniereAutomatique: _h(j['derniereAutomatique']),
      dernierePosition: _h(j['dernierePosition']),
      refus: j['refus'] as String?,
      continuerLe: _h(j['continuerLe']),
      veilleLe: _h(j['veilleLe']),
      rejointe: j['rejointe'] == true,
      parametresEnAttente: j['parametresEnAttente'] is Map
          ? Map<String, Object?>.from(j['parametresEnAttente'] as Map)
          : null,
      chefDeBord: j['chefDeBord'] as String?,
      lienPublic: j['lienPublic'] as String?,
      smsParServeur: j['smsParServeur'] == true,
      curseurJournal: j['curseurJournal'] as String?,
      destinationPosition: PositionGps.depuisJson(j['destinationPosition']),
      meteo: MeteoSortie.depuisJsonLocal(j['meteo']),
    );
  }

  ResumeNavigation get resume => ResumeNavigation(
    id: id,
    nom: nom,
    enCours: true,
    debut: debut,
    bateauId: bateauId,
    bateauNom: bateauNom,
  );
}

/// Démarrage refusé, avant l'envoi (quota épuisé d'après le dernier état reçu,
/// NL-RG-ECO-04) ou par le serveur (message du serveur : quota épuisé, adresse
/// non confirmée, pas propriétaire, navigation déjà en cours…).
class RefusDemarrage implements Exception {
  const RefusDemarrage({
    this.erreur,
    this.quotaEpuise = false,
    this.disponibleLe,
  });

  final ErreurApi? erreur;
  final bool quotaEpuise;

  /// Heure à laquelle des minutes redeviennent disponibles (NL-RG-ECO-04).
  final DateTime? disponibleLe;

  @override
  String toString() => 'RefusDemarrage(${erreur ?? 'quota'})';
}

/// Nature de la position transmise avec une alerte SOS (NL-RG-SOS-09 à NL-RG-SOS-11).
enum NaturePosition { actuelle, derniereConnue, aucune }

/// Alerte SOS envoyée (NL-TODO-5.5) : position transmise, sa nature, et état
/// de l'envoi au serveur.
class AlerteEnvoyee {
  const AlerteEnvoyee({
    required this.id,
    required this.nature,
    required this.etat,
    this.position,
  });
  final String id;
  final PositionGps? position;
  final NaturePosition nature;
  final EtatEnvoi etat;
}

/// Conduite de la navigation sur le téléphone, en mode réel : démarrage
/// (NL-TODO-5.2), positions automatiques (NL-TODO-5.3), journal tenu sur le
/// téléphone, envois par la file d'attente (NL-RG-COM-05) et état gardé dans
/// la base locale (NL-RG-NAV-12).
class ConduiteNavigation extends ChangeNotifier {
  ConduiteNavigation({
    required this.file,
    required this.base,
    required this.positions,
    required this.appareilId,
    this.origine = 'android',
    DateTime Function()? maintenant,
    this.attenteEnvoi = const Duration(seconds: 20),
    this.pasVerification = const Duration(minutes: 1),
  }) : _maintenant = maintenant ?? DateTime.now {
    _abonnementReussis = file.reussis.listen(_envoiReussi);
  }

  final FileAttente file;
  final BaseLocale base;
  final SourcePosition positions;

  /// Appelée à chaque changement de la navigation en cours (notification
  /// après un redémarrage, NL-RG-NAV-12).
  void Function(bool enCours)? surEnCours;
  final Future<String> Function() appareilId;

  /// `android` ou `ios` (schéma `Evenement`).
  final String origine;
  final DateTime Function() _maintenant;

  /// Attente maximale du serveur avant d'afficher le résultat d'un envoi ;
  /// passé ce délai, l'envoi reste en file et part plus tard.
  final Duration attenteEnvoi;

  /// Intervalle de la vérification des positions automatiques dues, en plus
  /// des positions remises par le suivi ; vide : pas de minuterie (essais).
  final Duration? pasVerification;

  /// Intervalle entre deux positions automatiques (NL-RG-NAV-05, NL-D-342).
  static const frequence = Duration(minutes: frequenceAutomatique);

  /// Avance tolérée sur l'heure d'une position automatique : le suivi du
  /// téléphone remet ses positions à peu près à la fréquence demandée.
  static const tolerance = Duration(seconds: 15);

  /// Âge maximal d'une position remise par le suivi pour servir de position
  /// automatique ; plus ancienne, une nouvelle acquisition est faite.
  static const fraicheur = Duration(minutes: 2);

  static const _cle = 'navigation_locale';

  NavigationLocale? _nav;
  StreamSubscription<EnvoiReussi>? _abonnementReussis;
  StreamSubscription<PositionGps>? _suivi;
  Timer? _minuterie;
  PositionGps? _derniereRecue;
  bool _acquisition = false;
  bool _ferme = false;

  /// Vrai pendant le suivi des positions automatiques.
  bool get suiviActif => _suivi != null;

  /// Navigation en cours sur ce téléphone, s'il y en a une.
  NavigationLocale? get enCours => _nav;

  /// Position de la dernière fin de navigation (SMS de fin, NL-RG-SMS-03).
  PositionGps? derniereFin;

  DateTime get maintenant => _maintenant();

  void _notifier() {
    if (!_ferme) notifyListeners();
  }

  Future<void> _garder() async {
    final n = _nav;
    await base.ecrireCopie(_cle, n?.versJson(), maintenant);
    surEnCours?.call(n != null);
  }

  /// Relit la navigation en cours gardée sur le téléphone (ouverture de
  /// l'application, NL-RG-NAV-12).
  Future<void> charger() async {
    _nav = NavigationLocale.depuisJson((await base.lireCopie(_cle))?.valeur);
    _notifier();
    // Les positions automatiques reprennent à la réouverture (NL-RG-NAV-12).
    if (_nav != null && _nav!.refus == null) _lancerAutomatiques();
  }

  // ------------------------------------------------ positions automatiques

  /// Positions automatiques (NL-RG-GPS-01 à NL-RG-GPS-04, NL-RG-NAV-11) : à la
  /// fréquence de la navigation, une position est acquise et enregistrée sur
  /// le téléphone, puis envoyée par la file d'attente, dans l'ordre
  /// d'acquisition, que le serveur soit joignable ou non.
  void _lancerAutomatiques() {
    final n = _nav;
    // Navigation rejointe : pas de positions automatiques (NL-RG-NAV-39).
    if (n == null || n.rejointe || _suivi != null) return;
    _suivi = positions.suivre(frequence).listen((p) {
      _derniereRecue = p;
      unawaited(verifierPositionAutomatique());
    });
    final pas = pasVerification;
    if (pas != null) {
      _minuterie = Timer.periodic(
        pas,
        (_) => unawaited(verifierPositionAutomatique()),
      );
    }
  }

  void _arreterAutomatiques() {
    unawaited(_suivi?.cancel());
    _suivi = null;
    _minuterie?.cancel();
    _minuterie = null;
    _derniereRecue = null;
  }

  /// « Paramètres navigation » (NL-RG-NAV-42) : changements appliqués à la
  /// navigation du téléphone et gardés pour le serveur ([parametresEnAttente],
  /// fusionnés avec ceux qui attendent encore). Rend les amis qui
  /// entrent dans les destinataires des SMS (SMS de début, NL-D-216).
  Future<List<String>> changerParametres({
    BateauNl? bateau,
    String? destination,
    PositionGps? destinationPosition,
    int? personnesABord,
    List<Map<String, Object?>>? casesAmis,
  }) async {
    final n = _nav;
    if (n == null) return const [];
    bool memePoint(PositionGps? a, PositionGps? b) =>
        a?.latitude == b?.latitude && a?.longitude == b?.longitude;
    final corps = <String, Object?>{...?n.parametresEnAttente};
    if (bateau != null && bateau.id != n.bateauId) {
      n.bateauId = bateau.id;
      n.bateauNom = bateau.nom;
      corps['bateauId'] = bateau.id;
    }
    // Destination en texte et point choisi sur une carte (NL-RG-NAV-04, NL-D-221) ;
    // [destination] nulle : inchangée.
    final dest = destination?.trim();
    if (dest != null &&
        (dest != (n.destination ?? '') ||
            !memePoint(destinationPosition, n.destinationPosition))) {
      n.destination = dest.isEmpty ? null : dest;
      n.destinationPosition = destinationPosition;
      corps['destination'] = dest.isEmpty && destinationPosition == null
          ? null
          : {
              if (dest.isNotEmpty) 'texte': dest,
              'position': ?destinationPosition?.versJson(),
            };
    }
    if (personnesABord != null && personnesABord != n.personnesABord) {
      n.personnesABord = personnesABord;
      corps['personnesABord'] = personnesABord;
    }
    var ajoutes = const <String>[];
    if (casesAmis != null) {
      final avant = {for (final c in casesAmis) c['contactId'] as String}
          .where(n.recoitSms)
          .toSet();
      final lu = lireCasesAmis(casesAmis)!;
      n.personnesAlertees = lu.email;
      // « SMS » nulle (pas de circuit SMS) : les cases SMS restent.
      if (casesAmis.any((c) => c['sms'] != null)) n.personnesSms = lu.sms;
      ajoutes = [
        for (final id in n.personnesSms ?? const <String>[])
          if (!avant.contains(id)) id,
      ];
      corps['casesAmis'] = casesAmis;
      corps['personnesAlertees'] = lu.email;
    }
    n.parametresEnAttente = corps.isEmpty ? null : corps;
    await _garder();
    _notifier();
    return ajoutes;
  }

  /// Changements reçus par le serveur : plus rien en attente.
  Future<void> parametresRecus(Map<String, Object?> envoyes) async {
    final n = _nav;
    if (n == null || !identical(n.parametresEnAttente, envoyes)) return;
    n.parametresEnAttente = null;
    await _garder();
  }

  /// Paramètres relus du serveur, changés sur l'Application web ou un autre
  /// téléphone (NL-RG-NAV-42, NL-RG-NAV-39) ; ignorés tant que des changements de
  /// ce téléphone attendent.
  Future<void> reprendreParametres(Map<String, Object?> d) async {
    final n = _nav;
    if (n == null || d['id'] != n.id) return;
    var change = false;
    // Chef de bord (NL-RG-NAV-36), pour le premier SMS SOS (NL-D-221).
    final chef = (d['chefDeBord'] as String?)?.trim();
    if (chef != null && chef.isNotEmpty && chef != n.chefDeBord) {
      n.chefDeBord = chef;
      change = true;
    }
    // Lien public (NL-RG-PAR-15), donné au navigateur seul ; absent : plus de
    // lien valable (NL-RG-SMS-09).
    if (d['role'] == 'navigateur') {
      final lien = (d['lienPublic'] as String?)?.trim();
      final valable = lien == null || lien.isEmpty ? null : lien;
      if (valable != n.lienPublic) {
        n.lienPublic = valable;
        change = true;
      }
      // SMS de début et de fin envoyés par le serveur (NL-D-350).
      final parServeur = d['smsParServeur'] == true;
      if (parServeur != n.smsParServeur) {
        n.smsParServeur = parServeur;
        change = true;
      }
    }
    final derniere = MeteoSortie.depuisJson(
      meteoTerre: d['derniereMeteoTerre'],
    );
    if (derniere != null) {
      n.meteo = (n.meteo ?? const MeteoSortie()).avec(derniere);
      change = true;
    }
    if (n.parametresEnAttente != null) {
      if (change) await _garder();
      return;
    }
    final b = d['bateau'];
    if (b is Map && b['id'] is String && b['id'] != n.bateauId) {
      n.bateauId = b['id'] as String;
      n.bateauNom = (b['nom'] as String?) ?? n.bateauNom;
      change = true;
    }
    final dest = d['destination'];
    final texte = dest is Map ? dest['texte'] as String? : null;
    final point = dest is Map ? PositionGps.depuisJson(dest['position']) : null;
    if (d.containsKey('destination') &&
        (texte != n.destination ||
            point?.latitude != n.destinationPosition?.latitude ||
            point?.longitude != n.destinationPosition?.longitude)) {
      n.destination = texte;
      n.destinationPosition = point;
      change = true;
    }
    final p = (d['personnesABord'] as num?)?.toInt();
    if (p != null && p != n.personnesABord) {
      n.personnesABord = p;
      change = true;
    }
    final cases = lireCasesAmis(d['casesAmis']);
    if (cases != null) {
      n.personnesAlertees = cases.email;
      final sansSms = (d['casesAmis'] as List).every(
        (c) => c is Map && c['sms'] == null,
      );
      if (!sansSms) n.personnesSms = cases.sms;
      change = true;
    }
    if (!change) return;
    await _garder();
    _notifier();
  }

  /// Événements « paramètres » écrits par le serveur (NL-RG-NAV-42, NL-D-221),
  /// relus avec le curseur `depuis` et rangés à leur heure dans le journal
  /// du téléphone ; les autres événements sont déjà sur le téléphone.
  Future<void> journalServeur(
    String navigationId,
    Map<String, Object?> r,
  ) async {
    final n = _nav;
    if (n == null || n.id != navigationId) return;
    final supprimes = {
      for (final id in (r['supprimes'] as List?) ?? const [])
        if (id is String) id,
    };
    final recus = <EvenementLocal>[];
    MeteoSortie? meteoRecue;
    for (final e in (r['evenements'] as List?) ?? const []) {
      if (e is Map && e['type'] != 'parametres') {
        // Vent, température et pluie de la position (RG-SOR-16, D-64).
        final m = MeteoSortie.depuisJson(
          vent: e['vent'],
          meteoTerre: e['meteoTerre'],
          heure: DateTime.tryParse('${e['heureAcquisition']}')?.toLocal(),
        );
        if (m != null) {
          meteoRecue = (meteoRecue ?? const MeteoSortie()).avec(m);
        }
      }
      if (e is! Map || e['type'] != 'parametres' || e['id'] is! String) {
        continue;
      }
      final h = DateTime.tryParse('${e['heureAcquisition']}');
      if (h == null) continue;
      recus.add(
        EvenementLocal(
          id: e['id'] as String,
          type: 'parametres',
          heure: h.toLocal(),
          texte: e['texte'] as String?,
        ),
      );
    }
    final ids = {for (final e in recus) e.id};
    n.journal.removeWhere(
      (e) =>
          e.type == 'parametres' &&
          (supprimes.contains(e.id) || ids.contains(e.id)),
    );
    for (final e in recus) {
      final i = n.journal.indexWhere((x) => x.heure.isAfter(e.heure));
      i < 0 ? n.journal.add(e) : n.journal.insert(i, e);
    }
    n.curseurJournal = r['curseur'] as String? ?? n.curseurJournal;
    if (meteoRecue != null) {
      n.meteo = (n.meteo ?? const MeteoSortie()).avec(meteoRecue);
    }
    await _garder();
    if (recus.isNotEmpty || supprimes.isNotEmpty || meteoRecue != null) {
      _notifier();
    }
  }

  /// Distance en mètres entre deux positions (haversine).
  static double distanceMetres(PositionGps a, PositionGps b) {
    const r = 6371000.0;
    double rad(double d) => d * math.pi / 180;
    final dLat = rad(b.latitude - a.latitude);
    final dLon = rad(b.longitude - a.longitude);
    final h =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(rad(a.latitude)) *
            math.cos(rad(b.latitude)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    return 2 * r * math.asin(math.min(1, math.sqrt(h)));
  }

  /// Durée et distance de NL-RG-NAV-24.
  static const dureeImmobile = Duration(hours: 2);
  static const rayonImmobile = 20.0;

  /// RG-SOR-09 : retour près du départ.
  static const dureeRetour = Duration(minutes: 20);
  static const rayonRetour = 200.0;

  /// RG-SOR-10 : heure réelle de retour proposée après un oubli : début de la
  /// dernière période passée à moins de 20 mètres du dernier point.
  DateTime? get heureRetourProposee {
    final n = _nav;
    if (n == null) return null;
    final pts = [
      for (final e in n.journal)
        if (e.position != null) e,
    ];
    if (pts.isEmpty) return null;
    final derniere = pts.last;
    var debut = derniere.heure;
    for (final e in pts.reversed) {
      if (distanceMetres(e.position!, derniere.position!) > rayonImmobile) {
        break;
      }
      debut = e.heure;
    }
    return debut;
  }

  /// NL-RG-NAV-24 : vrai quand les positions des 2 dernières heures (depuis le
  /// début, ou depuis « Continuer ») restent toutes à 20 mètres au plus de
  /// la dernière ; l'application propose alors de terminer, sans jamais
  /// terminer d'elle-même.
  bool get propositionFin {
    final n = _nav;
    if (n == null || n.refus != null || n.rejointe) return false;
    final depuis = n.continuerLe ?? n.debut;
    final pts = [
      for (final e in n.journal)
        if (e.position != null && !e.heure.isBefore(depuis)) e,
    ];
    if (pts.isEmpty) return false;
    final derniere = pts.last;
    // RG-SOR-09 : revenu à moins de 200 mètres du départ depuis 20 minutes.
    final depart = pts.first;
    final recents = pts.where(
      (e) => !e.heure.isBefore(derniere.heure.subtract(dureeRetour)),
    );
    if (pts.length > 1 &&
        !derniere.heure.difference(depart.heure).isNegative &&
        derniere.heure.difference(depart.heure) > dureeRetour &&
        recents.every(
          (e) => distanceMetres(e.position!, depart.position!) <= rayonRetour,
        ) &&
        pts.any(
          (e) => distanceMetres(e.position!, depart.position!) > rayonRetour,
        )) {
      return true;
    }
    final limite = derniere.heure.subtract(dureeImmobile);
    // Il faut au moins 2 heures de positions après le point de départ du calcul.
    if (limite.isBefore(depuis) || pts.first.heure.isAfter(limite)) {
      return false;
    }
    return pts
        .where((e) => !e.heure.isBefore(limite))
        .every(
          (e) =>
              distanceMetres(e.position!, derniere.position!) <= rayonImmobile,
        );
  }

  // ------------------------------------------------ veille (RG-VEI-01 à RG-VEI-03)

  /// RG-VEI-02 : 1 heure à moins de 50 mètres, question toutes les 2 minutes
  /// pendant 10 minutes, aucune question à moins de 200 mètres du départ.
  static const dureeVeille = Duration(hours: 1);
  static const rayonVeille = 50.0;
  static const intervalleVeille = Duration(minutes: 2);
  static const delaiReponseVeille = Duration(minutes: 10);
  static const rayonDepartVeille = rayonRetour;

  /// RG-VEI-02 : vrai quand les positions de la dernière heure (depuis le
  /// début, ou depuis la dernière réponse) restent à 50 mètres au plus de la
  /// dernière, et que celle-ci est à plus de 200 mètres du départ. [active] :
  /// réglage « Veille » de « Paramètres » (RG-VEI-01).
  bool questionVeille({required bool active}) {
    final n = _nav;
    if (!active || n == null || n.refus != null || n.rejointe) return false;
    final tous = [
      for (final e in n.journal)
        if (e.position != null) e,
    ];
    if (tous.isEmpty) return false;
    final depuis = n.veilleLe ?? n.debut;
    final pts = [
      for (final e in tous)
        if (!e.heure.isBefore(depuis)) e,
    ];
    if (pts.isEmpty) return false;
    final derniere = pts.last;
    if (distanceMetres(tous.first.position!, derniere.position!) <=
        rayonDepartVeille) {
      return false;
    }
    final limite = derniere.heure.subtract(dureeVeille);
    if (limite.isBefore(depuis) || pts.first.heure.isAfter(limite)) {
      return false;
    }
    return pts
        .where((e) => !e.heure.isBefore(limite))
        .every(
          (e) => distanceMetres(e.position!, derniere.position!) <= rayonVeille,
        );
  }

  /// Le voyageur a répondu à « Tout va bien ? » : la question revient après
  /// une nouvelle heure sans bouger.
  Future<void> veilleRepondue() async {
    final n = _nav;
    if (n == null) return;
    n.veilleLe = maintenant;
    await _garder();
    _notifier();
  }

  /// Dix minutes sans réponse (RG-VEI-03) : événement `ne_repond_pas` avec
  /// l'heure et le point ; le serveur prévient tous les amis. La question
  /// revient après une nouvelle heure sans bouger.
  Future<EtatEnvoi> neRepondPas() async {
    final p = await positions.positionActuelle(demander: true);
    final r = await enregistrer('ne_repond_pas', position: p, gps: true);
    await veilleRepondue();
    return _etat(r);
  }

  /// « Continuer » : la proposition revient après 2 nouvelles heures (NL-RG-NAV-24).
  Future<void> continuer() async {
    final n = _nav;
    if (n == null) return;
    n.continuerLe = maintenant;
    await _garder();
    _notifier();
  }

  /// Heure de la prochaine position automatique.
  DateTime? get prochaineAutomatique {
    final n = _nav;
    if (n == null || n.rejointe) return null;
    return (n.derniereAutomatique ?? n.debut).add(frequence);
  }

  /// Enregistre une position automatique si elle est due. Position remise
  /// par le suivi si elle est récente, sinon acquisition ; sans réponse du
  /// GPS, la position automatique est enregistrée « GPS non disponible »
  /// (NL-D-139).
  Future<void> verifierPositionAutomatique() async {
    final n = _nav;
    final due = prochaineAutomatique;
    if (n == null || due == null || n.refus != null || _acquisition) return;
    if (maintenant.isBefore(due.subtract(tolerance))) return;
    _acquisition = true;
    try {
      var p = _derniereRecue;
      if (p == null || maintenant.difference(p.heureAcquisition) > fraicheur) {
        p = await positions.positionActuelle();
      }
      if (_nav?.id != n.id) return; // navigation terminée pendant l'acquisition
      n.derniereAutomatique = maintenant;
      _derniereRecue = null;
      await enregistrer('position_automatique', position: p, gps: true);
    } finally {
      _acquisition = false;
    }
  }

  /// Ajoute un événement au journal de la navigation en cours : enregistré
  /// sur le téléphone et mis en file (NL-RG-COM-05) ; rend sa clé dans la file.
  Future<String?> enregistrer(
    String type, {
    PositionGps? position,
    bool gps = false,
    String? texte,
    Map<String, Object?>? fichier,
    int? dureeSecondes,
    String? id,
  }) async {
    final n = _nav;
    if (n == null) return null;
    final heure = maintenant;
    final e = await file.evenement(n.id, {
      'id': id ?? file.nouvelId(),
      'type': type,
      'heureAcquisition': heureRfc3339(heure),
      if (position != null) 'position': position.versJson(),
      if (gps) 'gpsDisponible': position != null,
      if (texte != null && texte.isNotEmpty) 'texte': texte,
      'fichier': ?fichier,
      'origine': origine,
    });
    final local = EvenementLocal(
      id: e['id'] as String,
      type: type,
      heure: heure,
      position: position,
      texte: texte,
      dureeSecondes: dureeSecondes,
    );
    n.journal.add(local);
    // Reçu par le serveur avant d'être inscrit au journal du téléphone.
    if (_recusAvantJournal.remove(local.id)) _positionRecue(n, local);
    await _garder();
    _notifier();
    return 'evenement:${e['id']}';
  }

  /// Événements reçus par le serveur avant leur inscription au journal.
  final _recusAvantJournal = <String>{};

  /// « Dernier envoi » (NL-RG-NAV-10, NL-D-229) : position automatique ou
  /// manuelle de cette navigation reçue par le serveur. Les notes, photos,
  /// notes vocales et SMS ne comptent pas.
  void _envoiReussi(EnvoiReussi e) {
    final n = _nav;
    if (n == null || e.navigationId != n.id || e.operation != 'evenement') {
      return;
    }
    EvenementLocal? local;
    for (final j in n.journal) {
      if (j.id == e.id) local = j;
    }
    if (local == null) {
      _recusAvantJournal.add(e.id);
      return;
    }
    if (_positionRecue(n, local)) {
      unawaited(_garder());
      _notifier();
    }
  }

  /// Retient l'heure de [e] si c'est une position plus récente que la
  /// dernière reçue ; rend vrai si elle change.
  bool _positionRecue(NavigationLocale n, EvenementLocal e) {
    if (e.type != 'position_automatique' && e.type != 'position_manuelle') {
      return false;
    }
    final d = n.dernierePosition;
    if (d != null && !e.heure.isAfter(d)) return false;
    n.dernierePosition = e.heure;
    return true;
  }

  /// Démarre une navigation (NL-RG-NAV-08) : heure de début, acquisition d'une
  /// position, envoi au serveur par la file d'attente. Lève [RefusDemarrage]
  /// si le dernier état reçu du quota dit « épuisé sans abonnement »
  /// (NL-RG-ECO-04, NL-RG-COM-06) ou si le serveur refuse ; sans réponse du
  /// serveur, la navigation démarre sur le téléphone et le démarrage part
  /// au retour de la connexion (NL-RG-COM-06).
  Future<NavigationLocale> demarrer({
    required BateauNl bateau,
    required int personnesABord,
    required List<String> personnesAlertees,
    List<String>? personnesSms,
    List<Map<String, Object?>>? casesAmis,
    String? destination,
    PositionGps? destinationPosition,
    ParametresGeneraux? parametres,
    int? delaiSansPointMinutes,
    EtatQuota? quota,
  }) async {
    if (quota != null && quota.epuise && !quota.abonnementActif) {
      throw RefusDemarrage(
        quotaEpuise: true,
        disponibleLe: quota.prochainesMinutesLe,
      );
    }
    final id = file.nouvelId();
    final debut = maintenant;
    final position = await positions.positionActuelle(demander: true);
    final dest = destination?.trim();
    final contenu = <String, Object?>{
      'bateauId': bateau.id,
      'appareilId': await appareilId(),
      // Le téléphone déclare ses SMS de début et de fin (NL-RG-SMS-12, NL-D-313).
      'declareSms': true,
      // NL-RG-NAV-04 : destination en texte, ou point choisi sur une carte.
      if ((dest != null && dest.isNotEmpty) || destinationPosition != null)
        'destination': {
          if (dest != null && dest.isNotEmpty) 'texte': dest,
          'position': ?destinationPosition?.versJson(),
        },
      'frequenceMinutes': frequenceAutomatique,
      'parametres': ?parametres?.versJson(),
      'personnesABord': personnesABord,
      'personnesAlertees': personnesAlertees,
      'casesAmis': ?casesAmis,
      // RG-SOR-02, RG-VEI-04 : délai sans position avant l'alerte aux amis.
      'delaiSansPointMinutes': ?delaiSansPointMinutes,
      'debut': {
        'type': 'debut',
        'heureAcquisition': heureRfc3339(debut),
        'position': ?position?.versJson(),
        'gpsDisponible': position != null,
        'origine': origine,
      },
    };
    final c = await file.demarrage(id, contenu);
    final etat = await file.etatApresPasse('demarrage:$id', attenteEnvoi);
    if (etat.refuse) {
      // Refus définitif : rien ne démarre sur le téléphone.
      await file.oublier('demarrage:$id');
      final e = etat.refus!;
      throw RefusDemarrage(
        erreur: e,
        quotaEpuise: e.code == 'quota_epuise',
        disponibleLe: e.disponibleLe,
      );
    }
    final debutEnvoye = c['debut'] as Map<String, Object?>;
    final n = NavigationLocale(
      id: id,
      // Nom généré comme le serveur (NL-RG-NAV-17) ; remplacé par le sien à la relecture.
      nom: dest != null && dest.isNotEmpty
          ? '${bateau.nom} — $dest'
          : '${bateau.nom} — ${heureRfc3339(debut).substring(0, 16).replaceFirst('T', ' ')}',
      bateauId: bateau.id,
      bateauNom: bateau.nom,
      debut: debut,
      personnesABord: personnesABord,
      destination: dest,
      destinationPosition: destinationPosition,
      personnesAlertees: personnesAlertees,
      personnesSms: personnesSms,
      parametres: parametres,
      journal: [
        EvenementLocal(
          id: debutEnvoye['id'] as String,
          type: 'debut',
          heure: debut,
          position: position,
        ),
      ],
    );
    _nav = n;
    await _garder();
    _notifier();
    _lancerAutomatiques(); // NL-RG-NAV-08 : activation des positions automatiques
    return n;
  }

  // ------------------------------------------------ envois du navigateur

  Future<EtatEnvoi> _etat(String? cle) async => cle == null
      ? EtatEnvoi.enAttente
      : file.etatApresPasse(cle, attenteEnvoi);

  /// « Envoyer information position » (NL-RG-NAV-11) : position acquise à
  /// l'écran, l'autorisation refusée est redemandée (NL-RG-AND-03).
  Future<EtatEnvoi> positionManuelle() async {
    final p = await positions.positionActuelle(demander: true);
    return _etat(
      await enregistrer('position_manuelle', position: p, gps: true),
    );
  }

  /// « Tout va bien » (RG-SOR-05) : en un geste, sans confirmation, avec
  /// l'heure et le point ; inscrit dans le logbook, notifié aux amis par le
  /// serveur.
  Future<EtatEnvoi> toutVaBien() async {
    final p = await positions.positionActuelle(demander: true);
    return _etat(await enregistrer('tout_va_bien', position: p, gps: true));
  }

  /// « NOTE » : note écrite (NL-RG-JRN-02).
  Future<EtatEnvoi> note(String texte) async =>
      _etat(await enregistrer('note', texte: texte.trim()));

  /// « Photo » : l'événement part avec les éléments légers, son fichier
  /// JPEG ensuite (NL-RG-COM-05) ; 20 photos au plus par navigation, refus du
  /// serveur au-delà (NL-RG-JRN-08).
  Future<EtatEnvoi> photo(String evenementId, String chemin, int taille) =>
      _media(evenementId, 'photo', chemin, 'image/jpeg', taille);

  /// « Vocal » : note vocale AAC (`audio/mp4`), 1 minute au plus, sans
  /// transcription (NL-RG-JRN-04).
  Future<EtatEnvoi> noteVocale(
    String evenementId,
    String chemin,
    int taille,
    int dureeSecondes,
  ) => _media(
    evenementId,
    'note_vocale',
    chemin,
    'audio/mp4',
    taille,
    dureeSecondes: dureeSecondes.clamp(1, 60),
  );

  /// Incident ou avarie, bouton « PAN - Incident » (NL-RG-JRN-11, NL-D-154, NL-D-225,
  /// NL-D-165) : texte facultatif, une photo ou une note vocale facultative.
  Future<EtatEnvoi> incident(
    String texte, {
    String? id,
    String? chemin,
    String? typeMedia,
    int? taille,
    int? dureeSecondes,
  }) async {
    if (chemin == null || typeMedia == null || taille == null) {
      return _etat(await enregistrer('incident', id: id, texte: texte.trim()));
    }
    return _media(
      id ?? file.nouvelId(),
      'incident',
      chemin,
      typeMedia,
      taille,
      dureeSecondes: dureeSecondes?.clamp(1, 60),
      texte: texte.trim(),
    );
  }

  Future<EtatEnvoi> _media(
    String id,
    String type,
    String chemin,
    String typeMedia,
    int taille, {
    int? dureeSecondes,
    String? texte,
  }) async {
    final cle = await enregistrer(
      type,
      id: id,
      texte: texte,
      fichier: {
        'typeMedia': typeMedia,
        'tailleOctets': taille,
        'dureeSecondes': ?dureeSecondes,
      },
      dureeSecondes: dureeSecondes,
    );
    if (cle == null) return EtatEnvoi.enAttente;
    await file.fichier(id, chemin, typeMedia);
    return _etat(cle);
  }

  // ------------------------------------------------ fin et reprise

  /// « Terminer la navigation » confirmé (NL-RG-NAV-13, NL-RG-NAV-14) : fin
  /// enregistrée sur le téléphone avec son heure réelle, positions
  /// automatiques arrêtées, fin envoyée par la file d'attente (transmise plus
  /// tard sans Internet). Rend l'identifiant de la navigation et l'état de
  /// l'envoi de la fin.
  Future<(String, EtatEnvoi)?> terminer({DateTime? heureCorrigee}) async {
    final n = _nav;
    // La fin reste au téléphone qui a démarré la navigation (NL-RG-NAV-39).
    if (n == null || n.rejointe) return null;
    // RG-SOR-10 : heure de retour corrigée après un arrêt oublié.
    final heure = heureCorrigee ?? maintenant;
    _arreterAutomatiques();
    final p = await positions.positionActuelle(demander: true);
    derniereFin = p;
    await file.fin(n.id, {
      'heureAcquisition': heureRfc3339(heure),
      'position': ?p?.versJson(),
      'gpsDisponible': p != null,
      'origine': origine,
    });
    _nav = null;
    await _garder();
    _notifier();
    return (n.id, await file.etatApresPasse('fin:${n.id}', attenteEnvoi));
  }

  /// Reprend sur ce téléphone une navigation en cours qu'il ne connaît pas
  /// (copie locale perdue : réinstallation, autre compte entre-temps), d'après
  /// le serveur (NL-D-140), ou la rejoint ([NavigationLocale.rejointe], sans
  /// positions automatiques, NL-RG-NAV-39).
  Future<void> adopter(NavigationLocale n) async {
    if (_nav != null) return;
    _nav = n;
    await _garder();
    _notifier();
    _lancerAutomatiques();
  }

  /// Navigation terminée ailleurs (Web, clôture automatique) : elle n'est
  /// plus en cours sur le téléphone, les positions automatiques s'arrêtent
  /// (NL-D-140).
  Future<void> oublierTerminee() async {
    if (_nav == null) return;
    _arreterAutomatiques();
    _nav = null;
    await _garder();
    _notifier();
  }

  // ------------------------------------------------ alerte SOS

  /// Attente maximale du GPS pour une alerte SOS, avant de prendre la
  /// dernière position connue (NL-D-142).
  static const attenteGpsSos = Duration(seconds: 20);

  /// Position d'une alerte SOS : actuelle (NL-RG-SOS-09), sinon la dernière
  /// connue, du GPS ou du journal de la navigation (NL-RG-SOS-10), sinon aucune
  /// (NL-RG-SOS-11).
  Future<(PositionGps?, NaturePosition)> positionSos() async {
    PositionGps? p;
    try {
      p = await positions
          .positionActuelle(demander: true)
          .timeout(attenteGpsSos);
    } on TimeoutException {
      p = null;
    }
    if (p != null) return (p, NaturePosition.actuelle);
    var derniere = positions.derniereConnue;
    for (final e in _nav?.journal.reversed ?? const <EvenementLocal>[]) {
      final q = e.position;
      if (q == null) continue;
      if (derniere == null ||
          q.heureAcquisition.isAfter(derniere.heureAcquisition)) {
        derniere = q;
      }
      break;
    }
    return derniere == null
        ? (null, NaturePosition.aucune)
        : (derniere, NaturePosition.derniereConnue);
  }

  /// Alerte SOS (NL-RG-SOS-02 à NL-RG-SOS-04) : pendant la navigation en cours,
  /// rattachée à elle ; sinon au bateau [bateauId] (SOS depuis l'accueil,
  /// NL-RG-SOS-15). Elle part avant tout le reste, sans attendre la file
  /// (NL-RG-COM-05) ; acceptée quel que soit le quota (NL-RG-SOS-03). Le serveur
  /// l'inscrit au journal ; le téléphone l'ajoute au sien.
  Future<AlerteEnvoyee> envoyerSos({
    required PositionGps? position,
    required NaturePosition nature,
    String? bateauId,
    String? probleme,
    int? personnesABord,
    String? id,
    String? nomNavigateur,
  }) async {
    final n = _nav;
    id ??= file.nouvelId();
    final heure = maintenant;
    final p = probleme?.trim();
    final alerte = <String, Object?>{
      'id': id,
      'bateauId': n?.bateauId ?? bateauId,
      'navigationId': ?n?.id,
      'appareilId': await appareilId(),
      // Le téléphone déclare ses SMS SOS (NL-RG-SMS-12, NL-D-313).
      'declareSms': true,
      'heureDeclenchement': heureRfc3339(heure),
      'position': ?position?.versJson(),
      'naturePosition': switch (nature) {
        NaturePosition.actuelle => 'actuelle',
        NaturePosition.derniereConnue => 'derniere_connue',
        NaturePosition.aucune => 'aucune',
      },
      if (p != null && p.isNotEmpty) 'problemeRencontre': p,
      'personnesABord': ?(n?.personnesABord ?? personnesABord),
      // Compte par défaut sans nom : « Votre nom » du SOS (NL-RG-CPT-20, NL-D-266).
      if (nomNavigateur != null && nomNavigateur.trim().isNotEmpty)
        'nomNavigateur': nomNavigateur.trim(),
    };
    if (n != null) {
      n.journal.add(
        EvenementLocal(
          id: id,
          type: 'sos',
          heure: heure,
          position: position,
          texte: p == null || p.isEmpty ? null : p,
        ),
      );
      await _garder();
      _notifier();
    }
    await file.alerteSos(id, alerte);
    return AlerteEnvoyee(
      id: id,
      position: position,
      nature: nature,
      etat: await file.etat('alerte_sos:$id'),
    );
  }

  /// Démarrage parti hors connexion puis refusé par le serveur à sa réception
  /// (adresse non confirmée, bateau d'un autre, navigation déjà en cours…) :
  /// le message du serveur est gardé et affiché sur l'écran de navigation ;
  /// la navigation reste sur le téléphone jusqu'à « Terminer la navigation »
  /// (NL-D-140).
  Future<void> verifierRefus() async {
    final n = _nav;
    if (n == null || n.refus != null) return;
    var refus = (await file.etat('demarrage:${n.id}')).refus;
    if (refus == null) {
      // Clôture automatique : les envois acquis après sont refusés ;
      // les positions automatiques s'arrêtent et le navigateur est prévenu
      // (NL-RG-ECO-12).
      for (final e in await base.elementsMisDeCote()) {
        if (e.navigationId == n.id && e.operation == 'evenement') {
          final r = (await file.etat(e.cle)).refus;
          if (r?.code == 'navigation_cloturee') refus = r;
        }
      }
    }
    if (refus == null) return;
    n.refus = refus.message.isEmpty ? refus.code : refus.message;
    _arreterAutomatiques();
    await _garder();
    _notifier();
  }

  /// Élément du journal modifié (texte) ou supprimé sur le serveur
  /// (NL-RG-JRN-06) : le journal du téléphone suit.
  Future<void> remplacerEvenement(
    String id, {
    String? texte,
    bool supprime = false,
  }) async {
    final n = _nav;
    if (n == null) return;
    final i = n.journal.indexWhere((e) => e.id == id);
    if (i < 0) return;
    if (supprime) {
      n.journal.removeAt(i);
    } else {
      final e = n.journal[i];
      n.journal[i] = EvenementLocal(
        id: e.id,
        type: e.type,
        heure: e.heure,
        position: e.position,
        texte: texte,
        dureeSecondes: e.dureeSecondes,
      );
    }
    await _garder();
    _notifier();
  }

  /// Nom donné par le serveur à la navigation en cours (NL-RG-NAV-17).
  Future<void> nommer(String nom) async {
    final n = _nav;
    if (n == null || n.nom == nom) return;
    n.nom = nom;
    await _garder();
    _notifier();
  }

  @override
  void dispose() {
    _ferme = true;
    _arreterAutomatiques();
    _abonnementReussis?.cancel();
    super.dispose();
  }
}
