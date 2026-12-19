import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data.dart';
import '../depot/depot.dart';
import '../l10n/app_localizations.dart';
import '../reel/api.dart';
import '../reel/conduite.dart';
import '../reel/depot_reel.dart';
import '../reel/file_attente.dart';
import '../reel/gps.dart';
import '../reel/medias.dart';
import '../reel/sms.dart';
import '../reel/sms_navigation.dart';
import '../reel/telephone.dart';
import '../theme.dart';
import 'partir_a_plusieurs.dart';
import 'carte_cap.dart';
import 'pied.dart';
import 'recapitulatif_reel.dart';
import 'compte_par_defaut.dart';
import 'connexion.dart';
import 'home.dart';
import 'mode_nuit.dart';
import 'navigation.dart';
import 'suivi_reel.dart';
import 'veille_reel.dart';

/// Écrans de la navigation de la vraie application (NL-D-127) : mêmes écrans que
/// la démonstration (`navigation.dart`), branchés sur le serveur par
/// [ConduiteNavigation] et la file d'attente.

DepotReel _depot(BuildContext context) => DepotScope.of(context) as DepotReel;

/// Résultat de chaque circuit d'un envoi, affiché dans la fenêtre « OK »
/// (NL-RG-COM-03) : serveur, puis SMS (Android seulement, NL-RG-IOS-02).
List<String> lignesResultat(
  AppLocalizations l,
  EtatEnvoi etat, {
  (IssueSms, int)? sms,
}) => [
  if (etat.refuse)
    l.voyageRefused(
      etat.refus!.message.isEmpty ? l.errorGeneric : etat.refus!.message,
    )
  else
    etat.recu ? l.serverSent : l.serverQueued,
  if (sms != null) ?ligneSms(l, sms.$1, nombre: sms.$2),
];

/// Explication de l'autorisation d'envoi de SMS, au démarrage d'une
/// navigation et non au premier SOS (NL-RG-AND-02, étude des autorisations
/// § 4), quand un ami a un numéro ou que le navigateur reçoit la copie
/// des SMS ; « Ouvrir les paramètres » mène à la page de l'application
/// dans les paramètres d'Android, sans demande à l'écran, qu'Android bloque
/// pour une application installée hors Google Play (NL-D-286).
Future<void> demanderSms(BuildContext context, DepotReel depot) async {
  final canal = depot.canalSms;
  // iPhone : aucune permission à demander (NL-D-303).
  if (!canal.automatique || await canal.autorise()) return;
  // Amis avec un numéro, ou copie des SMS au navigateur (NL-RG-SMS-08).
  final utile =
      (depot.profil?.telephone?.trim().isNotEmpty ?? false) ||
      depot.contacts.any((c) => c.telephone?.isNotEmpty ?? false);
  if (!utile || !context.mounted) return;
  final l = AppLocalizations.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: const Icon(Icons.sms_outlined, color: NlColors.teal, size: 36),
      title: Text(l.smsPermissionTitle),
      content: Text(l.smsPermissionExplain),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(l.later),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(l.smsPermissionOpen),
        ),
      ],
    ),
  );
  if (ok == true) await canal.ouvrirParametres();
}

/// Au premier démarrage d'une navigation sur Android : explication, réglages
/// de la marque du téléphone, puis demande d'exclusion de l'optimisation de
/// la batterie (NL-RG-GPS-05) ; autorisation des notifications (Android 13 et
/// plus), sans laquelle la notification de la navigation n'apparaît pas.
Future<void> proposerBatterie(BuildContext context, DepotReel depot) async {
  final tel = depot.telephone;
  if (tel == null) return;
  try {
    if (!await tel.notificationsAutorisees()) await tel.demanderNotifications();
    if (depot.session.batterieProposee || await tel.batterieExclue()) return;
    final marque = marqueBatterie(await tel.fabricant());
    if (!context.mounted) return;
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.battery_alert, color: NlColors.teal, size: 36),
        title: Text(l.batteryTitle),
        content: Text(
          '${l.batteryExplain}\n\n${switch (marque) {
            'samsung' => l.batterySamsung,
            'xiaomi' => l.batteryXiaomi,
            _ => l.batteryOther,
          }}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.later),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.batteryOpen),
          ),
        ],
      ),
    );
    await depot.session.proposerBatterie();
    if (ok == true) await tel.demanderExclusionBatterie();
  } catch (e) {
    debugPrint('Batterie : $e');
  }
}

/// Nom affiché d'un type de sortie (RG-TYP-08, D-68) : les quatre types de
/// base sont traduits, le nom enregistré (français) reste l'identité
/// (`cleType`) ; un type créé par le voyageur s'affiche tel quel.
String nomTypeAffiche(AppLocalizations l, String nom) => switch (cleType(nom)) {
  'balade' => l.outingTypeBaseWalk,
  'marche' => l.outingTypeBaseMarch,
  'roller' => l.outingTypeBaseSkate,
  'velo' => l.outingTypeBaseBike,
  _ => nom,
};

/// Clé de comparaison de deux types de sortie (RG-TYP-02) : sans
/// majuscules, accents ni espaces en trop.
String cleType(String s) {
  const accents = {
    'à': 'a',
    'â': 'a',
    'ä': 'a',
    'á': 'a',
    'ã': 'a',
    'ç': 'c',
    'é': 'e',
    'è': 'e',
    'ê': 'e',
    'ë': 'e',
    'í': 'i',
    'î': 'i',
    'ï': 'i',
    'ì': 'i',
    'ñ': 'n',
    'ó': 'o',
    'ô': 'o',
    'ö': 'o',
    'ò': 'o',
    'õ': 'o',
    'ú': 'u',
    'û': 'u',
    'ü': 'u',
    'ù': 'u',
    'ÿ': 'y',
    'œ': 'oe',
    'æ': 'ae',
    'ß': 'ss',
  };
  final b = StringBuffer();
  for (final c in s.trim().toLowerCase().split('')) {
    b.write(accents[c] ?? c);
  }
  return b.toString().replaceAll(RegExp(r'\s+'), ' ');
}

// ---------------------------------------------------------------- démarrage

/// « Partir » : écran de départ, avec le choix du type de sortie
/// (RG-TYP-01 à RG-TYP-04, D-44). Les types du compte sont les « bateaux »
/// `fil_de_route` de l'API commune, du dernier utilisé au plus ancien ; un
/// type est créé au départ s'il n'existe pas encore.
Future<void> openStartReel(BuildContext context) async {
  final depot = _depot(context);
  final bateaux = depot.bateaux.toList();
  if (!context.mounted) return;
  await Navigator.of(
    context,
  ).push(MaterialPageRoute(builder: (_) => StartReelScreen(bateaux: bateaux)));
}

