import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' show LatLng;
import 'package:path_provider/path_provider.dart';

import '../data.dart';
import '../depot/depot.dart';
import '../l10n/app_localizations.dart';
import '../reel/depot_reel.dart';
import '../reel/suivi.dart';
import '../reel/tuiles_prechargement.dart';
import '../theme.dart';
import 'photo_plein_ecran.dart';
import 'pied.dart';
import 'dashboard.dart' show SeaMap;
import 'navigation.dart' show fmtSeconds;

/// Icône et titre d'un événement du journal (NL-RG-JRN-06), les mêmes sur
/// l'écran de la navigation en cours et sur le récapitulatif d'une
/// navigation terminée ou suivie (« Paramètres navigation » : NL-RG-NAV-42,
/// NL-D-221).
(IconData, String) iconeTitreEvenement(AppLocalizations l, String type) =>
    switch (type) {
      'debut' => (Icons.flag_outlined, l.eventStart),
      'position_automatique' => (Icons.place_outlined, l.eventAutoPosition),
      'position_manuelle' => (Icons.place_outlined, l.eventManualPosition),
      'note' || 'ajout' => (Icons.edit_note, l.eventNote),
      'photo' => (Icons.photo_outlined, l.eventPhoto),
      'note_vocale' => (Icons.mic_none, l.eventVoice),
      'incident' => (Icons.report_problem_outlined, l.eventIncident),
      'parametres' => (Icons.tune, l.voyageParams),
      'sos' => (Icons.sos, l.eventSos),
      'tout_va_bien' => (Icons.check_circle_outline, l.eventAllGood),
      'fin' => (Icons.sports_score, l.eventEnd),
      _ => (Icons.circle_outlined, type),
    };

/// Vue ami de la vraie application, sur Android et iPhone (NL-RG-IOS-05,
/// NL-RG-AND-09) : page d'une navigation avec la carte, en lecture seule
/// (§6.2, §6.4, NL-RG-PAR-07, NL-RG-PAR-08), ouverte depuis « Navigations
/// enregistrées » (NL-D-234).

/// Page d'une navigation, en lecture seule : informations, fiche du bateau,
/// carte et tracé, journal avec photos et notes vocales, alertes SOS,
/// amis ; mise à jour pendant une navigation en cours.
class NavigationSuivieScreen extends StatefulWidget {
  const NavigationSuivieScreen({
    super.key,
    required this.navigationId,
    this.pas = const Duration(seconds: 30),
  });
  final String navigationId;
  final Duration? pas;

  @override
  State<NavigationSuivieScreen> createState() => _NavigationSuivieScreenState();
}

