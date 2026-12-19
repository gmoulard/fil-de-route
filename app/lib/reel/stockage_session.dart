import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

/// Jetons de la session et identifiant du téléphone, gardés dans les
/// préférences de l'application, sans chiffrement matériel (NL-RG-CPT-12, NL-D-116).
///
/// Sur iPhone, les jetons sont aussi gardés dans le trousseau, qui survit à
/// la désinstallation : réinstaller l'application retrouve le compte par
/// défaut (NL-RG-CPT-19).
class StockageSession {
  StockageSession(this._p, {this.trousseau});

  static Future<StockageSession> ouvrir() async {
    final s = StockageSession(
      await SharedPreferences.getInstance(),
      trousseau: !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS
          ? TrousseauIphone()
          : null,
    );
    await s.retrouverDuTrousseau();
    return s;
  }

  final SharedPreferences _p;

  /// Trousseau de l'iPhone ; vide ailleurs.
  final Trousseau? trousseau;

  /// Jetons du trousseau remis dans les préférences, après une réinstallation.
  Future<void> retrouverDuTrousseau() async {
    final t = trousseau;
    if (t == null) return;
    if (!ouverte) {
      try {
        final a = await t.lire(_acces), r = await t.lire(_renouvellement);
        if (a != null && r != null) {
          await _p.setString(_acces, a);
          await _p.setString(_renouvellement, r);
          final c = await t.lire(_compte);
          if (c != null) await _p.setString(_compte, c);
        }
      } catch (e) {
        debugPrint('Trousseau : $e');
      }
    }
    await _retrouverParDefautDuTrousseau(t);
  }

  Future<void> _retrouverParDefautDuTrousseau(Trousseau t) async {
    if (parDefautGarde) return;
    try {
      final a = await t.lire(_pdAcces), r = await t.lire(_pdRenouvellement);
      final c = await t.lire(_pdCompte);
      if (a == null || r == null || c == null) return;
      await _p.setString(_pdAcces, a);
      await _p.setString(_pdRenouvellement, r);
      await _p.setString(_pdCompte, c);
    } catch (e) {
      debugPrint('Trousseau : $e');
    }
  }

  Future<void> _versTrousseau(String cle, String? valeur) async {
    final t = trousseau;
    if (t == null) return;
    try {
      await t.ecrire(cle, valeur);
    } catch (e) {
      debugPrint('Trousseau : $e');
    }
  }

  /// Compte par défaut à créer au retour du réseau : l'avertissement a été
  /// accepté au premier lancement sans Internet (NL-RG-CPT-18, NL-D-266).
  static const _parDefautAttendu = 'roadlink.compteParDefautAttendu';
  bool get compteParDefautAttendu => _p.getBool(_parDefautAttendu) ?? false;
  Future<void> attendreCompteParDefaut(bool v) async {
    if (v) {
      await _p.setBool(_parDefautAttendu, true);
    } else {
      await _p.remove(_parDefautAttendu);
      await _p.remove(_bateauParDefaut);
    }
  }

  /// Identifiant du bateau « Mon bateau » tiré par le téléphone au premier
  /// lancement, repris par le serveur à la création du compte (NL-D-267).
  static const _bateauParDefaut = 'roadlink.bateauParDefautId';
  String? get bateauParDefautId => _p.getString(_bateauParDefaut);
  Future<String> tirerBateauParDefaut() async {
    final id = bateauParDefautId;
    if (id != null) return id;
    final nouveau = const Uuid().v4();
    await _p.setString(_bateauParDefaut, nouveau);
    return nouveau;
  }

  static const _acces = 'roadlink.jetonAcces';
  static const _renouvellement = 'roadlink.jetonRenouvellement';
  static const _expire = 'roadlink.sessionExpireLe';
  static const _appareil = 'roadlink.appareilId';
  static const _compte = 'roadlink.compteEmail';

  String? get jetonAcces => _p.getString(_acces);
  String? get jetonRenouvellement => _p.getString(_renouvellement);
  bool get ouverte => jetonAcces != null && jetonRenouvellement != null;

  /// Adresse du dernier compte connecté sur ce téléphone (changement de compte : NL-D-133).
  String? get compteEmail => _p.getString(_compte);
  Future<void> retenirCompte(String email) async {
    await _p.setString(_compte, email);
    await _versTrousseau(_compte, email);
  }

  Future<void> oublierCompte() async {
    await _p.remove(_compte);
    await _versTrousseau(_compte, null);
  }

  /// Enregistre une réponse `Session` du serveur.
  Future<void> enregistrer(Map<String, Object?> session) async {
    final a = session['jetonAcces'], r = session['jetonRenouvellement'];
    if (a is! String || r is! String) {
      throw const FormatException('Session sans jetons');
    }
    await _p.setString(_acces, a);
    await _p.setString(_renouvellement, r);
    await _versTrousseau(_acces, a);
    await _versTrousseau(_renouvellement, r);
    final e = session['expireLe'];
    if (e is String) await _p.setString(_expire, e);
  }

