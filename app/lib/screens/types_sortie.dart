import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../reel/depot_reel.dart';
import 'connexion.dart' show messageErreur;
import 'navigation_reel.dart' show typesDeSortieDeBase;

/// Rubrique « Mes types de sortie » de « Paramètres » (RG-PRM-01, RG-TYP-06) :
/// les types ajoutés se retirent ; les quatre types de base restent.
class RubriqueTypes extends StatelessWidget {
  const RubriqueTypes({super.key, required this.depot});
  final DepotReel depot;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final ajoutes = [
      for (final b in depot.bateaux)
        if (!b.masque && !typesDeSortieDeBase.contains(b.nom.trim())) b,
    ];
    if (ajoutes.isEmpty) {
      return Text(l.typesNone, key: const Key('types-none'));
    }
    return Column(
      children: [
        for (final b in ajoutes)
          ListTile(
            key: Key('type-${b.id}'),
            contentPadding: EdgeInsets.zero,
            title: Text(b.nom),
            trailing: TextButton(
              key: Key('type-remove-${b.id}'),
              onPressed: () => _retirer(context, l, b.id),
              child: Text(l.typeRemove),
            ),
          ),
      ],
    );
  }

  Future<void> _retirer(
    BuildContext context,
    AppLocalizations l,
    String id,
  ) async {
    final messager = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.typeRemoveTitle),
        content: Text(l.typeRemoveBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            key: const Key('type-remove-confirm'),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.typeRemove),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await depot.enregistrerBateau(id, {'masque': true});
      messager.showSnackBar(SnackBar(content: Text(l.typeRemoved)));
    } catch (e) {
      messager.showSnackBar(SnackBar(content: Text(messageErreur(l, e))));
    }
  }
}
