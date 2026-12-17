import 'dart:async';

import 'package:flutter/material.dart';

import '../data.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';

/// Page « Ajouter une personne » : nouveau contact permanent (NL-RG-NAV-26, NL-RG-CTC-01).
class AddPersonScreen extends StatefulWidget {
  const AddPersonScreen({super.key});

  @override
  State<AddPersonScreen> createState() => _AddPersonScreenState();
}

class _AddPersonScreenState extends State<AddPersonScreen> {
  final name = TextEditingController();
  final phone = TextEditingController();
  final email = TextEditingController();

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final ok =
        name.text.trim().isNotEmpty &&
        (phone.text.trim().isNotEmpty || email.text.trim().isNotEmpty);
    return Scaffold(
      appBar: AppBar(title: Text(l.addPerson)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(l.addPersonText),
          const SizedBox(height: 16),
          TextField(
            key: const Key('add-name'),
            controller: name,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: l.name,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('add-phone'),
            controller: phone,
            onChanged: (_) => setState(() {}),
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              labelText: l.phone,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: email,
            onChanged: (_) => setState(() {}),
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: l.email,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          Text(l.phoneNeededForSos),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: ok
                ? () => Navigator.of(context).pop(
                    Contact(
                      name: name.text.trim(),
                      phone: phone.text.trim().isEmpty
                          ? null
                          : phone.text.trim(),
                      email: email.text.trim().isEmpty
                          ? null
                          : email.text.trim(),
                    ),
                  )
                : null,
            child: Text(l.add),
          ),
        ],
      ),
    );
  }
}

String fmtSeconds(int s) => '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';

/// Fenêtre de résultat d'un envoi, avec « OK », fermée seule au bout d'une minute (NL-RG-COM-03).
Future<void> showSendResult(
  BuildContext context,
  String title,
  List<String> lines,
) {
  return showDialog<void>(
    context: context,
    builder: (_) => _SendResultDialog(title: title, lines: lines),
  );
}

class _SendResultDialog extends StatefulWidget {
  const _SendResultDialog({required this.title, required this.lines});
  final String title;
  final List<String> lines;

  @override
  State<_SendResultDialog> createState() => _SendResultDialogState();
}

class _SendResultDialogState extends State<_SendResultDialog> {
  Timer? timer;

  @override
  void initState() {
    super.initState();
    timer = Timer(const Duration(minutes: 1), () {
      if (mounted) Navigator.of(context).pop();
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      icon: const Icon(
        Icons.check_circle_outline,
        color: NlColors.teal,
        size: 36,
      ),
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [for (final l in widget.lines) Text(l)],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(AppLocalizations.of(context).ok),
        ),
      ],
    );
  }
}

/// Texte saisi, sans espaces autour ; vide s'il n'est que le texte modèle
/// [modele] (NL-RG-SOS-02, NL-RG-JRN-11, NL-D-211).
String sansModele(String saisi, String? modele) {
  final t = saisi.trim();
  return modele != null && t == modele.trim() ? '' : t;
}

/// Contrôleur prérempli avec [texte], le curseur posé à la fin (NL-D-211).
TextEditingController prerempli(String texte) =>
    TextEditingController.fromValue(
      TextEditingValue(
        text: texte,
        selection: TextSelection.collapsed(offset: texte.length),
      ),
    );

/// Renvoie le problème saisi (chaîne vide si aucun) à la confirmation, null si annulé.
/// Avec [bateau], « Problème rencontré » est prérempli avec le texte modèle
/// « Détresse sur `bateau` : », qui seul compte comme vide (NL-RG-SOS-02, NL-D-211).
class SosDialog extends StatefulWidget {
  const SosDialog({super.key, this.bateau, this.surNom});

  /// Compte par défaut sans nom : champ facultatif « Votre nom », remis à
  /// la confirmation (NL-RG-CPT-20, NL-D-266) ; vide : pas de champ.
  final ValueChanged<String>? surNom;

  /// Nom du bateau du texte modèle ; vide : pas de texte modèle.
  final String? bateau;

  @override
  State<SosDialog> createState() => _SosDialogState();
}

class _SosDialogState extends State<SosDialog> {
  String? modele;
  late final TextEditingController problem;
  final nom = TextEditingController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (modele != null || !mounted) return;
    final b = widget.bateau?.trim() ?? '';
    modele = b.isEmpty
        ? ''
        : AppLocalizations.of(context).sosProblemTemplate(b);
    problem = prerempli(modele!);
  }

  @override
  void dispose() {
    problem.dispose();
    nom.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      icon: const Icon(Icons.sos, color: NlColors.alert, size: 40),
      title: Text(l.sosQuestion),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l.sosConfirmText),
          if (widget.surNom != null) ...[
            const SizedBox(height: 12),
            TextField(
              key: const Key('sos-name'),
              controller: nom,
              autofillHints: const [AutofillHints.name],
              decoration: InputDecoration(
                labelText: l.sosYourName,
                border: const OutlineInputBorder(),
              ),
            ),
          ],
          const SizedBox(height: 12),
          TextField(
            key: const Key('sos-problem'),
            controller: problem,
            autofocus: modele?.isNotEmpty ?? false,
            // Champ sur 3 lignes (NL-D-166, proposition appliquée en attendant).
            minLines: 3,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: l.sosProblem,
              hintText: l.sosProblemHint,
              border: const OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: NlColors.alert,
            minimumSize: const Size(140, 44),
          ),
          onPressed: () {
            widget.surNom?.call(nom.text.trim());
            Navigator.pop(context, sansModele(problem.text, modele));
          },
          child: Text(l.sosConfirm),
        ),
      ],
    );
  }
}