/// Écran de démarrage (cahier des charges §5.3) de la vraie application.
/// Fond des cartes d'alerte, lisible en thème clair comme en sombre.
Color _fondAlerte(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? NlColors.betaBgDark
    : const Color(0xFFFBE9E9);

class StartReelScreen extends StatefulWidget {
  const StartReelScreen({super.key, required this.bateaux});
  final List<BateauNl> bateaux;

  @override
  State<StartReelScreen> createState() => _StartReelScreenState();
}

class _StartReelScreenState extends State<StartReelScreen> {
  /// Les quatre types de base (RG-TYP-01).
  static const typesDeBase = ['Balade', 'Marche', 'Roller', 'Vélo'];

  /// Types proposés : ceux du compte encore en service, du dernier utilisé
  /// au plus ancien, puis les types de base absents (RG-TYP-03).
  late final List<String> types =
      [
        for (final n in [
          ...widget.bateaux.where((b) => !b.masque).map((b) => b.nom.trim()),
          ...typesDeBase,
        ])
          if (n.isNotEmpty) n,
      ].fold<List<String>>([], (l, n) {
        if (!l.any((x) => cleType(x) == cleType(n))) l.add(n);
        return l;
      });

  /// Type choisi : celui de la dernière sortie, « Balade » à la première
  /// (RG-TYP-04).
  late String type = types.first;

  /// « Autre » : champ de 20 caractères au plus (RG-TYP-02).
  bool autreOuvert = false;
  final autre = TextEditingController();
  // RG-SOR-02 : nom de l'aventure, facultatif.
  final nomSortie = TextEditingController();

  /// RG-SOR-02, D-38, D-39 : délai « Pas de réseau », de 15 minutes à
  /// 12 heures par quart d'heure ; celui de la sortie précédente.
  int? delai;

  /// Personnes cochées « E-mail » (alertes du serveur : e-mails et
  /// notifications) et « SMS » (SMS du téléphone), toutes cochées au départ
  /// (NL-RG-NAV-25, NL-D-166).
  Set<String>? alertees;
  Set<String>? alerteesSms;

  Map<String, bool>? smsParType;
  bool? smsActifs;
  bool envoi = false;

  /// Personnes ajoutées par « Ajouter une personne » (NL-RG-NAV-26) : nouveaux
  /// contacts, cochés, enregistrés au démarrage avec le périmètre choisi
  /// (NL-RG-PAR-02) ; « Cette navigation seulement » vise la navigation qui
  /// démarre.
  final nouvelles = <({String id, Contact c, String perimetre})>[];

  @override
  void dispose() {
    autre.dispose();
    nomSortie.dispose();
    super.dispose();
  }

  /// Personnes alertées : tous les amis (NL-RG-NAV-25, NL-D-176).
  List<ContactNl> _alertables(Depot d) => d.contacts.toList();

  /// « E-mail » possible : adresse connue ou compte de l'ami (notifications).
  static bool _emailPossible(ContactNl c) =>
      (c.email?.trim().isNotEmpty ?? false) || c.utilisateurId != null;

  /// « SMS » possible : numéro connu (NL-RG-SMS-01, NL-RG-SOS-05).
  static bool _smsPossible(ContactNl c) =>
      c.telephone?.trim().isNotEmpty ?? false;

  /// Paramètres de cette navigation seulement (NL-RG-NAV-06) : copie des
  /// paramètres généraux, modifiée par « Paramètres de cette navigation ».
  ParametresGeneraux? _parametres(Depot d) {
    final p = d.parametres;
    if (p == null && smsActifs == null) return null;
    return ParametresGeneraux(
      smsActifs: smsActifs ?? p?.smsActifs ?? true,
      smsParType: {...?p?.smsParType, ...?smsParType},
      photoEnMms: p?.photoEnMms ?? false,
      frequenceParDefaut: p?.frequenceParDefaut ?? 30,
    );
  }

  static const _typesSms = {
    'debut': SmsType.start,
    'positionsManuelles': SmsType.manualPosition,
    'notes': SmsType.note,
    'photos': SmsType.photo,
    'notesVocales': SmsType.voice,
    'incidents': SmsType.incident,
    'fin': SmsType.end,
  };

  Future<void> _reglages(Depot d) async {
    final l = AppLocalizations.of(context);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          final p = _parametres(d);
          final actifs = p?.smsActifs ?? true;
          void changer(void Function() f) {
            setState(f);
            setSheet(() {});
          }

          return SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  SwitchListTile(
                    title: Text(
                      l.smsEnabled,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    value: actifs,
                    onChanged: (v) => changer(() => smsActifs = v),
                  ),
                  for (final e in _typesSms.entries)
                    SwitchListTile(
                      title: Text(smsTypeLabel(l, e.value)),
                      value: p?.smsParType[e.key] ?? smsParDefaut(e.key),
                      onChanged: actifs
                          ? (v) => changer(() => (smsParType ??= {})[e.key] = v)
                          : null,
                    ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(l.sosAlwaysSent),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Explication avant la demande d'autorisation de localisation (NL-RG-AND-02).
  Future<void> _expliquerPosition() async {
    final l = AppLocalizations.of(context);
    final gps = _depot(context).positions;
    if (gps is! GpsTelephone || await gps.autorisee() || !mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.my_location, color: NlColors.teal, size: 36),
        title: Text(l.locationTitle),
        content: Text(l.locationExplain),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.ok)),
        ],
      ),
    );
  }

  /// « Ajouter une personne » (NL-RG-NAV-26) : nom, téléphone ou e-mail, puis
  /// ce que l'ami verra (NL-RG-PAR-02).
  Future<void> _ajouterPersonne() async {
    final l = AppLocalizations.of(context);
    final c = await Navigator.of(
      context,
    ).push<Contact>(MaterialPageRoute(builder: (_) => const AddPersonScreen()));
    if (c == null || !mounted) return;
    // NL-D-215 : les deux portées en deux boutons, aux couleurs du thème (NL-D-207).
    final perimetre = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.scopeTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton(
              key: const Key('add-scope-voyage'),
              onPressed: () => Navigator.pop(ctx, 'navigation'),
              child: Text(l.scopeThisVoyage, textAlign: TextAlign.center),
            ),
            const SizedBox(height: 12),
            FilledButton(
              key: const Key('add-scope-navigator'),
              onPressed: () => Navigator.pop(ctx, 'navigateur'),
              child: Text(l.scopeNavigator, textAlign: TextAlign.center),
            ),
          ],
        ),
      ),
    );
    if (perimetre == null || !mounted) return;
    final id = _depot(context).file.nouvelId();
    setState(() {
      nouvelles.add((id: id, c: c, perimetre: perimetre));
      if (c.email?.trim().isNotEmpty ?? false) alertees!.add(id);
      if (c.phone?.trim().isNotEmpty ?? false) alerteesSms!.add(id);
    });
  }

  /// Nouveaux amis enregistrés une fois la navigation démarrée, invités avec
  /// le périmètre choisi (NL-RG-CTC-01, NL-RG-CTC-04, NL-D-176).
  Future<void> _enregistrerNouvelles(
    DepotReel depot,
    String navigationId,
  ) async {
    for (final x in nouvelles) {
      await depot.compte.ajouterContact(
        id: x.id,
        nom: x.c.name,
        telephone: x.c.phone,
        email: x.c.email,
        perimetre: x.perimetre,
        navigationId: navigationId,
      );
    }
  }

  /// « Bateau » de l'API commune pour le type choisi (D-44) : le type du
  /// compte de même nom (sans majuscules, accents ni espaces en trop), sinon
  /// créé ; le serveur rend l'existant s'il a été retiré (RG-TYP-02).
  Future<BateauNl> _bateauDuType(DepotReel depot) async {
    final nom = (autreOuvert ? autre.text : type).trim();
    for (final b in widget.bateaux.where((b) => !b.masque)) {
      if (cleType(b.nom) == cleType(nom)) return b;
    }
    return depot.enregistrerBateau(null, {
      'nom': nom,
      'type': 'sortie',
      'application': 'fil_de_route',
    });
  }

  /// RG-SOR-02 : nom choisi au départ, donné au serveur après le début ;
  /// sans nom, le type et la date : « Balade du 17 décembre ».
  Future<void> _nommer(DepotReel depot, String id, String type) async {
    var nom = nomSortie.text.trim();
    if (nom.isEmpty) {
      final l = AppLocalizations.of(context);
      final date = DateFormat.MMMMd(l.localeName).format(DateTime.now());
      nom = l.defaultOutingName(nomTypeAffiche(l, type), date);
    }
    try {
      await depot.modifierNavigation(id, {'nom': nom});
    } catch (e) {
      debugPrint('Nom de la sortie non envoyé : $e');
    }
  }

  Future<void> _demarrer() async {
    final depot = _depot(context);
    final l = AppLocalizations.of(context);
    // RG-TYP-02 : « Autre » demande un nom.
    if (autreOuvert && autre.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.fieldRequired)));
      return;
    }
    // NL-RG-CPT-20 : compte par défaut sans nom, nom demandé avant le premier
    // envoi aux amis.
    if (!await demanderNomSiBesoin(context)) return;
    if (!mounted) return;
    setState(() => envoi = true);
    try {
      await _expliquerPosition();
      if (!mounted) return;
      await demanderSms(context, depot);
      if (!mounted) return;
      await proposerBatterie(context, depot);
      await depot.autoriserAvisDeCloture();
      final n = await depot.demarrer(
        bateau: await _bateauDuType(depot),
        personnesABord: 1, // RG-APP-07 : pas de personnes à bord
        personnesAlertees: alertees!.toList(),
        personnesSms: depot.canalSms.disponible ? alerteesSms!.toList() : null,
        casesAmis: NavigationLocale.cases(
          [
            for (final c in _alertables(depot)) c.id,
            for (final x in nouvelles) x.id,
          ],
          email: alertees!,
          sms: depot.canalSms.disponible ? alerteesSms! : null,
        ),
        parametres: _parametres(depot),
        delaiSansPointMinutes: delai ?? depot.session.dernierDelaiSansPoint,
      );
      if (!mounted) return;
      await _nommer(depot, n.id, (autreOuvert ? autre.text : type).trim());
      if (!mounted) return;
      await _enregistrerNouvelles(depot, n.id);
      final etat = await depot.file.etat('demarrage:${n.id}');
      // Lien public donné par le serveur, pour le SMS de début (NL-D-247).
      if (etat.recu) await depot.relireLienPublic();
      // SMS de début (NL-RG-NAV-08, NL-RG-SMS-03), laissé au serveur sans la
      // permission quand il a reçu le début (NL-D-350).
      final sms = depot.canalSms.disponible
          ? await depot.sms.ordinaire(
              n,
              'debut',
              defaut: depot.parametres,
              position: n.journal.firstOrNull?.position,
              recu: etat.recu,
            )
          : null;
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => NavigationReelScreen(
            resultat: (l.voyageStarted, lignesResultat(l, etat, sms: sms)),
          ),
        ),
      );
    } on RefusDemarrage catch (r) {
      if (mounted) await _refus(r);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(messageErreur(l, e))));
    } finally {
      if (mounted) setState(() => envoi = false);
    }
  }

  /// Démarrage refusé : quota épuisé (NL-RG-ECO-04, avec l'heure du retour des
  /// minutes et l'abonnement) ou message du serveur.
  Future<void> _refus(RefusDemarrage r) {
    final l = AppLocalizations.of(context);
    final quand = r.disponibleLe;
    final texte = r.quotaEpuise
        ? (quand == null
              ? l.startQuotaExhaustedNoDate
              : l.startQuotaExhausted(fmtDate(l, quand.toLocal())))
        : (r.erreur?.message.isNotEmpty == true
              ? r.erreur!.message
              : l.errorGeneric);
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.startRefused),
        content: Text(texte, key: const Key('start-refused')),
        actions: [
          if (r.quotaEpuise)
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const QuotaScreen()));
              },
              child: Text(l.menuQuota),
            ),
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.ok)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final depot = _depot(context);
    final l = AppLocalizations.of(context);
    final alertables = _alertables(depot);
    final smsCircuit = depot.canalSms.disponible;
    alertees ??= {
      for (final c in alertables)
        if (_emailPossible(c)) c.id,
    };
    alerteesSms ??= {
      for (final c in alertables)
        if (_smsPossible(c)) c.id,
    };
    // NL-TODO-5.14, NL-D-298 : amis dans un tableau sans bordure, colonnes nom,
    // « E-mail » et « SMS » (NL-RG-IOS-02).
    final petit = Theme.of(context).textTheme.bodySmall;
    TableRow choix(
      String id,
      String nom, {
      required bool email,
      required bool sms,
      String? note,
    }) => TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: note == null
              ? Text(nom)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(nom),
                    Text(note, style: petit),
                  ],
                ),
        ),
        Center(
          child: Checkbox(
            key: Key('alert-email-$id'),
            value: alertees!.contains(id),
            onChanged: email
                ? (v) => setState(
                    () => v == true ? alertees!.add(id) : alertees!.remove(id),
                  )
                : null,
          ),
        ),
        if (smsCircuit)
          Center(
            child: Checkbox(
              key: Key('alert-sms-$id'),
              value: alerteesSms!.contains(id),
              onChanged: sms
                  ? (v) => setState(
                      () => v == true
                          ? alerteesSms!.add(id)
                          : alerteesSms!.remove(id),
                    )
                  : null,
            ),
          ),
      ],
    );
    return Scaffold(
      appBar: AppBar(title: Text(l.startVoyage)),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // RG-TYP-01 à RG-TYP-04, D-44 : type de sortie à la place
                // du bateau.
                Text(
                  l.outingType,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                Wrap(
                  key: const Key('start-types'),
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final t in types)
                      ChoiceChip(
                        key: Key('start-type-$t'),
                        label: Text(nomTypeAffiche(l, t)),
                        selected: !autreOuvert && type == t,
                        onSelected: (_) => setState(() {
                          type = t;
                          autreOuvert = false;
                        }),
                      ),
                    ChoiceChip(
                      key: const Key('start-type-other'),
                      label: Text(l.outingTypeOther),
                      selected: autreOuvert,
                      onSelected: (_) => setState(() => autreOuvert = true),
                    ),
                  ],
                ),
                if (autreOuvert) ...[
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('start-type-other-name'),
                    controller: autre,
                    autofocus: true,
                    maxLength: 20,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      labelText: l.outingTypeOtherName,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                // RG-SOR-02 : nom de l'aventure, facultatif.
                TextField(
                  key: const Key('start-name'),
                  controller: nomSortie,
                  maxLength: 80,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: l.outingName,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                // RG-SOR-02, D-38, D-39 : délai « Pas de réseau ».
                DropdownButtonFormField<int>(
                  key: const Key('start-no-network-delay'),
                  initialValue:
                      delai ?? _depot(context).session.dernierDelaiSansPoint,
                  decoration: InputDecoration(
                    labelText: l.noNetworkDelay,
                    border: const OutlineInputBorder(),
                  ),
                  items: [
                    for (var m = 15; m <= 720; m += 15)
                      DropdownMenuItem(value: m, child: Text(dureeDelai(m))),
                  ],
                  onChanged: envoi ? null : (m) => setState(() => delai = m),
                ),
                // RG-APP-07 : pas de destination.
                const SizedBox(height: 20),
                // NL-TODO-5.13, NL-TODO-5.14 : « Début de navigation » au-dessus des
                // personnes alertées, puis « Paramètres de cette navigation ».
                FilledButton(
                  key: const Key('start-send'),
                  onPressed: envoi ? null : _demarrer,
                  child: envoi
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l.sendStart),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    key: const Key('start-settings'),
                    icon: const Icon(Icons.tune),
                    label: Text(l.voyageSettings),
                    onPressed: () => _reglages(depot),
                  ),
                ),
                const SizedBox(height: 8),
                // NL-RG-NAV-25 : amis alertés, tous cochés.
                Text(
                  l.alertedFriends,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                // NL-D-359 : sans aucun ami, personne ne recevra le SOS.
                if (alertables.isEmpty && nouvelles.isEmpty)
                  Text(
                    l.noAlertablePerson,
                    key: const Key('start-no-friend'),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                else
                  // NL-RG-NAV-25, NL-D-298 : cases « E-mail » et « SMS » par ami ;
                  // le SOS part à tous les amis.
                  Table(
                    key: const Key('alerted-table'),
                    columnWidths: const {
                      0: FlexColumnWidth(),
                      1: FixedColumnWidth(60),
                      2: FixedColumnWidth(60),
                    },
                    defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                    children: [
                      TableRow(
                        children: [
                          const SizedBox.shrink(),
                          Center(child: Text(l.alertByEmail, style: petit)),
                          if (smsCircuit)
                            Center(child: Text(l.alertBySms, style: petit)),
                        ],
                      ),
                      for (final c in alertables)
                        choix(
                          c.id,
                          c.nom,
                          email: _emailPossible(c),
                          sms: _smsPossible(c),
                        ),
                      for (final x in nouvelles)
                        choix(
                          x.id,
                          x.c.name,
                          email: x.c.email?.trim().isNotEmpty ?? false,
                          sms: x.c.phone?.trim().isNotEmpty ?? false,
                          note: l.addPersonPending,
                        ),
                    ],
                  ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    key: const Key('start-add-person'),
                    icon: const Icon(Icons.person_add_alt),
                    label: Text(l.addPerson),
                    onPressed: _ajouterPersonne,
                  ),
                ),
                // NL-RG-IOS-02, NL-RG-IOS-04 : sur iPhone, SMS préremplis à envoyer
                // soi-même ; amis sans e-mail.
                if (depot.plateforme == 'ios') ...[
                  Card(
                    color: _fondAlerte(context),
                    child: ListTile(
                      leading: const Icon(
                        Icons.phone_iphone,
                        color: NlColors.alert,
                      ),
                      title: Text(
                        l.iosStartWarning,
                        key: const Key('ios-start-warning'),
                      ),
                      subtitle: () {
                        final sansEmail = [
                          for (final c in depot.contacts)
                            if (!_emailPossible(c)) c.nom,
                        ];
                        return sansEmail.isEmpty
                            ? null
                            : Text(
                                l.iosStartNoEmail(sansEmail.join(', ')),
                                key: const Key('ios-no-email'),
                              );
                      }(),
                    ),
                  ),
                ],
                // Plus d'encadré « Sans autorisation d'envoi de SMS… » ni
                // « Vous n'avez aucun ami… » / « aucun ami coché » (NL-D-280).
                const SizedBox(height: 16),
                const PiedDePage(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- navigation

/// Écran de navigation en cours (cahier des charges §5.4) de la vraie
/// application. Aucune carte (NL-RG-NAV-09).
class NavigationReelScreen extends StatelessWidget {
  const NavigationReelScreen({super.key, this.resultat});

  /// Résultat du démarrage à afficher à l'ouverture (NL-RG-COM-03).
  final (String, List<String>)? resultat;

  /// Le thème de nuit est au-dessus de l'état de l'écran : ses boîtes de
  /// dialogue le prennent aussi (NL-RG-NAV-46).
  @override
  Widget build(BuildContext context) =>
      ThemeNuit(child: _NavigationReel(resultat: resultat));
}

class _NavigationReel extends StatefulWidget {
  const _NavigationReel({this.resultat});
  final (String, List<String>)? resultat;

  @override
  State<_NavigationReel> createState() => _NavigationReelScreenState();
}

class _NavigationReelScreenState extends State<_NavigationReel> {
  Timer? ticker;
  bool envoi = false;
  bool propositionOuverte = false;
  bool veilleOuverte = false;

  /// Fin confirmée, envoi en cours : l'écran dit « Navigation terminée, en
  /// cours d'envoi » au lieu de « Aucune navigation en cours » (NL-D-166).
  bool finEnCours = false;

  /// RG-VEI-02, RG-VEI-03 : « Tout va bien ? » après 1 heure à moins de 50
  /// mètres ; « Tout va bien » et « Je suis rentré » répondent, « SOS »
  /// ouvre le SOS ; sans réponse en 10 minutes, tous les amis sont prévenus.
  void _questionVeille(DepotReel depot) {
    if (veilleOuverte ||
        propositionOuverte ||
        envoi ||
        !depot.conduite.questionVeille(active: depot.veille)) {
      return;
    }
    veilleOuverte = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final r = await showDialog<ReponseVeille>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const QuestionVeille(),
      );
      if (!mounted) return;
      switch (r) {
        case ReponseVeille.toutVaBien:
          await depot.conduite.toutVaBien();
          await depot.conduite.veilleRepondue();
        case ReponseVeille.rentre:
          await depot.conduite.veilleRepondue();
          if (mounted) await _terminer(depot, confirme: true);
        case ReponseVeille.sos:
          await depot.conduite.veilleRepondue();
          if (mounted) await confirmSosReel(context);
        case ReponseVeille.silence:
          await depot.conduite.neRepondPas();
        case null:
          break;
      }
      veilleOuverte = false;
    });
  }

  /// NL-RG-NAV-24 : « Terminer la navigation » ou « Continuer » après 2 heures
  /// sans éloignement de plus de 20 mètres.
  void _proposerFin(DepotReel depot) {
    if (propositionOuverte ||
        envoi ||
        !depot.rappelArret ||
        !depot.conduite.propositionFin) {
      return;
    }
    propositionOuverte = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final l = AppLocalizations.of(context);
      final fin = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: Text(l.endVoyageQuestion),
          content: Text(l.stationaryText, key: const Key('stationary')),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l.continueLabel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l.endVoyage),
            ),
          ],
        ),
      );
      if (!mounted) return;
      if (fin == true) {
        // RG-SOR-10 : heure réelle de retour, confirmée ou corrigée.
        final proposee = depot.conduite.heureRetourProposee;
        DateTime? corrigee;
        if (proposee != null && mounted) {
          final h = await showTimePicker(
            context: context,
            helpText: l.returnTimeHelp,
            initialTime: TimeOfDay.fromDateTime(proposee.toLocal()),
          );
          if (h != null) {
            final p = proposee.toLocal();
            final c = DateTime(p.year, p.month, p.day, h.hour, h.minute);
            if (c.isBefore(depot.conduite.maintenant.toLocal())) corrigee = c;
          }
        }
        if (!mounted) {
          propositionOuverte = false;
          return;
        }
        await _terminer(depot, confirme: true, heureCorrigee: corrigee);
        propositionOuverte = false;
      } else {
        await depot.conduite.continuer();
        propositionOuverte = false;
      }
    });
  }

  /// Envoi par le navigateur, puis SMS prérempli de ce [type] (NL-RG-SMS-03),
  /// puis résultat de chaque circuit (NL-RG-COM-03).
  Future<void> _envoyer(
    String titre,
    String type,
    Future<EtatEnvoi?> Function() f, {
    String? Function()? photo,
  }) async {
    if (envoi) return;
    final l = AppLocalizations.of(context);
    final depot = _depot(context);
    setState(() => envoi = true);
    EtatEnvoi? etat;
    (IssueSms, int)? sms;
    try {
      etat = await f();
      final n = depot.conduite.enCours;
      if (etat != null &&
          !etat.refuse &&
          n != null &&
          n.journal.isNotEmpty &&
          depot.canalSms.disponible) {
        final e = n.journal.last;
        // Type de l'événement créé : note (« NOTE ») ou incident
        // (« PAN - Incident », NL-D-225), chacun avec sa préférence de SMS (NL-RG-SMS-02).
        sms = await depot.sms.ordinaire(
          n,
          e.type,
          defaut: depot.parametres,
          position: e.position,
          note: e.texte,
          evenementId: e.id,
          photo: photo?.call(),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(messageErreur(l, e))));
      }
    } finally {
      if (mounted) setState(() => envoi = false);
    }
    if (etat == null || !mounted) return;
    await showSendResult(
      context,
      etat.refuse ? l.sendRefused : titre,
      lignesResultat(l, etat, sms: sms),
    );
  }

  /// « Terminer la navigation » : confirmation, fin envoyée (ou gardée sans
  /// Internet, NL-RG-NAV-14), résultat, puis récapitulatif de la navigation
  /// dans l'application, sans ouvrir l'Application web (NL-RG-NAV-13, NL-D-190) ;
  /// hors connexion, fait avec les données du téléphone.
  Future<void> _terminer(
    DepotReel depot, {
    bool confirme = false,
    DateTime? heureCorrigee,
  }) async {
    final l = AppLocalizations.of(context);
    final ok = confirme
        ? true
        : await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: Text(l.endVoyageQuestion),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: Text(l.cancel),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text(l.end),
                ),
              ],
            ),
          );
    if (ok != true || !mounted) return;
    setState(() {
      envoi = true;
      finEnCours = true;
    });
    final avant = depot.conduite.enCours;
    final r = await depot.terminer(heureCorrigee: heureCorrigee);
    if (!mounted) return;
    if (r == null) {
      setState(() {
        envoi = false;
        finEnCours = false;
      });
      return;
    }
    final (_, etat) = r;
    final fin = depot.conduite.maintenant;
    // SMS de fin (NL-RG-NAV-13, NL-RG-SMS-03), avec la position de fin ; laissé au
    // serveur sans la permission quand il a reçu la fin (NL-D-350).
    final sms = avant != null && depot.canalSms.disponible && !etat.refuse
        ? await depot.sms.ordinaire(
            avant,
            'fin',
            defaut: depot.parametres,
            position: depot.conduite.derniereFin,
            recu: etat.recu,
          )
        : null;
    if (!mounted) return;
    final nav = Navigator.of(context);
    await showSendResult(context, l.voyageFinished, [
      ...lignesResultat(l, etat, sms: sms),
      if (heureCorrigee != null) l.returnCorrected(fmtTime(heureCorrigee)),
      if (!etat.recu && !etat.refuse) l.pageOffline,
    ]);
    if (!nav.mounted) return;
    if (avant == null) {
      nav.pop();
      return;
    }
    await nav.pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => RecapitulatifScreen(
          navigation: avant,
          fin: fin,
          positionFin: depot.conduite.derniereFin,
          finRecue: etat.recu,
        ),
      ),
    );
  }

  /// Note, photo ou note vocale du journal (NL-RG-JRN-06) : modifier le texte,
  /// supprimer, ou voir la photo et écouter la note vocale dans le journal
  /// complet de la navigation.
  Future<void> _actionsEvenement(
    DepotReel depot,
    NavigationLocale n,
    EvenementLocal e,
  ) async {
    final l = AppLocalizations.of(context);
    final choix = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit),
              title: Text(l.eventEdit),
              onTap: () => Navigator.pop(ctx, 'modifier'),
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: NlColors.alert),
              title: Text(l.eventDelete),
              onTap: () => Navigator.pop(ctx, 'supprimer'),
            ),
            if (e.type != 'note')
              ListTile(
                leading: const Icon(Icons.menu_book),
                title: Text(l.eventFullLog),
                onTap: () => Navigator.pop(ctx, 'journal'),
              ),
          ],
        ),
      ),
    );
    if (choix == null || !mounted) return;
    if (choix == 'journal') {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) =>
              ThemeNuit(child: NavigationSuivieScreen(navigationId: n.id)),
        ),
      );
      return;
    }
    String? texte;
    if (choix == 'modifier') {
      texte = await _texte(l.eventEdit, l.noteHint, initial: e.texte);
      if (texte == null) return;
    } else {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l.eventDeleteConfirm),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l.eventDelete),
            ),
          ],
        ),
      );
      if (ok != true) return;
    }
    try {
      await depot.changerEvenement(
        e.id,
        texte: texte,
        supprimer: choix == 'supprimer',
      );
    } catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            err is HorsConnexion ? l.eventChangeOffline : messageErreur(l, err),
          ),
        ),
      );
    }
  }

  Future<String?> _texte(String titre, String aide, {String? initial}) {
    final c = TextEditingController(text: initial);
    final l = AppLocalizations.of(context);
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(titre),
        content: TextField(
          key: const Key('note-text'),
          controller: c,
          autofocus: true,
          maxLines: 3,
          decoration: InputDecoration(hintText: aide),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, c.text.trim()),
            child: Text(l.validateSend),
          ),
        ],
      ),
    );
  }

  /// Fenêtre de « NOTE » : texte obligatoire (NL-RG-JRN-11). Pas de
  /// « PAN - Incident » à terre (RG-APP-07).
  Future<({bool incident, String texte, String piece})?> _saisieNote(
    bool avecMedias,
  ) {
    final l = AppLocalizations.of(context);
    final c = TextEditingController();
    return showDialog<({bool incident, String texte, String piece})>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, majDialogue) => AlertDialog(
          title: Text(l.noteTitle),
          content: TextField(
            key: const Key('note-text'),
            controller: c,
            autofocus: true,
            maxLines: 3,
            decoration: InputDecoration(hintText: l.noteHint),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l.cancel),
            ),
            TextButton(
              onPressed: () {
                final texte = c.text.trim();
                if (texte.isEmpty) return;
                Navigator.pop(ctx, (
                  incident: false,
                  texte: texte,
                  piece: 'aucune',
                ));
              },
              child: Text(l.validateSend),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _boutons(DepotReel depot, AppLocalizations l) {
    final c = depot.conduite;
    final medias = depot.medias;
    return [
      // RG-SOR-04, RG-SOR-05 : « Tout va bien » en premier, en fil jaune,
      // sans confirmation.
      FilledButton.icon(
        key: const Key('tout-va-bien'),
        style: FilledButton.styleFrom(
          backgroundColor: NlColors.filJaune,
          foregroundColor: NlColors.encre,
        ),
        onPressed: envoi
            ? null
            : () => _envoyer(l.allGoodSent, 'tout_va_bien', c.toutVaBien),
        icon: const Icon(Icons.thumb_up),
        label: Text(l.allGood),
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: BoutonCompact(
              key: const Key('send-position'),
              icon: Icons.my_location,
              label: l.sendPosition,
              onPressed: envoi
                  ? null
                  : () => _envoyer(
                      l.positionSent,
                      'position_manuelle',
                      c.positionManuelle,
                    ),
            ),
          ),
          // D-45 : plus de bouton « Vitesse & cap » sur la sortie en cours ;
          // D-48 : « Carte » plein écran à côté d'« Envoyer position »
          // (RG-SOR-15).
          const SizedBox(width: 8),
          Expanded(
            child: BoutonCompact(
              key: const Key('carte-ouvrir'),
              icon: Icons.map,
              label: l.mapButton,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => CarteCapScreen(
                    positions: depot.positions,
                    journal: () => depot.journalGps.pour(c.enCours?.id),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      // RG-GRP-01 : « Partir à plusieurs », depuis la sortie en cours.
      BoutonCompact(
        key: const Key('partir-a-plusieurs'),
        icon: Icons.group_add_outlined,
        label: l.groupButton,
        onPressed: c.enCours == null
            ? null
            : () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => PartirAPlusieursScreen(
                    depot: depot,
                    navigationId: c.enCours!.id,
                  ),
                ),
              ),
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: BoutonCompact(
              icon: Icons.edit_note,
              label: l.noteButton,
              onPressed: envoi
                  ? null
                  : () {
                      _envoyer(l.noteSent, 'note', () async {
                        final s = await _saisieNote(medias != null);
                        if (s == null) return null;
                        return c.note(s.texte);
                      });
                    },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: BoutonCompact(
              icon: Icons.photo_camera_outlined,
              label: l.photoButton,
              onPressed: envoi || medias == null
                  ? null
                  : () {
                      String? chemin;
                      _envoyer(l.photoSent, 'photo', () async {
                        final id = depot.file.nouvelId();
                        final f = await medias.photo(id);
                        if (f == null) return null;
                        // Copie pour le MMS : la photo du téléphone est
                        // effacée après son dépôt sur le serveur.
                        final p = c.enCours?.parametres ?? depot.parametres;
                        // Pas de MMS sur iPhone : SMS avec le lien (NL-D-303).
                        if (depot.canalSms.automatique &&
                            p?.photoEnMms == true) {
                          chemin = await depot.sms.copierPhoto(f.chemin);
                        }
                        return c.photo(id, f.chemin, f.tailleOctets);
                      }, photo: () => chemin);
                    },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: BoutonCompact(
              icon: Icons.mic_none,
              label: l.voiceButton,
              onPressed: envoi || medias == null
                  ? null
                  : () => _envoyer(l.voiceSent, 'note_vocale', () async {
                      final id = depot.file.nouvelId();
                      if (!await medias.commencerVocal(id)) {
                        if (mounted) {
                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(SnackBar(content: Text(l.micRefused)));
                        }
                        return null;
                      }
                      if (!mounted) return null;
                      final r = await showDialog<(FichierMedia, int)>(
                        context: context,
                        barrierDismissible: false,
                        builder: (_) => EnregistrementVocal(medias: medias),
                      );
                      if (r == null) return null;
                      return c.noteVocale(
                        id,
                        r.$1.chemin,
                        r.$1.tailleOctets,
                        r.$2,
                      );
                    }),
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      // RG-SOR-04, RG-PAR-06 : « Envoyer le lien », avec le rappel que celui
      // qui le reçoit peut le transmettre.
      BoutonCompact(
        key: const Key('send-link'),
        icon: Icons.link,
        label: l.sendLink,
        onPressed: () => _envoyerLien(depot),
      ),
    ];
  }

  Future<void> _envoyerLien(DepotReel depot) async {
    final l = AppLocalizations.of(context);
    final lien = depot.conduite.enCours?.lienPublic;
    if (lien == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.sendLinkUnknown)));
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.sendLink),
        content: Text(l.sendLinkWarning),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.sendLink),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await SharePlus.instance.share(ShareParams(text: lien));
  }

  @override
  void initState() {
    super.initState();
    ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {});
      // Clôture automatique annoncée par le serveur (NL-RG-ECO-05).
      unawaited(_depot(context).relireQuota());
    });
    // Mode nuit resté choisi depuis la dernière ouverture (NL-RG-NAV-46).
    if (modeNuit.value) unawaited(barresSysteme(true));
    final r = widget.resultat;
    if (r != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) showSendResult(context, r.$1, r.$2);
      });
    }
  }

  @override
  void dispose() {
    ticker?.cancel();
    if (modeNuit.value) unawaited(barresSysteme(false));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final depot = _depot(context);
    final l = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: depot.conduite,
      builder: (context, _) {
        final n = depot.conduite.enCours;
        if (n == null) {
          return Scaffold(
            appBar: AppBar(),
            body: PageAvecPied(
              child: finEnCours
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 16),
                        Text(
                          l.voyageEndingSending,
                          key: const Key('voyage-ending'),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const NavigationCloturee(),
                        Text(l.noVoyageInProgress),
                      ],
                    ),
            ),
          );
        }
        final maintenant = depot.conduite.maintenant;
        final refus = n.refus;
        final cloture = depot.cloturePrevue;
        _proposerFin(depot);
        _questionVeille(depot);
        return Scaffold(
          appBar: AppBar(
            title: Text(n.bateauNom),
            actions: const [BoutonModeNuit(taille: 44), SizedBox(width: 12)],
          ),
          body: Column(
            children: [
              const BandeauHorsConnexion(),
              Expanded(
                child: RadarBackground(
                  child: _PoliceCommune(
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        Text(
                          n.nom,
                          key: const Key('voyage-name'),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        if (refus != null)
                          CarteErreur(
                            child: ListTile(
                              leading: const Icon(
                                Icons.error_outline,
                                color: NlColors.alert,
                              ),
                              title: Text(l.voyageRefused(refus)),
                            ),
                          ),
                        // NL-RG-ECO-05 : quota épuisé, puis dernière heure.
                        if (cloture != null)
                          AvisCloture(cloture: cloture, maintenant: maintenant),
                        // NL-RG-NAV-10, NL-D-229 : un seul chronomètre.
                        Chronos(
                          depuisDebut: maintenant.difference(n.debut),
                          // TODO-5.21 : distance après le temps écoulé.
                          distance: fmtKmChrono(l, n.distanceParcourue),
                          meteo: ligneMeteo(l, n.meteo),
                        ),
                        if (refus == null &&
                            depot.conduite.prochaineAutomatique != null) ...[
                          const SizedBox(height: 8),
                          // NL-RG-NAV-10, NL-D-229 : dernière position reçue par le
                          // serveur (sinon le début) et prochaine position
                          // automatique (NL-RG-GPS-03), en heure locale.
                          Text(
                            l.lastAndNextPosition(
                              fmtTime(n.dernierEnvoi),
                              fmtTime(depot.conduite.prochaineAutomatique!),
                            ),
                            key: const Key('next-auto-position'),
                          ),
                        ],
                        // NL-RG-SMS-07 : SMS de position automatique en échec après 3 essais.
                        ListenableBuilder(
                          listenable: depot.envoisSms,
                          builder: (context, _) => Column(
                            children: [
                              for (final s in depot.envoisSms.echecsPosition)
                                CarteErreur(
                                  child: ListTile(
                                    leading: const Icon(
                                      Icons.sms_failed_outlined,
                                      color: NlColors.alert,
                                    ),
                                    title: Text(
                                      l.smsAutoFailed(s.destinataire.numero),
                                    ),
                                    trailing: TextButton(
                                      onPressed: () =>
                                          depot.envoisSms.reessayer(s),
                                      child: Text(l.retry),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        ..._boutons(depot, l),
                        const SizedBox(height: 24),
                        // RG-SOS-01 : « SOS » seul, en pleine largeur ; pas de
                        // « PAN - Incident » à terre (RG-APP-07).
                        SosButton(onPressed: () => confirmSosReel(context)),
                        const SizedBox(height: 12),
                        // NL-RG-NAV-39 : la fin reste au téléphone qui a démarré.
                        if (n.rejointe)
                          Text(
                            l.joinedInfo,
                            key: const Key('joined-info'),
                            style: Theme.of(context).textTheme.bodySmall,
                          )
                        else
                          // Turquoise des boutons, comme sur l'Application web (NL-D-178, NL-D-185).
                          FilledButton.icon(
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                            ),
                            icon: const Icon(Icons.sports_score), // NL-D-248
                            onPressed: envoi ? null : () => _terminer(depot),
                            label: LibelleBouton(l.endVoyage),
                          ),
                        const SizedBox(height: 20),
                        Text(
                          l.logbook,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        for (final e in n.journal.reversed)
                          EvenementTile(
                            evenement: e,
                            onTap:
                                const {
                                  'note',
                                  'photo',
                                  'note_vocale',
                                  'incident',
                                }.contains(e.type)
                                ? () => _actionsEvenement(depot, n, e)
                                : null,
                          ),
                        // NL-RG-NAV-42 : « Paramètres navigation » sous le journal.
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            key: const Key('voyage-params'),
                            icon: const Icon(Icons.tune),
                            label: Text(l.voyageParams),
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const ThemeNuit(
                                  child: ParametresNavigationScreen(),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const PiedDePage(),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Message de l'écran de navigation (NL-RG-ECO-05, NL-D-39) : quota épuisé et heure
/// de la clôture automatique, puis, 1 heure avant, la clôture proche.
class AvisCloture extends StatelessWidget {
  const AvisCloture({
    super.key,
    required this.cloture,
    required this.maintenant,
  });
  final DateTime cloture;
  final DateTime maintenant;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final proche = !maintenant.isBefore(
      cloture.subtract(const Duration(hours: 1)),
    );
    return CarteErreur(
      child: ListTile(
        key: Key(proche ? 'closure-soon' : 'closure-planned'),
        leading: Icon(
          proche ? Icons.timer_outlined : Icons.data_usage,
          color: NlColors.alert,
        ),
        // Lu par le lecteur d'écran quand il apparaît (NL-RG-PRM-05).
        title: Semantics(
          liveRegion: true,
          child: Text(
            proche
                ? l.quotaClosureSoon(fmtTime(cloture))
                : l.quotaClosurePlanned(fmtDate(l, cloture)),
          ),
        ),
        subtitle: Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const QuotaScreen())),
            child: Text(l.menuQuota),
          ),
        ),
      ),
    );
  }
}

/// Navigation clôturée automatiquement par le serveur (NL-RG-ECO-12), sur
/// l'accueil et l'écran de navigation, jusqu'à la fermeture du message.
class NavigationCloturee extends StatelessWidget {
  const NavigationCloturee({super.key});

  @override
  Widget build(BuildContext context) {
    final depot = _depot(context);
    final c = depot.navigationCloturee;
    if (c == null) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: CarteErreur(
        child: ListTile(
          key: const Key('voyage-closed'),
          leading: const Icon(Icons.timer_off_outlined, color: NlColors.alert),
          title: Text(l.voyageClosed(c.nom, fmtDate(l, c.le))),
          trailing: IconButton(
            tooltip: l.close,
            icon: const Icon(Icons.close),
            onPressed: depot.oublierCloture,
          ),
        ),
      ),
    );
  }
}

/// Même taille de police pour tous les boutons de l'écran de navigation
/// (NL-D-339), d'après la largeur que les rangées leur laissent.
class _PoliceCommune extends StatelessWidget {
  const _PoliceCommune({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, contraintes) {
      final l = AppLocalizations.of(context);
      final largeur = contraintes.maxWidth - 32; // marges de la liste
      final deux = (largeur - 12) / 2 - 12, trois = (largeur - 16) / 3 - 12;
      return TaillePoliceBoutons(
        taille: TaillePoliceBoutons.calculer(context, [
          for (final t in [l.sendPosition, l.speedCourseButton, l.sosButton])
            (t, deux),
          for (final t in [l.noteButton, l.photoButton, l.voiceButton])
            (t, trois),
          // Icône, espace et marges du bouton en pleine largeur.
          (l.endVoyage, largeur - 80),
        ]),
        child: child,
      );
    },
  );
}

/// Bouton « Note », « Photo », « Météo »… de l'écran de navigation : icône
/// au-dessus du libellé, qui tient sur une ligne et se réduit au besoin, sans
/// jamais être coupé (NL-TODO-5.14 : « Phot / o » constaté à 390 px).
class BoutonCompact extends StatelessWidget {
  const BoutonCompact({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
    style: FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(64),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
    ),
    onPressed: onPressed,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 24),
        const SizedBox(height: 2),
        LibelleBouton(label),
      ],
    ),
  );
}

/// Ligne météo sous le chronomètre (RG-SOR-16) : « Vent 18 km/h · 12,5 °C ·
/// Pluie 0,4 mm/h » ; seulement les valeurs relevées, null sans relevé.
String? ligneMeteo(AppLocalizations l, MeteoSortie? m) {
  if (m == null || m.vide) return null;
  String nb(double v, int d) => NumberFormat.decimalPatternDigits(
    locale: l.localeName,
    decimalDigits: d,
  ).format(v);
  return [
    if (m.ventKmh != null) l.meteoWind(nb(m.ventKmh!, 0)),
    if (m.temperature != null) l.meteoTemperature(nb(m.temperature!, 1)),
    if (m.pluie != null) l.meteoRain(nb(m.pluie!, 1)),
  ].join(' · ');
}

/// Le chronomètre de la sortie en cours, au format de NautiLink (TODO-5.21,
/// NL-RG-NAV-10, NL-D-229, NL-D-402) : temps écoulé et distance à la même
/// taille, sans intitulé. Météo de terre (D-52) : à ajouter dessous.
class Chronos extends StatelessWidget {
  const Chronos({
    super.key,
    required this.depuisDebut,
    this.distance,
    this.meteo,
  });

  final Duration depuisDebut;

  /// Distance parcourue, « 12,3 km » ; `null` : rien.
  final String? distance;

  /// Météo de terre, une ligne sous le temps et la distance ; `null` : rien.
  final String? meteo;

  @override
  Widget build(BuildContext context) {
    const chiffres = [FontFeature.tabularFigures()];
    const style = TextStyle(
      fontFamily: kMonoFont,
      fontSize: 28, // même taille (NL-D-402)
      fontWeight: FontWeight.w600,
      fontFeatures: chiffres,
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: 12,
              children: [
                Text(
                  fmtChrono(depuisDebut),
                  key: const Key('since-start'),
                  style: style,
                ),
                if (distance case final d?)
                  Text(d, key: const Key('distance-travelled'), style: style),
              ],
            ),
            if (meteo case final m?)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  m,
                  key: const Key('meteo-terre'),
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- reprise

/// « Reprendre la dernière navigation » de la vraie application (NL-RG-NAV-12).
Future<void> openNavigationReel(BuildContext context) async {
  final depot = _depot(context);
  final inconnue = depot.navigationInconnue;
  var automatiques = true;
  if (inconnue != null) {
    // NL-D-184 : navigation en cours sur un bateau du compte, inconnue du
    // téléphone : il la reprend (NL-RG-NAV-33) ou la rejoint (NL-RG-NAV-39).
    final l = AppLocalizations.of(context);
    final connu = await depot.envoieLesPositionsAutomatiques();
    if (!context.mounted) return;
    final choix =
        connu ??
        await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            content: Text(
              l.joinQuestion(inconnue.bateauNom ?? inconnue.nom),
              key: const Key('join-question'),
            ),
            actions: [
              TextButton(
                key: const Key('join-no'),
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(l.joinNo),
              ),
              FilledButton(
                key: const Key('join-yes'),
                style: FilledButton.styleFrom(minimumSize: const Size(88, 44)),
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(l.joinYes),
              ),
            ],
          ),
        );
    if (choix == null) return;
    automatiques = choix;
  }
  await depot.reprendre(automatiques: automatiques);
  if (!context.mounted) return;
  await Navigator.of(context)
      .push(MaterialPageRoute(builder: (_) => const NavigationReelScreen()));
}

// ---------------------------------------------------------------- SOS

/// Ouverture d'un lien (application SMS) ; remplacée dans les essais.
Future<bool> Function(Uri) ouvrirLien = (u) =>
    launchUrl(u, mode: LaunchMode.externalApplication);

/// « SOS - Problème » de la vraie application, depuis l'accueil ou l'écran
/// de navigation (NL-RG-SOS-01, NL-RG-SOS-15). Pendant la navigation du téléphone,
/// l'alerte lui est rattachée ; sinon au bateau du téléphone, choisi s'il y
/// en a plusieurs, avant la confirmation (NL-D-142).
Future<void> confirmSosReel(BuildContext context) async {
  final depot = _depot(context);
  final l = AppLocalizations.of(context);
  BateauNl? bateau;
  if (depot.conduite.enCours == null) {
    final bateaux = await depot.bateauxDuTelephone();
    if (!context.mounted) return;
    if (bateaux.isEmpty) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          icon: const Icon(Icons.sos, color: NlColors.alert, size: 40),
          content: Text(l.sosReelNoBoat),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.ok)),
          ],
        ),
      );
      return;
    }
    bateau = bateaux.length == 1
        ? bateaux.single
        : await showDialog<BateauNl>(
            context: context,
            builder: (ctx) => SimpleDialog(
              title: Text(l.sosReelChooseBoat),
              children: [
                for (final b in bateaux)
                  SimpleDialogOption(
                    onPressed: () => Navigator.pop(ctx, b),
                    child: Text(b.nom),
                  ),
              ],
            ),
          );
    if (bateau == null || !context.mounted) return;
  }
  // NL-RG-SOS-02 : confirmation, « Problème rencontré » facultatif, prérempli
  // avec le texte modèle « Détresse sur <bateau> : » (NL-D-211).
  final nomBateau = bateau?.nom ?? depot.conduite.enCours?.bateauNom;
  // NL-RG-CPT-20, NL-D-266 : compte par défaut sans nom, « Votre nom » facultatif.
  String? nom;
  final probleme = await showDialog<String>(
    context: context,
    builder: (_) => SosDialog(
      bateau: nomBateau,
      surNom: depot.sansNom ? (v) => nom = v : null,
    ),
  );
  if (probleme == null || !context.mounted) return;
  ScaffoldMessenger.of(context).clearSnackBars();
  await Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => SosReelScreen(
        bateau: bateau,
        probleme: probleme,
        nomNavigateur: nom == null || nom!.isEmpty ? null : nom,
      ),
    ),
  );
}