class _NavigationSuivieScreenState extends State<NavigationSuivieScreen> {
  SuiviNavigation? suivi;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (suivi != null) return;
    final d = DepotScope.of(context) as DepotReel;
    suivi = SuiviNavigation(
      api: d.api,
      navigationId: widget.navigationId,
      pas: widget.pas,
    )..charger();
  }

  @override
  void dispose() {
    suivi?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = suivi!;
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) {
        final d = s.detail;
        if (s.chargement) {
          return Scaffold(
            appBar: AppBar(),
            body: const PageAvecPied(child: CircularProgressIndicator()),
          );
        }
        if (d == null) {
          return Scaffold(
            appBar: AppBar(),
            body: PageAvecPied(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(l.followLoadError),
              ),
            ),
          );
        }
        final r = d.resume;
        String info(String t, String? v) => '$t : ${v ?? '—'}';
        final fiche = d.fiche;
        return Scaffold(
          appBar: AppBar(title: Text(r.nom)),
          body: RefreshIndicator(
            onRefresh: s.actualiser,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                if (r.enCours)
                  Text(
                    l.live,
                    key: const Key('follow-live'),
                    style: const TextStyle(
                      color: NlColors.alert,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                Text(info(l.boat, r.bateauNom)),
                Text(info(l.infoNavigator, d.navigateur?.nom)),
                Text(info(l.infoDeparture, fmtDate(l, r.debut.toLocal()))),
                Text(info(l.infoDeparturePlace, d.lieuDepart)),
                if (r.fin != null) ...[
                  Text(info(l.infoArrival, fmtDate(l, r.fin!.toLocal()))),
                  Text(info(l.infoArrivalPlace, d.lieuArrivee)),
                ],
                if (r.dureeMinutes != null)
                  Text(
                    info(
                      l.infoDuration,
                      fmtDuration(l, Duration(minutes: r.dureeMinutes!)),
                    ),
                  ),
                if (r.distanceMetres != null)
                  Text(
                    info(
                      l.infoDistance,
                      l.distanceNm(fmtMilles(l, r.distanceMetres!)),
                    ),
                  ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 260,
                  child: CarteSuivi(
                    trace: s.trace,
                    enCours: r.enCours,
                    reduite: true,
                  ),
                ),
                const SizedBox(height: 16),
                // NL-RG-PAR-08 : fiche du bateau et amis.
                if (fiche != null)
                  ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    title: Text(l.followBoatSheet),
                    children: [
                      for (final (t, k, u) in [
                        (l.boatLength, 'longueurPieds', ' ${l.unitFeet}'),
                        (l.boatWidth, 'largeurMetres', ' m'),
                        (l.boatRegistration, 'immatriculation', ''),
                        (l.boatHomePort, 'portAttache', ''),
                        (l.boatEngine, 'moteur', ''),
                        (l.boatDraft, 'tirantEauMetres', ' m'),
                      ])
                        if (fiche[k] != null)
                          ListTile(
                            dense: true,
                            title: Text(t),
                            trailing: Text('${fiche[k]}$u'),
                          ),
                    ],
                  ),
                // NL-D-176, NL-D-186 : une seule liste « Amis ».
                if (d.amis.isNotEmpty)
                  ExpansionTile(
                    key: const Key('follow-friends'),
                    tilePadding: EdgeInsets.zero,
                    title: Text(
                      '${l.followFollowers} '
                      '(${d.amis.length})',
                    ),
                    children: [
                      for (final p in d.amis)
                        ListTile(
                          dense: true,
                          title: Text(p.nom),
                          subtitle: p.telephone == null
                              ? null
                              : Text(p.telephone!),
                        ),
                    ],
                  ),
                if (s.alertes.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    l.followSosAlerts,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(color: NlColors.alert),
                  ),
                  for (final a in s.alertes)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.sos, color: NlColors.alert),
                      title: Text(fmtDate(l, a.heure)),
                      subtitle: Text(
                        [
                          if (a.probleme != null) a.probleme!,
                          if (a.position != null)
                            '${a.position!.latitude.toStringAsFixed(5)}, ${a.position!.longitude.toStringAsFixed(5)}',
                        ].join('\n'),
                      ),
                    ),
                ],
                const SizedBox(height: 16),
                Text(l.logbook, style: Theme.of(context).textTheme.titleMedium),
                for (final e in s.journal.reversed)
                  EvenementSuiviTile(evenement: e, suivi: s),
                const PiedDePage(),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Carte de la navigation : tracé, dernière position (cahier des charges §6.2),
/// fond OpenStreetMap (RG-CAR-01). Bouton « Couverture » (NL-RG-NAV-58,
/// désactivé par défaut) : couche de l'opérateur du téléphone et cases
/// « Réseau souvent absent » (NL-RG-NAV-60) ; le tracé est en pointillé là où
/// les points sont arrivés en retard (NL-RG-NAV-59).
class CarteSuivi extends StatefulWidget {
  const CarteSuivi({
    super.key,
    required this.trace,
    required this.enCours,
    this.reduite = false,
  });
  final List<PositionGps> trace;
  final bool enCours;

  /// Petite carte d'une page (RG-CAR-07, NL-D-422) : ni bouton ni légende,
  /// seulement le tracé et la mention du fond ; un toucher l'ouvre en plein
  /// écran, où bouton et légende restent, « Retour » en bas à droite.
  final bool reduite;

  @override
  State<CarteSuivi> createState() => _CarteSuiviState();
}

/// Tronçons du tracé, en pointillé quand le point d'arrivée est en retard.
List<(List<LatLng>, bool)> tronconsDeTrace(List<PositionGps> trace) =>
    _CarteSuiviState.troncons(trace);

class _CarteSuiviState extends State<CarteSuivi> {
  bool couverture = false;
  bool trous = true;

  /// Tronçons du tracé : un tronçon est en pointillé quand son point d'arrivée
  /// est arrivé en retard.
  static List<(List<LatLng>, bool)> troncons(List<PositionGps> trace) {
    final r = <(List<LatLng>, bool)>[];
    for (var i = 1; i < trace.length; i++) {
      final a = LatLng(trace[i - 1].latitude, trace[i - 1].longitude);
      final b = LatLng(trace[i].latitude, trace[i].longitude);
      final retard = trace[i].enRetard;
      if (r.isNotEmpty && r.last.$2 == retard) {
        r.last.$1.add(b);
      } else {
        r.add(([a, b], retard));
      }
    }
    return r;
  }

