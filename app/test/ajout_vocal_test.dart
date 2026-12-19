import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:roadlink/reel/base_locale.dart';
import 'package:roadlink/reel/medias.dart';
import 'package:roadlink/reel/stockage_session.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'faux_serveur.dart';

/// Ajout d'une note vocale au logbook après la sortie (RG-LOG-04).
void main() {
  test('note vocale ajoutée à une sortie terminée : audio/mp4, durée, fichier envoyé', () async {
    SharedPreferences.setMockInitialValues({});
    final serveur = FauxServeur();
    final session = await StockageSession.ouvrir();
    await session.enregistrer({
      'jetonAcces': 'A1',
      'jetonRenouvellement': 'R1',
    });
    final depot = serveur.depot(session, BaseMemoire(), medias: FauxMedias());
    final f = File('${Directory.systemTemp.path}/vocal-essai.m4a')
      ..writeAsBytesSync([1, 2, 3]);
    await depot.ajouterAuJournal(
      'n0',
      evenementId: 'voc0',
      vocal: FichierMedia(f.path, 3),
      dureeVocalSecondes: 12,
    );
    final e = serveur.ajoutsN0.single;
    expect(e['type'], 'ajout');
    expect(e['fichier'], {
      'typeMedia': 'audio/mp4',
      'tailleOctets': 3,
      'dureeSecondes': 12,
    });
    expect(serveur.appels, contains('PUT /v1/fichiers/voc0'));
  });
}