/// Envoi et résultat du SOS (NL-RG-SOS-04, NL-RG-COM-03) : position, SMS SOS
/// prérempli (NL-RG-AND-04 : pas d'envoi automatique dans cette version),
/// alerte au serveur, journal, résultat de chaque étape.
class SosReelScreen extends StatefulWidget {
  const SosReelScreen({
    super.key,
    this.bateau,
    this.probleme = '',
    this.nomNavigateur,
  });

  /// Nom saisi dans la boîte du SOS d'un compte sans nom (NL-RG-CPT-20).
  final String? nomNavigateur;

  /// Bateau d'un SOS depuis l'accueil ; vide pendant la navigation.
  final BateauNl? bateau;
  final String probleme;

  @override
  State<SosReelScreen> createState() => _SosReelScreenState();
}

class _SosReelScreenState extends State<SosReelScreen> {
  (PositionGps?, NaturePosition)? position;
  (IssueSms, int)? sms;
  String? alerteId;
  AlerteEnvoyee? alerte;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _lancer());
  }

  /// Premier SMS SOS (NL-RG-SOS-07, NL-RG-SOS-09 à NL-RG-SOS-11), dans la langue de
  /// l'interface (NL-RG-PRM-04).
  String _texteSms(AppLocalizations l, DepotReel d) {
    final n = d.conduite.enCours;
    final b =
        widget.bateau ??
        d.bateaux.where((x) => x.id == n?.bateauId).firstOrNull;
    final nom = b?.nom ?? n?.bateauNom ?? '';
    // RG-SOS-03 : nom du voyageur et type de sortie (le « bateau » de l'API).
    final profil = d.profil;
    final voyageur = profil == null
        ? ''
        : (profil.nom.trim().isEmpty ? profil.email : profil.nom.trim());
    final p = position?.$1;
    final coord = p == null
        ? ''
        : '${p.latitude.toStringAsFixed(5)}, ${p.longitude.toStringAsFixed(5)}';
    return [
      l.sosSmsSortie(voyageur, nom),
      if (widget.probleme.isNotEmpty) l.sosSmsProblem(widget.probleme),
      switch (position?.$2) {
        NaturePosition.actuelle => l.sosSmsPosition(
          coord,
          heureEnvoyee(l, p!.heureAcquisition),
        ),
        NaturePosition.derniereConnue => l.sosReelSmsLastKnown(
          coord,
          heureEnvoyee(l, p!.heureAcquisition, avecDate: true),
        ),
        _ => l.sosReelSmsNoPosition,
      },
      if (p != null) lienCarte(p),
      // NL-RG-SOS-07, NL-D-217 : procédure à suivre, avec le nom et le numéro du
      // profil du navigateur (sans numéro connu, la phrase sans numéro).
      ?_procedure(l, d.profil),
    ].join('\n');
  }

  static String? _procedure(AppLocalizations l, ProfilNl? p) {
    if (p == null) return null;
    final nom = p.nom.trim().isEmpty ? p.email : p.nom.trim();
    final tel = p.telephone?.trim() ?? '';
    return tel.isEmpty
        ? l.sosSmsProcedureNoPhone(nom)
        : l.sosSmsProcedure(nom, tel);
  }

  /// Après le résultat : écran « Que faire maintenant » à la place de
  /// celui-ci, avec le nom du bateau de l'alerte (NL-RG-SOS-24, NL-D-226).
  Future<void> _suite() async {
    final d = _depot(context);
    final nom = widget.bateau?.nom ?? d.conduite.enCours?.bateauNom;
    final p = position?.$1;
    // RG-SOS-04 : rappel du 112 quand le réseau du téléphone ne capte pas.
    final rappel = p == null
        ? false
        : await d.sansCouvertureAppels(p.latitude, p.longitude);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ConduiteApresSosScreen(bateau: nom, rappel112: rappel),
      ),
    );
  }

  Future<void> _lancer() async {
    final d = _depot(context);
    final l = AppLocalizations.of(context);
    // 1. Position (NL-RG-SOS-09 à NL-RG-SOS-11, NL-RG-SOS-23).
    final pos = await d.conduite.positionSos();
    if (!mounted) return;
    final id = d.file.nouvelId();
    setState(() {
      position = pos;
      alerteId = id;
    });
    // 2. SMS aux amis (Android, NL-RG-SOS-05 à NL-RG-SOS-08, NL-RG-SOS-16),
    // 3. alerte au serveur, sans qu'une étape attende l'autre (NL-RG-SOS-04).
    final envoi = d.conduite.envoyerSos(
      id: id,
      position: pos.$1,
      nature: pos.$2,
      bateauId: widget.bateau?.id,
      probleme: widget.probleme,
      personnesABord: 1, // RG-APP-07
      nomNavigateur: widget.nomNavigateur,
    );
    if (d.canalSms.disponible) {
      final r = await d.sms.sos(
        alerteId: id,
        navigation: d.conduite.enCours,
        premier: _texteSms(l, d),
      );
      if (mounted) setState(() => sms = r);
    }
    final a = await envoi;
    if (mounted) setState(() => alerte = a);
  }

  /// Ligne d'un SMS SOS envoyé automatiquement, avec son état (NL-RG-SOS-12).
  Widget _ligneSms(AppLocalizations l, SmsSuivi s) {
    final (icone, etat, couleur) = switch (s.etat) {
      EtatSms.enAttente => (Icons.schedule, l.sosSmsPending, null),
      EtatSms.acceptePourEnvoi => (
        Icons.sms_outlined,
        l.sosSmsAccepted(s.destinataire.numero),
        null,
      ),
      EtatSms.livraisonConfirmee => (
        Icons.mark_chat_read_outlined,
        l.sosSmsDelivered,
        null,
      ),
      EtatSms.echec => (
        Icons.sms_failed_outlined,
        l.sosSmsFailed,
        NlColors.alert,
      ),
    };
    return ListTile(
      dense: true,
      leading: Icon(icone, color: couleur ?? couleurIcone(context)),
      title: Text(s.destinataire.numero),
      subtitle: Text(etat),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = position;
    final a = alerte;
    String? textePosition;
    if (p != null) {
      final q = p.$1;
      final coord = q == null
          ? ''
          : '${q.latitude.toStringAsFixed(5)}, ${q.longitude.toStringAsFixed(5)}';
      textePosition = switch (p.$2) {
        NaturePosition.actuelle => l.sosSmsPosition(
          coord,
          heureEnvoyee(l, q!.heureAcquisition),
        ),
        NaturePosition.derniereConnue => l.sosReelSmsLastKnown(
          coord,
          heureEnvoyee(l, q!.heureAcquisition, avecDate: true),
        ),
        NaturePosition.aucune => l.sosReelSmsNoPosition,
      };
    }
    Widget ligne(IconData i, String titre, String? detail, {Color? couleur}) =>
        ListTile(
          leading: Icon(i, color: couleur ?? couleurIcone(context)),
          title: Text(titre),
          subtitle: detail == null ? null : Text(detail),
        );
    // NL-RG-SOS-24, NL-D-226 : quitter le résultat (bouton, retour du téléphone)
    // mène toujours à « Que faire maintenant ».
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _suite();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.sosAlert),
          backgroundColor: NlColors.alert,
          foregroundColor: NlColors.white,
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Les secours d'abord : Roadlink n'est pas un équipement de sécurité.
            Text(
              l.homeDistressHint,
              key: const Key('sos-distress'),
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(color: NlColors.alert),
            ),
            const SizedBox(height: 12),
            if (p == null)
              ligne(Icons.gps_not_fixed, l.sosReelSearching, null)
            else
              ligne(
                p.$2 == NaturePosition.aucune ? Icons.gps_off : Icons.gps_fixed,
                textePosition!,
                null,
                couleur: p.$2 == NaturePosition.actuelle
                    ? null
                    : NlColors.alert,
              ),
            ...switch (sms?.$1) {
              IssueSms.sansDestinataire => [
                ligne(
                  Icons.sms_failed_outlined,
                  l.sosReelSmsNoContact,
                  null,
                  couleur: NlColors.alert,
                ),
              ],
              IssueSms.prerempli => [
                ligne(Icons.sms_outlined, l.sosReelSmsOpened, null),
              ],
              IssueSms.echec => [
                ligne(
                  Icons.sms_failed_outlined,
                  l.sosReelSmsFailed,
                  null,
                  couleur: NlColors.alert,
                ),
              ],
              IssueSms.automatique => [
                ListenableBuilder(
                  listenable: _depot(context).envoisSms,
                  builder: (context, _) {
                    final envois = _depot(context).envoisSms;
                    final g = 'sos:$alerteId';
                    final liste = envois.groupe(g);
                    return Column(
                      children: [
                        ligne(
                          Icons.sms_outlined,
                          l.sosSmsAutoSent(sms!.$2),
                          null,
                        ),
                        for (final s in liste) _ligneSms(l, s),
                        if (envois.sosRetentes(g)) ...[
                          ligne(
                            Icons.autorenew,
                            l.sosSmsRetrying,
                            null,
                            couleur: NlColors.alert,
                          ),
                          OutlinedButton(
                            key: const Key('sos-stop-retry'),
                            onPressed: () => envois.arreterSos(g),
                            child: Text(l.sosSmsStopRetry),
                          ),
                        ],
                      ],
                    );
                  },
                ),
              ],
              _ => const <Widget>[],
            },
            if (a == null)
              ligne(Icons.cloud_upload_outlined, l.sosReelSending, null)
            else if (a.etat.refuse)
              ligne(
                Icons.cloud_off,
                l.voyageRefused(a.etat.refus!.message),
                null,
                couleur: NlColors.alert,
              )
            else if (!a.etat.recu && _depot(context).plateforme == 'ios')
              // NL-RG-IOS-03 : sans Internet, l'alerte ne part pas de l'iPhone ;
              // elle part dès le retour de la connexion.
              ligne(
                Icons.cloud_off,
                l.iosSosOffline,
                null,
                couleur: NlColors.alert,
              )
            else
              ligne(
                a.etat.recu ? Icons.cloud_done_outlined : Icons.cloud_queue,
                a.etat.recu ? l.sosReelServerReceived : l.sosReelServerQueued,
                null,
                couleur: a.etat.recu ? null : NlColors.alert,
              ),
            const SizedBox(height: 12),
            FilledButton(
              key: const Key('sos-after'),
              onPressed: _suite,
              child: Text(l.sosAfterTitle),
            ),
            const PiedDePage(),
          ],
        ),
      ),
    );
  }
}

