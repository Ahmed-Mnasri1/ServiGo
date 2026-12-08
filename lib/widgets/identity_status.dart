import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../models/account.dart';
import '../theme/app_theme.dart';

/// "Identity check" line: the CIN is waiting for a check, or was checked.
class IdentityStatus extends StatelessWidget {
  const IdentityStatus({super.key, required this.status});

  final VerificationStatus status;

  @override
  Widget build(BuildContext context) {
    final (icon, color, key) = switch (status) {
      VerificationStatus.pending => (
        Icons.hourglass_top_rounded,
        AppTheme.orange,
        'identity_pending',
      ),
      VerificationStatus.verified => (
        Icons.verified_rounded,
        AppTheme.success,
        'identity_verified',
      ),
      VerificationStatus.rejected => (
        Icons.error_outline_rounded,
        AppTheme.danger,
        'identity_rejected',
      ),
    };
    return Row(
      key: const Key('identity-status'),
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            context.t(key),
            style: TextStyle(fontSize: 12.5, color: color),
          ),
        ),
      ],
    );
  }
}