  /// Oublie les jetons ; l'identifiant du téléphone et la file d'attente restent (NL-RG-CPT-08).
  Future<void> effacer() async {
    await _p.remove(_acces);
    await _p.remove(_renouvellement);
    await _p.remove(_expire);
    await _versTrousseau(_acces, null);
    await _versTrousseau(_renouvellement, null);
  }

  // Compte par défaut gardé de côté (NL-RG-CPT-23, NL-D-289) : un seul par
  // téléphone, repris à la déconnexion de l'autre compte.
  static const _pdAcces = 'roadlink.parDefaut.jetonAcces';
  static const _pdRenouvellement = 'roadlink.parDefaut.jetonRenouvellement';
  static const _pdCompte = 'roadlink.parDefaut.compte';

  /// Vrai quand un compte par défaut est gardé de côté sur ce téléphone.
  bool get parDefautGarde =>
      _p.getString(_pdAcces) != null &&
      _p.getString(_pdRenouvellement) != null &&
      _p.getString(_pdCompte) != null;

  /// Jeton d'accès du compte par défaut gardé de côté.
  String? get jetonParDefautGarde => _p.getString(_pdAcces);

  /// Garde de côté la session ouverte, celle du compte par défaut, avant la
  /// connexion à un autre compte.
  Future<void> garderParDefaut() async {
    final a = jetonAcces, r = jetonRenouvellement, c = compteEmail;
    if (a == null || r == null || c == null) return;
    for (final (cle, v) in [
      (_pdAcces, a),
      (_pdRenouvellement, r),
      (_pdCompte, c),
    ]) {
      await _p.setString(cle, v);
      await _versTrousseau(cle, v);
    }
  }

  /// Reprend le compte par défaut gardé de côté comme session ouverte ;
  /// rend son compte (`par-defaut:<libellé>`), ou null s'il n'y en a pas.
  /// Il cesse d'être gardé de côté : il est la session.
  Future<String?> reprendreParDefaut() async {
    final a = _p.getString(_pdAcces), r = _p.getString(_pdRenouvellement);
    final c = _p.getString(_pdCompte);
    if (a == null || r == null || c == null) return null;
    await enregistrer({'jetonAcces': a, 'jetonRenouvellement': r});
    await _p.remove(_expire);
    await oublierParDefaut();
    return c;
  }

  /// Oublie le compte par défaut gardé de côté (fusionné, ou disparu).
  Future<void> oublierParDefaut() async {
    for (final cle in [_pdAcces, _pdRenouvellement, _pdCompte]) {
      await _p.remove(cle);
      await _versTrousseau(cle, null);
    }
  }

  static const _rappel = 'roadlink.rappelPremiereNavigationVu';
  static const _personnes = 'roadlink.personnesABord';

  /// Rappel affiché avant la première navigation sur ce téléphone (NL-RG-NAV-23).
  bool get rappelPremiereNavigationVu => _p.getBool(_rappel) ?? false;
  Future<void> voirRappelPremiereNavigation() => _p.setBool(_rappel, true);

  /// Nombre de personnes à bord de la navigation précédente, 1 la première
  /// fois (NL-RG-NAV-27).
  int get dernierNombrePersonnes => _p.getInt(_personnes) ?? 1;
  Future<void> retenirNombrePersonnes(int n) => _p.setInt(_personnes, n);

  static const _delai = 'roadlink.delaiSansPointMinutes';

  /// Délai « Pas de réseau » de la sortie précédente, 1 heure à la première
  /// (RG-SOR-02, D-38).
  int get dernierDelaiSansPoint => _p.getInt(_delai) ?? 60;
  Future<void> retenirDelaiSansPoint(int minutes) => _p.setInt(_delai, minutes);

  /// Navigation en cours sur ce téléphone, lue après un redémarrage par
  /// `RedemarrageRecepteur.kt` (« flutter.navigation_en_cours », NL-RG-NAV-12).
  static const _navigationEnCours = 'navigation_en_cours';
  bool get navigationEnCours => _p.getBool(_navigationEnCours) ?? false;
  Future<void> marquerNavigationEnCours(bool v) async {
    if (navigationEnCours != v) await _p.setBool(_navigationEnCours, v);
  }

  /// Exclusion de l'optimisation de la batterie déjà proposée, au premier
  /// démarrage d'une navigation (NL-RG-GPS-05).
  static const _batterie = 'roadlink.batterieProposee';
  bool get batterieProposee => _p.getBool(_batterie) ?? false;
  Future<void> proposerBatterie() => _p.setBool(_batterie, true);

  /// Langue choisie dans les paramètres ; vide : langue du téléphone (NL-RG-PRM-03).
  static const _langue = 'roadlink.langue';
  String? get langue => _p.getString(_langue);
  Future<void> choisirLangue(String? l) =>
      l == null ? _p.remove(_langue) : _p.setString(_langue, l);