/// Écran « Que faire maintenant », après le résultat d'un SOS : texte de
/// docs/textes/conduite-apres-sos.md, inclus dans l'application et lisible
/// hors connexion ; il ne se ferme pas seul, « J'ai compris » ramène à
/// l'écran d'où le SOS est parti (NL-RG-SOS-24, NL-RG-COM-03, NL-D-226).
class ConduiteApresSosScreen extends StatelessWidget {
  const ConduiteApresSosScreen({
    super.key,
    this.bateau,
    this.rappel112 = false,
  });

  /// Le réseau du téléphone ne capte pas au point du SOS (RG-SOS-04, D-36).
  final bool rappel112;

  /// Nom du bateau de l'alerte ; inconnu : « le nom de votre bateau ».
  final String? bateau;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final etapes = [
      l.sosAfterStep1,
      l.sosAfterStep2,
      l.sosAfterStep3,
      l.sosAfterStep4,
      l.sosAfterStep5,
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(l.sosAfterTitle),
        automaticallyImplyLeading: false,
        backgroundColor: NlColors.alert,
        foregroundColor: NlColors.white,
      ),
      body: ListView(
        key: const Key('sos-after-screen'),
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            l.sosAfterIntro,
            style: theme.textTheme.titleMedium?.copyWith(
              color: NlColors.alert,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          for (final (i, t) in etapes.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text('${i + 1}. $t', style: theme.textTheme.bodyLarge),
            ),
          if (rappel112)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                l.sosAfterNetwork112,
                key: const Key('sos-after-112'),
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          const SizedBox(height: 8),
          FilledButton(
            key: const Key('sos-after-ok'),
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l.understood),
          ),
        ],
      ),
    );
  }
}

