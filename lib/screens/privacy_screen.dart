import 'package:flutter/material.dart';

import '../l10n/strings.dart';

/// The privacy policy (read only). It is accepted with a tick box: at sign
/// up for a client, on the last page of the profile form for a provider.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.t('privacy_policy'))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Text(
            context.t('privacy_body'),
            key: const Key('privacy-body'),
            style: const TextStyle(fontSize: 14.5, height: 1.45),
          ),
        ),
      ),
    );
  }
}