  /// Unité de la vitesse dans « Vitesse & cap » (NL-RG-NAV-47), gardée sur le
  /// téléphone seulement ; vide : les nœuds.
  static const _cacheCarte = 'roadlink.cacheCarteMo';
  int? get cacheCarteMo => _p.getInt(_cacheCarte);
  Future<void> choisirCacheCarteMo(int mo) => _p.setInt(_cacheCarte, mo);

  static const _uniteVitesse = 'roadlink.uniteVitesse';
  String? get uniteVitesse => _p.getString(_uniteVitesse);
  Future<void> choisirUniteVitesse(String code) =>
      _p.setString(_uniteVitesse, code);

  /// « Réseau de mon téléphone » (NL-RG-PRM-10) : `orange`, `sfr`, `bouygues`,
  /// `free` ; vide : « Je ne sais pas ». Gardé aussi par le serveur pour ce
  /// téléphone (champ `operateur` de l'appareil).
  static const _operateur = 'roadlink.operateur';
  String? get operateur => _p.getString(_operateur);
  Future<void> choisirOperateur(String? code) =>
      code == null ? _p.remove(_operateur) : _p.setString(_operateur, code);

  /// Réglages « Mes sorties » et « SMS à mes amis » de RG-PRM-01 que le
  /// serveur ne garde pas encore (Q-35) : gardés sur le téléphone.
  static const _lienParAventure = 'roadlink.lienParAventure';
  bool get lienParAventure => _p.getBool(_lienParAventure) ?? true;
  Future<void> choisirLienParAventure(bool v) =>
      _p.setBool(_lienParAventure, v);

  static const _rappelArret = 'roadlink.rappelArret';
  bool get rappelArret => _p.getBool(_rappelArret) ?? true;
  Future<void> choisirRappelArret(bool v) => _p.setBool(_rappelArret, v);

  static const _veille = 'roadlink.veille';
  bool get veille => _p.getBool(_veille) ?? true;
  Future<void> choisirVeille(bool v) => _p.setBool(_veille, v);

  /// Délai de « En pause » vu par les amis, en minutes (30 par défaut).
  static const _delaiPause = 'roadlink.delaiPauseMinutes';
  int get delaiPauseMinutes => _p.getInt(_delaiPause) ?? 30;
  Future<void> choisirDelaiPause(int minutes) =>
      _p.setInt(_delaiPause, minutes);

  /// Durée du « Tout va bien » en tête, en heures (2 par défaut).
  static const _dureeToutVaBien = 'roadlink.dureeToutVaBienHeures';
  int get dureeToutVaBienHeures => _p.getInt(_dureeToutVaBien) ?? 2;
  Future<void> choisirDureeToutVaBien(int heures) =>
      _p.setInt(_dureeToutVaBien, heures);

  /// SMS « Tout va bien » aux amis, désactivé par défaut (RG-PRM-01).
  static const _smsToutVaBien = 'roadlink.smsToutVaBien';
  bool get smsToutVaBienLocal => _p.getBool(_smsToutVaBien) ?? false;

  /// Valeurs locales déjà choisies, à envoyer une fois au serveur (migration
  /// de D-66) : seulement celles qui existent.
  Map<String, Object> reglagesLocauxChoisis() => {
    if (_p.containsKey(_lienParAventure))
      'lienParAventure': _p.getBool(_lienParAventure)!,
    if (_p.containsKey(_rappelArret)) 'rappelArret': _p.getBool(_rappelArret)!,
    if (_p.containsKey(_veille)) 'veille': _p.getBool(_veille)!,
    if (_p.containsKey(_delaiPause))
      'delaiEnPauseMinutes': _p.getInt(_delaiPause)!,
    if (_p.containsKey(_dureeToutVaBien))
      'dureeToutVaBienEnTeteHeures': _p.getInt(_dureeToutVaBien)!,
  };

  Future<void> oublierReglagesLocaux() async {
    for (final k in [
      _lienParAventure,
      _rappelArret,
      _veille,
      _delaiPause,
      _dureeToutVaBien,
      _smsToutVaBien,
    ]) {
      await _p.remove(k);
    }
  }

  /// Identifiant du téléphone (`PUT /v1/appareils/{id}`), tiré au hasard à
  /// la première ouverture puis gardé.
  Future<String> appareilId() async {
    final id = _p.getString(_appareil);
    if (id != null) return id;
    final nouveau = const Uuid().v4();
    await _p.setString(_appareil, nouveau);
    return nouveau;
  }
}

/// Coffre de l'appareil pour les jetons (trousseau de l'iPhone).
abstract class Trousseau {
  Future<String?> lire(String cle);

  /// `null` efface.
  Future<void> ecrire(String cle, String? valeur);
}

class TrousseauIphone implements Trousseau {
  static const _s = FlutterSecureStorage(
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  @override
  Future<String?> lire(String cle) => _s.read(key: cle);

  @override
  Future<void> ecrire(String cle, String? valeur) =>
      valeur == null ? _s.delete(key: cle) : _s.write(key: cle, value: valeur);
}
