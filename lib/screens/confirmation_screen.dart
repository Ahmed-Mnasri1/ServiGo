import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../theme/app_theme.dart';

/// Screen "9 · Confirmation": every sending ends with a clear answer.
/// "Retour à l'accueil" always brings the user back to the home screen.
class ConfirmationScreen extends StatelessWidget {
  const ConfirmationScreen({super.key, required this.isReport});

  /// `true` after a report, `false` after a review.
  final bool isReport;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).popUntil((r) => r.isFirst);
      },
      child: Scaffold(
        backgroundColor: context.card,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Spacer(),
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: AppTheme.success.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    size: 52,
                    color: AppTheme.success,
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  context.t('thanks'),
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 10),
                Text(
                  context.t(isReport ? 'report_sent' : 'review_published'),
                  key: const Key('confirmation-message'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.45,
                    color: AppTheme.muted,
                  ),
                ),
                const Spacer(),
                FilledButton(
                  key: const Key('back-home'),
                  onPressed: () =>
                      Navigator.of(context).popUntil((r) => r.isFirst),
                  child: Text(context.t('back_home')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
