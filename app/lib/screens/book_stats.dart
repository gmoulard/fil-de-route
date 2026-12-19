import 'package:flutter/material.dart';

import '../depot/depot.dart';
import '../l10n/app_localizations.dart';
import '../reel/statistiques_book.dart';

/// Statistiques du book : nombre de sorties, kilomètres et durée, au total,
/// par année et par type de sortie (RG-BOK-03).
class StatistiquesBookScreen extends StatelessWidget {
  const StatistiquesBookScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = StatistiquesBook(DepotScope.of(context).navigations);
    Widget ligne(String titre, TotauxBook t) => ListTile(
      title: Text(titre),
      subtitle: Text(
        '${l.bookStatsCount(t.nombre)} · ${l.bookKm(t.kilometres)} · '
        '${l.bookDuree(t.minutes ~/ 60, t.minutes % 60)}',
      ),
    );
    final annees = s.parAnnee.keys.toList()..sort((a, b) => b.compareTo(a));
    final types = s.parType.keys.toList()..sort();
    return Scaffold(
      appBar: AppBar(title: Text(l.bookStats)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ligne(l.bookTotal, s.total),
          const Divider(),
          Text(l.bookParAnnee, style: Theme.of(context).textTheme.titleMedium),
          for (final a in annees) ligne('$a', s.parAnnee[a]!),
          const Divider(),
          Text(l.bookParType, style: Theme.of(context).textTheme.titleMedium),
          for (final t in types) ligne(t, s.parType[t]!),
        ],
      ),
    );
  }
}
