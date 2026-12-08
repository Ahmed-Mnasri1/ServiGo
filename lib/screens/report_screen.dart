import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../models/review.dart';
import '../models/service_category.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'confirmation_screen.dart';

/// Screen "8 · Signalement": five reasons and an optional description.
/// The identity of the customer is not given to the provider.
class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key, required this.artisanId});

  final String artisanId;

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final _details = TextEditingController();
  String? _reason;
  bool _showError = false;

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  void _send() {
    if (_reason == null) {
      setState(() => _showError = true);
      return;
    }
    AppScope.read(context).addReport(widget.artisanId, _reason!, _details.text);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => const ConfirmationScreen(isReport: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final lang = state.lang;
    final a = state.artisanById(widget.artisanId);
    final job = a == null ? '' : ServiceCategory.byId(a.categoryId).job(lang);

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.t('report_title'),
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
            ),
            if (a != null)
              Text(
                '${a.displayName(lang)} · $job',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.muted,
                ),
              ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.t('what_happened'),
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: context.navy,
                ),
              ),
              const SizedBox(height: 10),
              for (final r in reportReasons) ...[
                _ReasonTile(
                  key: Key('reason-$r'),
                  label: context.t('reason_$r'),
                  selected: _reason == r,
                  onTap: () => setState(() {
                    _reason = r;
                    _showError = false;
                  }),
                ),
                const SizedBox(height: 8),
              ],
              if (_showError)
                Text(
                  context.t('pick_reason'),
                  key: const Key('reason-error'),
                  style: const TextStyle(
                    color: AppTheme.danger,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              const SizedBox(height: 8),
              TextField(
                key: const Key('report-text'),
                controller: _details,
                minLines: 3,
                maxLines: 5,
                maxLength: 300,
                decoration: InputDecoration(hintText: context.t('report_hint')),
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.orange.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.lock_outline_rounded,
                      size: 18,
                      color: Color(0xFFB45309),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        context.t('identity_note'),
                        style: const TextStyle(fontSize: 12.5),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                key: const Key('send-report'),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFB3261E),
                ),
                onPressed: _send,
                child: Text(context.t('send_report')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReasonTile extends StatelessWidget {
  const _ReasonTile({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppTheme.danger.withValues(alpha: 0.14) : context.card,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected
                  ? const Color(0xFFB3261E)
                  : Colors.blueGrey.shade100,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: selected ? const Color(0xFFB3261E) : Colors.blueGrey,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: context.navy,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