/// Note vocale en cours d'enregistrement : 1 minute au plus, arrêt
/// automatique (NL-RG-JRN-04), sans mention de la limite à l'écran (NL-D-166,
/// proposition appliquée en attendant). Rend le fichier et la durée en
/// secondes.
class EnregistrementVocal extends StatefulWidget {
  const EnregistrementVocal({super.key, required this.medias});
  final Medias medias;

  @override
  State<EnregistrementVocal> createState() => EnregistrementVocalState();
}

class EnregistrementVocalState extends State<EnregistrementVocal> {
  int secondes = 0;
  Timer? minuterie;
  bool fini = false;

  @override
  void initState() {
    super.initState();
    minuterie = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => secondes++);
      if (secondes >= 60) _arreter(); // 1 minute au plus
    });
  }

  Future<void> _arreter() async {
    if (fini) return;
    fini = true;
    minuterie?.cancel();
    final f = await widget.medias.arreterVocal();
    if (mounted) {
      Navigator.of(context)
          .pop(f == null ? null : (f, secondes == 0 ? 1 : secondes));
    }
  }

  @override
  void dispose() {
    minuterie?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      icon: const Icon(Icons.mic, color: NlColors.alert, size: 40),
      title: Text(l.recording),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            fmtSeconds(secondes),
            style: const TextStyle(
              fontFamily: kMonoFont,
              fontSize: 32,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(l.recordingHintReal),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () async {
            fini = true;
            minuterie?.cancel();
            await widget.medias.annulerVocal();
            if (context.mounted) Navigator.of(context).pop();
          },
          child: Text(l.cancel),
        ),
        TextButton(onPressed: _arreter, child: Text(l.stopAndSend)),
      ],
    );
  }
}

