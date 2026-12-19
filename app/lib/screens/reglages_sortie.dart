import 'package:flutter/material.dart';

import '../depot/modeles.dart';
import '../l10n/app_localizations.dart';
import '../reel/api.dart' show ErreurApi, HorsConnexion;
import '../reel/depot_reel.dart';
import 'compte.dart' show ContactsScreen;
import 'navigation_reel.dart' show cleType, nomTypeAffiche;

/// Les quatre types de base, toujours proposés (RG-TYP-01, RG-TYP-06).
const typesDeBaseReglage = ['Balade', 'Marche', 'Roller', 'Vélo'];

/// Rubrique « Mes sorties » de « Paramètres » (RG-PRM-01) : mes amis, lien de
/// chaque nouvelle aventure, rappel d'arrêt, veille, délai de « En pause » et
/// durée du « Tout va bien » en tête. Ces réglages restent sur le téléphone
/// en attendant les champs du serveur (Q-35).
class RubriqueMesSorties extends StatelessWidget {
  const RubriqueMesSorties({super.key, required this.depot});
  final DepotReel depot;

  static const delaisPause = [15, 30, 45, 60, 120];
  static const dureesToutVaBien = [1, 2, 4, 8, 12];

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final pause = delaisPause.contains(depot.delaiPauseMinutes)
        ? depot.delaiPauseMinutes
        : 30;
    final duree = dureesToutVaBien.contains(depot.dureeToutVaBienHeures)
        ? depot.dureeToutVaBienHeures
        : 2;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          key: const Key('settings-friends'),
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.people_outline),
          title: Text(l.menuContacts),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => const ContactsScreen())),
        ),
        SwitchListTile(
          key: const Key('settings-link'),
          contentPadding: EdgeInsets.zero,
          title: Text(l.settingsLinkPerAdventure),
          value: depot.lienParAventure,
          onChanged: (v) => depot.reglerSortie(lienParAventure: v),
        ),
        SwitchListTile(
          key: const Key('settings-stop-reminder'),
          contentPadding: EdgeInsets.zero,
          title: Text(l.settingsStopReminder),
          value: depot.rappelArret,
          onChanged: (v) => depot.reglerSortie(rappelArret: v),
        ),
        SwitchListTile(
          key: const Key('settings-watch'),
          contentPadding: EdgeInsets.zero,
          title: Text(l.settingsWatch),
          value: depot.veille,
          onChanged: (v) => depot.reglerSortie(veille: v),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<int>(
          key: const Key('settings-pause-delay'),
          isExpanded: true,
          initialValue: pause,
          decoration: InputDecoration(labelText: l.settingsPauseDelay),
          items: [
            for (final m in delaisPause)
              DropdownMenuItem(value: m, child: Text(l.settingsMinutes(m))),
          ],
          onChanged: (m) {
            if (m != null) depot.reglerSortie(delaiPauseMinutes: m);
          },
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<int>(
          key: const Key('settings-top-duration'),
          isExpanded: true,
          initialValue: duree,
          decoration: InputDecoration(labelText: l.settingsTopDuration),
          items: [
            for (final h in dureesToutVaBien)
              DropdownMenuItem(value: h, child: Text(l.settingsHours(h))),
          ],
          onChanged: (h) {
            if (h != null) depot.reglerSortie(dureeToutVaBienHeures: h);
          },
        ),
        const SizedBox(height: 8),
        Text(l.settingsLocalHint, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

/// Opérateurs proposés dans « Réseau de mon téléphone » (NL-RG-PRM-10) : code
/// du serveur et nom affiché. Les réseaux d'outre-mer restent à ajouter.
const operateursProposes = {
  'orange': 'Orange',
  'sfr': 'SFR',
  'bouygues': 'Bouygues Telecom',
  'free': 'Free',
};

/// Rubrique « Réseau de mon téléphone » de « Paramètres » (NL-RG-PRM-10,
/// NL-RG-PRM-11, D-36) : opérateur du téléphone et contribution à la carte des
/// trous de réseau.
class RubriqueReseau extends StatelessWidget {
  const RubriqueReseau({super.key, required this.depot});
  final DepotReel depot;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final actuel = operateursProposes.containsKey(depot.operateur)
        ? depot.operateur
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<String?>(
          key: const Key('settings-operator'),
          isExpanded: true,
          initialValue: actuel,
          decoration: InputDecoration(labelText: l.settingsNetwork),
          items: [
            DropdownMenuItem<String?>(
              value: null,
              child: Text(l.settingsNetworkUnknown),
            ),
            for (final e in operateursProposes.entries)
              DropdownMenuItem<String?>(value: e.key, child: Text(e.value)),
          ],
          onChanged: (v) => depot.choisirOperateur(v),
        ),
        const SizedBox(height: 4),
        Text(
          l.settingsNetworkHint,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        SwitchListTile(
          key: const Key('settings-contribute'),
          contentPadding: EdgeInsets.zero,
          title: Text(l.settingsContribute),
          value: depot.contribuerTrousReseau,
          onChanged: (v) => depot.reglerContribution(v),
        ),
      ],
    );
  }
}

/// Types ajoutés par le voyageur, hors des quatre types de base, encore en
/// service (RG-TYP-06).
List<BateauNl> typesAjoutes(Iterable<BateauNl> bateaux) => [
  for (final b in bateaux)
    if (!b.masque &&
        b.nom.trim().isNotEmpty &&
        !typesDeBaseReglage.any((t) => cleType(t) == cleType(b.nom)))
      b,
];

/// Rubrique « Mes types de sortie » (RG-TYP-06) : retirer un type ajouté.
class RubriqueTypesSortie extends StatelessWidget {
  const RubriqueTypesSortie({super.key, required this.depot});
  final DepotReel depot;

  Future<void> _retirer(BuildContext context, BateauNl type) async {
    final l = AppLocalizations.of(context);
    final messager = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        content: Text(l.settingsTypeRemoveConfirm(type.nom)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            key: const Key('type-remove-confirm'),
            onPressed: () => Navigator.pop(c, true),
            child: Text(l.settingsTypeRemove),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await depot.retirerType(type);
    } on HorsConnexion {
      messager.showSnackBar(SnackBar(content: Text(l.subscribeOffline)));
    } on ErreurApi catch (e) {
      messager.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final types = typesAjoutes(depot.bateaux);
    if (types.isEmpty) {
      return Text(l.settingsTypesNone, key: const Key('types-none'));
    }
    return Column(
      children: [
        for (final t in types)
          ListTile(
            key: Key('type-${t.id}'),
            contentPadding: EdgeInsets.zero,
            title: Text(nomTypeAffiche(l, t.nom)),
            trailing: TextButton(
              key: Key('type-remove-${t.id}'),
              onPressed: () => _retirer(context, t),
              child: Text(l.settingsTypeRemove),
            ),
          ),
      ],
    );
  }
}
