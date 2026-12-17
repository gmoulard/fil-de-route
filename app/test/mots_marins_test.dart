// Aucun mot marin dans les textes affichés, dans les cinq langues
// (TODO-5.2, RG-APP-07). Les textes sont lus dans lib/l10n/app_<langue>.arb.
//
// `_enAttente` liste les textes encore marins parce que l'écran ou la règle
// qui les remplace reste à faire ; chaque groupe cite son action. Un texte
// corrigé doit en sortir : l'essai échoue aussi si un texte de la liste ne
// contient plus aucun mot marin.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Mots marins, par langue : mots entiers, majuscules ignorées.
const _motsMarins = <String, List<String>>{
  'fr': [
    'bateau', 'bateaux', 'navigation', 'navigations', 'navigateur',
    'navigateurs', 'naviguer', 'navire', 'mer', 'marin', 'marins', 'marine',
    'skipper', 'chef de bord', 'équipage', 'à bord', 'voilier', 'nœud',
    'nœuds', "port d'attache", 'VHF', 'mayday', 'mouillage',
    'journal de bord', 'journaux de bord', 'log de nav', 'mille', 'milles',
  ],
  'en': [
    'boat', 'boats', 'sailing', 'sail', 'voyage', 'voyages', 'skipper',
    'skippers', 'crew', 'on board', 'at sea', 'sea', 'sailor', 'sailors',
    'knot', 'knots', 'vessel', 'navigator', 'navigators', 'harbour',
    'harbor', 'VHF', 'mayday', 'mile', 'miles',
  ],
  'es': [
    'barco', 'barcos', 'navegación', 'navegaciones', 'navegante',
    'navegantes', 'patrón', 'tripulación', 'a bordo', 'mar', 'nudo', 'nudos',
    'bitácora', 'velero', 'VHF', 'mayday', 'milla', 'millas',
  ],
  'it': [
    'barca', 'barche', 'navigazione', 'navigazioni', 'navigatore',
    'navigatori', 'skipper', 'equipaggio', 'a bordo', 'mare', 'nodi',
    'giornale di bordo', 'giornali di bordo', 'VHF', 'mayday', 'miglio',
    'miglia',
  ],
  'de': [
    'boot', 'boote', 'boots', 'bootes', 'törn', 'törns', 'skipper', 'crew',
    'an bord', 'see', 'segeln', 'segel', 'knoten', 'logbuch', 'logbüchern',
    'VHF', 'mayday', 'meile', 'meilen', 'seemeilen',
  ],
};

/// Textes qui ne sont pas des phrases : « mar » y est l'abréviation de mars.
const _horsEssai = {'logMonths'};

/// Textes encore marins, en attendant leur action.
const _enAttente = <String, List<String>>{
  // TODO-5.2 : fiche bateau, chef de bord, personnes à bord, destination,
  // démonstration, encore utilisés par les écrans.
  'TODO-5.2': [
    'boat', 'boatAdd', 'boatDelete', 'boatDeleteBody', 'boatDeleteTitle',
    'boatDeleteTripsTitle', 'boatDeleted', 'boatHomePort', 'boatMotorboat',
    'boatNew', 'boatPhoto', 'boatSailboat', 'boatSaved', 'boatSpeed',
    'boatsNone', 'settingsBoats', 'followBoatSheet', 'detailLaterFields',
    'sosReelChooseBoat', 'sosReelNoBoat', 'sosReelMotorboat',
    'sosReelSailboat', 'sosAfterUnknownBoat', 'sosSmsSecond',
    'sosConfirmText', 'sosProblemTemplate', 'joinQuestion', 'recapSkipper',
    'sosSmsChief', 'personsOnBoard', 'sosSmsPersons', 'destinationNoName',
    'chooseFollowerText', 'chooseNavigatorText', 'chooseNavigatorTitle',
  ],
  // TODO-5.8 : SOS à terre, avec les textes de docs/textes/.
  'TODO-5.8': [
    'sosButton', 'sosQuestion', 'sosAfterStep1', 'sosAfterStep2',
    'sosAfterStep4', 'sosAfterStep5', 'sosSmsProcedure',
    'sosSmsProcedureNoPhone', 'homeDistressHint', 'iosSosOffline',
    'firstVoyageText',
  ],
  // TODO-1.3 : avertissement de sécurité.
  'TODO-1.3': [
    'warningSection2Body', 'warningSection3Title', 'warningSection3Body',
  ],
  // TODO-5.11 : kilomètres et km/h au lieu des milles et des nœuds.
  'TODO-5.11': [
    'distanceNm', 'distanceTravelled', 'logMile', 'logMiles', 'nearPlace',
    'knotsUnit',
  ],
  // TODO-5.3 : image de fond par défaut.
  'TODO-5.3': ['backgroundDefault'],
  // Q-16 : nom de la liste des sorties (« Log de nav »).
  'Q-16': ['logNav', 'logOfBoat', 'logOfSkipperBoat'],
};

RegExp _motif(List<String> mots) => RegExp(
  '(?<![\\p{L}\\p{N}_])(${mots.map(RegExp.escape).join('|')})(?![\\p{L}\\p{N}_])',
  caseSensitive: false,
  unicode: true,
);

/// Textes de [langue] ; les variables simples ({name}) sont retirées.
Map<String, String> _textes(String langue) {
  final arb =
      jsonDecode(File('lib/l10n/app_$langue.arb').readAsStringSync())
          as Map<String, dynamic>;
  return {
    for (final e in arb.entries)
      if (!e.key.startsWith('@') &&
          e.value is String &&
          !_horsEssai.contains(e.key))
        e.key: (e.value as String).replaceAll(RegExp(r'\{\w+\}'), ''),
  };
}

void main() {
  final enAttente = {for (final l in _enAttente.values) ...l};

  for (final langue in _motsMarins.keys) {
    test('aucun mot marin dans les textes « $langue » (RG-APP-07)', () {
      final motif = _motif(_motsMarins[langue]!);
      final fautes = <String>[];
      _textes(langue).forEach((cle, texte) {
        final m = motif.firstMatch(texte);
        if (m != null && !enAttente.contains(cle)) {
          fautes.add('$cle : « ${m.group(0)} » dans « $texte »');
        }
      });
      expect(fautes, isEmpty, reason: fautes.join('\n'));
    });
  }

  test('chaque texte en attente existe et contient encore un mot marin', () {
    final toutes = {
      for (final langue in _motsMarins.keys) langue: _textes(langue),
    };
    final perimes = <String>[
      for (final cle in enAttente)
        if (!_motsMarins.keys.any(
          (l) => _motif(_motsMarins[l]!).hasMatch(toutes[l]![cle] ?? ''),
        ))
          cle,
    ];
    expect(
      perimes,
      isEmpty,
      reason: 'À retirer de _enAttente : ${perimes.join(', ')}',
    );
  });
}