/// Ligne du journal tenu sur le téléphone ; les noms de lieux viennent du
/// serveur (NL-RG-JRN-10) et se lisent sur la page Web de la navigation.
class EvenementTile extends StatelessWidget {
  const EvenementTile({super.key, required this.evenement, this.onTap});
  final EvenementLocal evenement;

  /// Note, photo, note vocale, incident ou avarie : actions du journal
  /// (NL-RG-JRN-06).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final e = evenement;
    final (icone, titre) = iconeTitreEvenement(l, e.type);
    final p = e.position;
    final positionnable = const {
      'debut',
      'position_automatique',
      'position_manuelle',
      'sos',
      'fin',
    }.contains(e.type);
    final details = [
      if (e.texte != null && e.texte!.isNotEmpty) e.texte!,
      if (e.dureeSecondes != null) fmtSeconds(e.dureeSecondes!),
      if (p != null)
        '${p.latitude.toStringAsFixed(5)}, ${p.longitude.toStringAsFixed(5)}'
      else if (positionnable)
        l.gpsUnavailable,
    ];
    final sos = e.type == 'sos';
    // NL-RG-JRN-11 : incident ou avarie mis en évidence, comme l'alerte SOS.
    final enEvidence = sos || e.type == 'incident';
    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: onTap,
      trailing: onTap == null ? null : const Icon(Icons.more_vert),
      leading: Icon(
        icone,
        color: enEvidence ? NlColors.alert : couleurIcone(context),
      ),
      title: Text(
        '${fmtTime(e.heure)} · $titre',
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: enEvidence ? NlColors.alert : null,
        ),
      ),
      subtitle: details.isEmpty ? null : Text(details.join('\n')),
    );
  }
}

