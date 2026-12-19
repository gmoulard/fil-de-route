import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_localizations.dart';
import '../reel/conduite.dart';
import '../theme.dart';

/// Réponse à « Tout va bien ? » (RG-VEI-02).
enum ReponseVeille { toutVaBien, rentre, sos, silence }

/// Question « Tout va bien ? » de la veille (RG-VEI-02, RG-VEI-03) : le
/// téléphone sonne et vibre toutes les 2 minutes et laisse 10 minutes pour
/// répondre (« Tout va bien », « Je suis rentré », « SOS ») ; sans réponse,
/// la boîte se ferme sur [ReponseVeille.silence] et les amis sont prévenus.
/// Elle ne sonne que l'application ouverte : sonner téléphone verrouillé
/// reste à faire (TODO-2.5, TODO-5.16).
class QuestionVeille extends StatefulWidget {
  const QuestionVeille({
    super.key,
    this.delai = ConduiteNavigation.delaiReponseVeille,
    this.intervalle = ConduiteNavigation.intervalleVeille,
  });

  final Duration delai;
  final Duration intervalle;

  @override
  State<QuestionVeille> createState() => _QuestionVeilleState();
}

class _QuestionVeilleState extends State<QuestionVeille> {
  late Duration reste = widget.delai;
  Timer? minuterie;

  @override
  void initState() {
    super.initState();
    _sonner();
    minuterie = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final ecoule = widget.delai - reste + const Duration(seconds: 1);
      setState(() => reste -= const Duration(seconds: 1));
      if (reste <= Duration.zero) {
        Navigator.pop(context, ReponseVeille.silence);
      } else if (widget.intervalle.inSeconds > 0 &&
          ecoule.inSeconds % widget.intervalle.inSeconds == 0) {
        _sonner();
      }
    });
  }

  void _sonner() {
    unawaited(HapticFeedback.vibrate());
    unawaited(SystemSound.play(SystemSoundType.alert));
  }

  @override
  void dispose() {
    minuterie?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final min = reste.inMinutes;
    final sec = (reste.inSeconds % 60).toString().padLeft(2, '0');
    return PopScope(
      canPop: false,
      child: AlertDialog(
        key: const Key('veille-question'),
        title: Text(l.veilleTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.veilleText),
            const SizedBox(height: 12),
            Text(l.veilleRemaining('$min:$sec')),
          ],
        ),
        actions: [
          TextButton(
            key: const Key('veille-sos'),
            style: TextButton.styleFrom(foregroundColor: NlColors.alert),
            onPressed: () => Navigator.pop(context, ReponseVeille.sos),
            child: const Text('SOS'),
          ),
          TextButton(
            key: const Key('veille-rentre'),
            onPressed: () => Navigator.pop(context, ReponseVeille.rentre),
            child: Text(l.endVoyage),
          ),
          FilledButton(
            key: const Key('veille-bien'),
            onPressed: () => Navigator.pop(context, ReponseVeille.toutVaBien),
            child: Text(l.allGood),
          ),
        ],
      ),
    );
  }
}
