import 'package:flutter/material.dart';

import '../data/pro_options.dart';
import '../l10n/strings.dart';
import '../models/artisan.dart';

/// "Décrire mon problème": the client says what is wrong and how urgent it
/// is, and gets the first WhatsApp message ready. Everything is optional.
/// Gives the message, or `null` if the sheet was closed.
Future<String?> showProblemSheet(BuildContext context, Artisan artisan) =>
    showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _ProblemSheet(artisan: artisan),
    );

class _ProblemSheet extends StatefulWidget {
  const _ProblemSheet({required this.artisan});

  final Artisan artisan;

  @override
  State<_ProblemSheet> createState() => _ProblemSheetState();
}

class _ProblemSheetState extends State<_ProblemSheet> {
  static const _urgencies = ['urgent', 'today', 'week'];

  final _note = TextEditingController();
  String? _problem;
  String? _urgency;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  String _message() {
    final note = _note.text.trim();
    return [
      context.t('wa_message'),
      if (_problem != null)
        context.t('wa_problem', {
          'n': serviceName(widget.artisan.categoryId, _problem!, context.lang),
        }),
      if (_urgency != null)
        context.t('wa_urgency', {'n': context.t('urgency_$_urgency')}),
      if (note.isNotEmpty) note,
    ].join('\n');
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.artisan;
    final problems = a.services.isNotEmpty
        ? a.services
        : (servicesByTrade[a.categoryId]?.keys.toList() ?? const <String>[]);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.t('problem_title'),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (problems.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                context.t('problem_what'),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final key in problems)
                    ChoiceChip(
                      key: Key('problem-$key'),
                      label: Text(serviceName(a.categoryId, key, context.lang)),
                      selected: _problem == key,
                      onSelected: (on) =>
                          setState(() => _problem = on ? key : null),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            Text(
              context.t('problem_urgency'),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final u in _urgencies)
                  ChoiceChip(
                    key: Key('urgency-$u'),
                    label: Text(context.t('urgency_$u')),
                    selected: _urgency == u,
                    onSelected: (on) =>
                        setState(() => _urgency = on ? u : null),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              key: const Key('problem-note'),
              controller: _note,
              maxLines: 3,
              maxLength: 300,
              decoration: InputDecoration(labelText: context.t('problem_note')),
            ),
            Text(
              context.t('problem_photo'),
              style: const TextStyle(fontSize: 12.5),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              key: const Key('problem-send'),
              onPressed: () => Navigator.of(context).pop(_message()),
              icon: const Icon(Icons.send_rounded),
              label: Text(context.t('problem_send')),
            ),
          ],
        ),
      ),
    );
  }
}
