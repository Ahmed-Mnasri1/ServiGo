import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'l10n/strings.dart';
import 'models/account.dart';
import 'screens/client_shell.dart';
import 'screens/language_screen.dart';
import 'screens/provider_profile_form.dart';
import 'screens/provider_shell.dart';
import 'screens/welcome_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

/// Root widget of ServiGo: theme, language, shared state and first screen.
///
/// The screens follow the prototype of week 3:
/// 1 Langue -> 2 Créer un compte / Se connecter -> 3 Code SMS -> 4 Accueil (client) or
/// 10 Profil pro -> 11 Tableau de bord (provider).
class ServiGoApp extends StatefulWidget {
  /// [state] can be given in tests (for example with a faster fake API).
  const ServiGoApp({super.key, this.state});

  final AppState? state;

  @override
  State<ServiGoApp> createState() => _ServiGoAppState();
}

class _ServiGoAppState extends State<ServiGoApp> {
  late final AppState _state = widget.state ?? AppState();

  @override
  void dispose() {
    if (widget.state == null) _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: _state,
      child: ListenableBuilder(
        listenable: _state,
        builder: (context, _) => MaterialApp(
          title: 'ServiGo',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _state.themeMode,
          // "Texte plus grand" scales the device's own text size.
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: _state.largeText
                  ? TextScaler.linear(
                      MediaQuery.textScalerOf(context).scale(1) * 1.2,
                    )
                  : null,
            ),
            child: child!,
          ),
          // The language of the user decides the texts AND the direction
          // (Arabic is read from right to left).
          locale: Locale(_state.lang.code),
          supportedLocales: [for (final l in AppLang.values) Locale(l.code)],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: const _Gate(),
        ),
      ),
    );
  }
}

/// Chooses the screen from what we know about the user.
class _Gate extends StatelessWidget {
  const _Gate();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final role = state.role;
    if (role == null) {
      return state.languageChosen
          ? const WelcomeScreen()
          : const LanguageScreen();
    }
    if (role == UserRole.provider) {
      // The policy is accepted on the last page of the form.
      return state.provider.saved
          ? const ProviderShell()
          : const ProviderProfileFormScreen();
    }
    return const ClientShell();
  }
}