  /// Plein écran de la petite carte (NL-D-422) : même carte, bouton et
  /// légende compris, « Retour » en bas à droite.
  void _pleinEcran() {
    final l = AppLocalizations.of(context);
    final d = context.getInheritedWidgetOfExactType<DepotScope>()?.notifier;
    unawaited(
      Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (c) {
            final plein = Scaffold(
              body: Stack(
                children: [
                  Positioned.fill(
                    child: CarteSuivi(
                      key: const Key('follow-map-full'),
                      trace: widget.trace,
                      enCours: widget.enCours,
                    ),
                  ),
                  SafeArea(
                    child: Align(
                      alignment: Alignment.bottomRight,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 28),
                        child: FilledButton(
                          key: const Key('follow-map-back'),
                          onPressed: () => Navigator.of(c).pop(),
                          child: Text(l.back),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
            return d == null ? plein : DepotScope(depot: d, child: plein);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final trace = widget.trace;
    final enCours = widget.enCours;
    final scope = DepotScope.of(context);
    final reel = scope is DepotReel ? scope : null;
    final pts = [for (final p in trace) LatLng(p.latitude, p.longitude)];
    if (pts.isEmpty) {
      return Center(child: Text(l.followNoPosition));
    }
    final bounds = LatLngBounds.fromPoints(
      pts.length == 1 ? [pts.first, pts.first] : pts,
    );
    Widget point(Color c, {bool anneau = false}) => DecoratedBox(
      decoration: BoxDecoration(
        color: c,
        shape: BoxShape.circle,
        border: anneau ? Border.all(color: NlColors.white, width: 4) : null,
      ),
    );
    final parties = troncons(trace);
    final avecRetard = parties.any((t) => t.$2);
    final carte = FlutterMap(
      key: const Key('follow-map'),
      options: MapOptions(
        initialCameraFit: CameraFit.bounds(
          bounds: bounds,
          padding: const EdgeInsets.all(36),
          maxZoom: 14,
        ),
        backgroundColor: const Color(0xFFDCEFF8),
        onTap: widget.reduite ? (_, _) => _pleinEcran() : null,
      ),
      children: [
        if (SeaMap.tilesEnabled) ...[
          TileLayer(
            urlTemplate: modeleFondCarte,
            tileProvider: fondsEnCache(),
            userAgentPackageName: 'org.moulard.roadlink',
          ),
        ],
        if (couverture && reel != null && !widget.reduite) ...[
          TileLayer(
            key: const Key('coverage-layer'),
            urlTemplate: reel.modeleCouverture(),
            userAgentPackageName: 'org.moulard.roadlink',
            evictErrorTileStrategy: EvictErrorTileStrategy.dispose,
          ),
          if (trous)
            TileLayer(
              key: const Key('holes-layer'),
              urlTemplate: reel.modeleCouverture(trous: true),
              userAgentPackageName: 'org.moulard.roadlink',
              evictErrorTileStrategy: EvictErrorTileStrategy.dispose,
            ),
        ],
        PolylineLayer(
          polylines: [
            if (parties.isEmpty)
              Polyline(points: pts, strokeWidth: 3.5, color: NlColors.ink)
            else
              for (final t in parties)
                Polyline(
                  points: t.$1,
                  strokeWidth: 3.5,
                  color: NlColors.ink,
                  pattern: t.$2
                      ? StrokePattern.dashed(segments: const [6, 6])
                      : const StrokePattern.solid(),
                ),
          ],
        ),
        MarkerLayer(
          markers: [
            Marker(
              point: pts.first,
              width: 16,
              height: 16,
              child: point(NlColors.ink),
            ),
            Marker(
              point: pts.last,
              width: 22,
              height: 22,
              child: point(
                enCours ? NlColors.alert : NlColors.accent,
                anneau: true,
              ),
            ),
          ],
        ),
        const MentionCarte(),
      ],
    );
    final cadre = ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: carte,
    );
    if (reel == null || widget.reduite) return cadre;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: cadre),
        Row(
          children: [
            TextButton.icon(
              key: const Key('coverage-button'),
              onPressed: () => setState(() => couverture = !couverture),
              icon: const Icon(Icons.signal_cellular_alt),
              label: Text(couverture ? l.coverageHide : l.coverageButton),
            ),
            if (couverture)
              Expanded(
                child: CheckboxListTile(
                  key: const Key('coverage-holes'),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(l.coverageHoles),
                  value: trous,
                  onChanged: (v) => setState(() => trous = v ?? true),
                ),
              ),
          ],
        ),
        if (couverture)
          Text(
            l.coverageSource,
            key: const Key('coverage-source'),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        if (avecRetard)
          Text(
            l.coverageLegendLate,
            key: const Key('coverage-late'),
            style: Theme.of(context).textTheme.bodySmall,
          ),
      ],
    );
  }
}

TileProvider? _fonds;

/// Fournisseur de dalles du fond de carte, avec le cache de [cacheCarte] :
/// les dalles déjà vues ne sont pas retéléchargées (RG-CAR-02, RG-CAR-05).
TileProvider fondsEnCache() => _fonds ??= NetworkTileProvider(
  cachingProvider: cacheCarte(),
  httpClient: ClientDallesSecours(),
);

/// Mention du fond de carte, sur toutes les cartes (RG-CAR-01) :
/// « © les contributeurs d'OpenStreetMap », en bas de la carte, sur un fond
/// clair arrondi.
class MentionCarte extends StatelessWidget {
  const MentionCarte({super.key});

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.bottomCenter,
    child: Padding(
      padding: const EdgeInsets.all(6),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: NlColors.white.withValues(alpha: .85),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          child: Text(
            AppLocalizations.of(context).mapAttribution,
            key: const Key('map-attribution'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 10, color: NlColors.ink),
          ),
        ),
      ),
    ),
  );
}

/// Ligne du journal : photo affichée, ouverte en grand au toucher
/// (NL-RG-JRN-12), note vocale à écouter (NL-RG-JRN-03).
class EvenementSuiviTile extends StatefulWidget {
  const EvenementSuiviTile({
    super.key,
    required this.evenement,
    required this.suivi,
  });
  final EvenementSuivi evenement;
  final SuiviNavigation suivi;