// ------------------------------------------------- paramètres navigation

/// « Paramètres navigation » (NL-RG-NAV-42, NL-D-216) : bateau
/// et personnes alertées avec leurs cases de la
/// navigation en cours, changés par le serveur ; hors connexion, gardés sur
/// le téléphone et envoyés au retour (NL-RG-COM-05).
class ParametresNavigationScreen extends StatefulWidget {
  const ParametresNavigationScreen({super.key});

  @override
  State<ParametresNavigationScreen> createState() =>
      _ParametresNavigationScreenState();
}

class _ParametresNavigationScreenState
    extends State<ParametresNavigationScreen> {
  String? bateauId;
  final nomSortie = TextEditingController();
  String? nomInitial;
  final email = <String>{}, sms = <String>{};
  bool pret = false, envoi = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (pret) return;
    pret = true;
    final depot = _depot(context);
    final n = depot.conduite.enCours;
    if (n == null) return;
    bateauId = n.bateauId;
    nomInitial = n.nom;
    nomSortie.text = n.nom;
    for (final c in depot.contacts) {
      if (n.personnesAlertees.contains(c.id)) email.add(c.id);
      if (n.recoitSms(c.id)) sms.add(c.id);
    }
  }

  Future<void> _enregistrer() async {
    final depot = _depot(context);
    final l = AppLocalizations.of(context);
    final messager = ScaffoldMessenger.of(context);
    setState(() => envoi = true);
    // RG-SOR-11 : nom de l'aventure, pour cette sortie seulement.
    final nom = nomSortie.text.trim();
    final id = depot.conduite.enCours?.id;
    if (id != null && nom.isNotEmpty && nom != nomInitial) {
      try {
        await depot.modifierNavigation(id, {'nom': nom});
      } catch (e) {
        debugPrint('Nom de la sortie non envoyé : $e');
      }
    }
    final refus = await depot.changerParametres(
      bateau: depot.bateaux.where((b) => b.id == bateauId).firstOrNull,
      casesAmis: NavigationLocale.cases(
        [for (final c in depot.contacts) c.id],
        email: email,
        sms: depot.canalSms.disponible ? sms : null,
      ),
    );
    if (!mounted) return;
    setState(() => envoi = false);
    final attente = depot.conduite.enCours?.parametresEnAttente != null;
    final texte = refus != null
        ? (refus.message.isNotEmpty ? refus.message : l.errorGeneric)
        : (attente ? l.voyageParamsPending : l.voyageParamsSaved);
    messager.showSnackBar(
      SnackBar(content: Text(texte, key: const Key('params-result'))),
    );
    if (refus == null) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final depot = _depot(context);
    final l = AppLocalizations.of(context);
    final bateaux = depot.bateaux;
    final amis = depot.contacts;
    final smsCircuit = depot.canalSms.disponible;
    final petit = Theme.of(context).textTheme.bodySmall;
    Widget coche(String cle, Set<String> s, String id, bool possible) => Center(
      child: Checkbox(
        key: Key('params-$cle-$id'),
        value: s.contains(id),
        onChanged: possible
            ? (v) => setState(() => v == true ? s.add(id) : s.remove(id))
            : null,
      ),
    );
    return Scaffold(
      appBar: AppBar(title: Text(l.voyageParams)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            key: const Key('params-name'),
            controller: nomSortie,
            maxLength: 80,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l.outingName,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          if (bateaux.any((b) => b.id == bateauId)) ...[
            DropdownButtonFormField<String>(
              key: const Key('params-boat'),
              isExpanded: true,
              initialValue: bateauId,
              decoration: InputDecoration(
                labelText: l.boat,
                border: const OutlineInputBorder(),
              ),
              items: [
                for (final b in bateaux)
                  DropdownMenuItem(value: b.id, child: Text(b.nom)),
              ],
              onChanged: (v) => setState(() => bateauId = v ?? bateauId),
            ),
            const SizedBox(height: 16),
          ],
          const SizedBox(height: 20),
          Text(
            l.alertedFriends,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (amis.isEmpty)
            Text(l.noAlertablePerson)
          else
            Table(
              columnWidths: const {
                0: FlexColumnWidth(),
                1: FixedColumnWidth(60),
                2: FixedColumnWidth(60),
              },
              defaultVerticalAlignment: TableCellVerticalAlignment.middle,
              children: [
                TableRow(
                  children: [
                    const SizedBox.shrink(),
                    Center(child: Text(l.alertByEmail, style: petit)),
                    if (smsCircuit)
                      Center(child: Text(l.alertBySms, style: petit)),
                  ],
                ),
                for (final c in amis)
                  TableRow(
                    children: [
                      Text(c.nom),
                      coche(
                        'email',
                        email,
                        c.id,
                        (c.email?.trim().isNotEmpty ?? false) ||
                            c.utilisateurId != null,
                      ),
                      if (smsCircuit)
                        coche(
                          'sms',
                          sms,
                          c.id,
                          c.telephone?.trim().isNotEmpty ?? false,
                        ),
                    ],
                  ),
              ],
            ),
          const SizedBox(height: 20),
          _LienDeLaSortie(depot: depot),
          const SizedBox(height: 20),
          FilledButton(
            key: const Key('params-save'),
            onPressed: envoi ? null : _enregistrer,
            child: Text(l.save),
          ),
          const SizedBox(height: 16),
          const PiedDePage(),
        ],
      ),
    );
  }
}

