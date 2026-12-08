import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../state/app_state.dart';
import '../widgets/small_widgets.dart';
import 'signup_screen.dart';

/// Screen after the language: create an account or sign in.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  void _open(BuildContext context, {required bool create}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => SignupScreen(create: create)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: state.showLanguageScreen),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: Center(
              child: LanguageToggle(
                onTap: () => state.setLanguage(state.lang.other),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.t('welcome_title'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 28),
              FilledButton(
                key: const Key('create-account'),
                onPressed: () => _open(context, create: true),
                child: Text(context.t('create_account')),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                key: const Key('sign-in'),
                onPressed: () => _open(context, create: false),
                child: Text(context.t('sign_in')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
