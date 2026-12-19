import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../reel/api.dart';
import '../reel/depot_reel.dart';

/// « Partir à plusieurs » (RG-GRP-01, RG-GRP-03) : le créateur ajoute parmi
/// ses amis qui ont un compte, retire ; un participant se retire lui-même.
class PartirAPlusieursScreen extends StatefulWidget {
  const PartirAPlusieursScreen({
    super.key,
    required this.depot,
    required this.navigationId,
  });

  final DepotReel depot;
  final String navigationId;

  @override
  State<PartirAPlusieursScreen> createState() => _PartirAPlusieursState();
}

class _PartirAPlusieursState extends State<PartirAPlusieursScreen> {
  List<Map<String, Object?>> participants = const [];
  bool charge = false;
  String? erreur;
  String? moi;

  String get _chemin => '/v1/navigations/${widget.navigationId}/participants';

  @override
  void initState() {
    super.initState();
    _lire();
  }

  Future<void> _lire() async {
    try {
      moi ??=
          (await widget.depot.api.appelObjet('GET', '/v1/compte'))['id']
              as String?;
      final r = await widget.depot.api.appelObjet('GET', _chemin);
      if (!mounted) return;
      setState(() {
        participants = [
          for (final p in (r['participants'] as List? ?? const []))
            if (p is Map) Map<String, Object?>.from(p),
        ];
        charge = true;
        erreur = null;
      });
    } on Exception catch (e) {
      if (mounted) setState(() => erreur = _texte(e));
    }
  }

  String _texte(Object e) => e is ErreurApi && e.message.isNotEmpty
      ? e.message
      : e is HorsConnexion
      ? '…'
      : '$e';

  Future<void> _agir(String methode, String utilisateurId) async {
    try {
      await widget.depot.api.appel(methode, '$_chemin/$utilisateurId');
      await _lire();
    } on Exception catch (e) {
      if (mounted) setState(() => erreur = _texte(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final deja = {for (final p in participants) p['id']};
    final createur = participants.any(
      (p) => p['createur'] == true && p['id'] == moi,
    );
    final amis = [
      for (final c in widget.depot.contacts)
        if (c.utilisateurId != null && !deja.contains(c.utilisateurId)) c,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l.groupTitle)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(l.groupIntro),
          const SizedBox(height: 12),
          if (erreur != null)
            Text(
              l.groupError(erreur!),
              key: const Key('groupe-erreur'),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          if (!charge && erreur == null) const LinearProgressIndicator(),
          for (final p in participants)
            ListTile(
              key: Key('participant-${p['id']}'),
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.person_outline),
              title: Text('${p['nom']}'),
              subtitle: p['createur'] == true ? Text(l.groupCreator) : null,
              trailing: p['createur'] == true
                  ? null
                  : createur
                  ? TextButton(
                      onPressed: () => _agir('DELETE', '${p['id']}'),
                      child: Text(l.groupRemove),
                    )
                  : p['id'] == moi
                  ? TextButton(
                      onPressed: () => _agir('DELETE', '${p['id']}'),
                      child: Text(l.groupLeave),
                    )
                  : null,
            ),
          if (createur) ...[
            const SizedBox(height: 16),
            Text(l.groupAdd, style: Theme.of(context).textTheme.titleMedium),
            if (amis.isEmpty) Text(l.groupNoFriend),
            for (final c in amis)
              ListTile(
                key: Key('ami-${c.utilisateurId}'),
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.person_add_alt),
                title: Text(c.nom),
                onTap: () => _agir('PUT', c.utilisateurId!),
              ),
          ],
        ],
      ),
    );
  }
}