  @override
  State<EvenementSuiviTile> createState() => _EvenementSuiviTileState();
}

class _EvenementSuiviTileState extends State<EvenementSuiviTile> {
  Future<dynamic>? photo;
  AudioPlayer? lecteur;
  bool lecture = false;

  @override
  void initState() {
    super.initState();
    final e = widget.evenement;
    if (e.type == 'photo' && e.fichierRecu) {
      photo = widget.suivi.fichier(e.id);
    }
  }

  @override
  void dispose() {
    lecteur?.dispose();
    super.dispose();
  }

  /// Note vocale : fichier lu sur le serveur, écrit dans le cache, puis joué.
  Future<void> _ecouter() async {
    if (lecture) {
      await lecteur?.stop();
      setState(() => lecture = false);
      return;
    }
    final o = await widget.suivi.fichier(widget.evenement.id);
    if (o == null || !mounted) return;
    try {
      final dir = await getTemporaryDirectory();
      final f = File('${dir.path}/vocal-${widget.evenement.id}.m4a');
      await f.writeAsBytes(o);
      final p = lecteur ??= AudioPlayer();
      p.onPlayerComplete.listen((_) {
        if (mounted) setState(() => lecture = false);
      });
      await p.play(DeviceFileSource(f.path));
      if (mounted) setState(() => lecture = true);
    } catch (e) {
      debugPrint('Note vocale : $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final e = widget.evenement;
    final (icone, titre) = iconeTitreEvenement(l, e.type);
    final p = e.position;
    final details = [
      if (e.texte != null && e.texte!.isNotEmpty) e.texte!,
      if (e.lieu != null) e.lieu!,
      if (p != null)
        '${p.latitude.toStringAsFixed(5)}, ${p.longitude.toStringAsFixed(5)}',
      if (e.dureeSecondes != null) fmtSeconds(e.dureeSecondes!),
      if (e.type == 'note_vocale' && e.fichierEfface) l.mediaErased,
    ];
    final sos = e.type == 'sos';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(icone, color: sos ? NlColors.alert : NlColors.teal),
          title: Text(
            e.auteur == null
                ? '${fmtTime(e.heure)} · $titre'
                : '${fmtTime(e.heure)} · $titre · ${e.auteur}',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: sos ? NlColors.alert : null,
            ),
          ),
          subtitle: details.isEmpty ? null : Text(details.join('\n')),
          trailing: e.type == 'note_vocale'
              ? (e.fichierRecu
                    ? TextButton.icon(
                        icon: Icon(lecture ? Icons.stop : Icons.play_arrow),
                        label: Text(lecture ? l.followStop : l.followListen),
                        onPressed: _ecouter,
                      )
                    : null)
              : null,
        ),
        if (e.type == 'photo')
          e.fichierRecu
              ? FutureBuilder<dynamic>(
                  future: photo,
                  builder: (context, snap) => snap.data == null
                      ? const SizedBox(height: 8)
                      : Semantics(
                          button: true,
                          label: l.photoOpen,
                          child: GestureDetector(
                            key: Key('photo-${e.id}'),
                            onTap: () => PhotoPleinEcran.ouvrir(
                              context,
                              snap.data,
                              'roadlink-${e.id}.jpg',
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.memory(snap.data, fit: BoxFit.cover),
                            ),
                          ),
                        ),
                )
              : Text(e.fichierEfface ? l.mediaErased : l.followFileMissing),
      ],
    );
  }
}