/// Lien de la sortie dans « Réglages » (RG-SOR-11, RG-PAR-04) : copier,
/// remplacer (l'ancien est coupé), désactiver ou réactiver.
class _LienDeLaSortie extends StatelessWidget {
  const _LienDeLaSortie({required this.depot});
  final DepotReel depot;

  Future<void> _changer(BuildContext context, bool actif) async {
    final l = AppLocalizations.of(context);
    final messager = ScaffoldMessenger.of(context);
    if (actif && depot.conduite.enCours?.lienPublic != null) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l.linkReplace),
          content: Text(l.linkReplaceWarning),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l.cancel),
            ),
            FilledButton(
              key: const Key('link-replace-confirm'),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l.linkReplace),
            ),
          ],
        ),
      );
      if (ok != true) return;
    }
    String texte;
    try {
      await depot.changerLienPublic(actif);
      texte = actif ? l.linkReplaced : l.linkDisabled;
    } catch (e) {
      texte = l.linkFailed;
    }
    messager.showSnackBar(SnackBar(content: Text(texte)));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lien = depot.conduite.enCours?.lienPublic;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.linkTitle, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        if (lien == null)
          Text(l.linkNone, key: const Key('link-none'))
        else
          SelectableText(lien, key: const Key('link-url')),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            if (lien != null)
              OutlinedButton(
                key: const Key('link-copy'),
                onPressed: () async {
                  final messager = ScaffoldMessenger.of(context);
                  await Clipboard.setData(ClipboardData(text: lien));
                  messager.showSnackBar(SnackBar(content: Text(l.linkCopied)));
                },
                child: Text(l.linkCopy),
              ),
            OutlinedButton(
              key: const Key('link-replace'),
              onPressed: () => _changer(context, true),
              child: Text(lien == null ? l.linkOn : l.linkReplace),
            ),
            if (lien != null)
              OutlinedButton(
                key: const Key('link-off'),
                onPressed: () => _changer(context, false),
                child: Text(l.linkOff),
              ),
          ],
        ),
      ],
    );
  }
}

/// Délai du menu « Pas de réseau » : « 15 min », « 1 h », « 1 h 15 ».
String dureeDelai(int minutes) {
  final h = minutes ~/ 60, m = minutes % 60;
  if (h == 0) return '$m min';
  if (m == 0) return '$h h';
  return '$h h $m';
}
