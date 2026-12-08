import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../widgets/switch_role.dart';
import '../models/account.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/support.dart';
import '../utils/validators.dart';
import '../widgets/small_widgets.dart';
import 'privacy_screen.dart';
import 'password_screen.dart';

/// shortcut: typed by hand, keep in step with `version` in pubspec.yaml.
const appVersion = '1.0.0';

/// Settings, grouped by goal: account, preferences, notifications, privacy,
/// help, about, and a separate danger area. Opened with the gear icon.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<bool> _confirm(
    BuildContext context, {
    String? title,
    required String text,
    required String action,
    required Key actionKey,
  }) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: title == null ? null : Text(title),
        content: Text(text),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(dialogContext.t('cancel')),
          ),
          TextButton(
            key: actionKey,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(action, style: const TextStyle(color: AppTheme.danger)),
          ),
        ],
      ),
    );
    return ok == true;
  }

  Future<void> _signOut(BuildContext context) async {
    final state = AppScope.read(context);
    final navigator = Navigator.of(context);
    if (!await _confirm(
      context,
      text: context.t('sign_out_q'),
      action: context.t('sign_out'),
      actionKey: const Key('confirm-sign-out'),
    )) {
      return;
    }
    navigator.popUntil((route) => route.isFirst);
    await state.signOut();
  }

  Future<void> _deleteAccount(BuildContext context) async {
    final state = AppScope.read(context);
    final navigator = Navigator.of(context);
    if (!await _confirm(
      context,
      title: context.t('delete_account'),
      text: context.t('delete_account_q'),
      action: context.t('delete'),
      actionKey: const Key('confirm-delete-account'),
    )) {
      return;
    }
    // The deletion needs the password.
    await navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => PasswordScreen(
          phone: state.account!.phone,
          role: state.role!,
          deleting: true,
        ),
      ),
    );
  }

  void _showMyData(BuildContext context, AppState state) {
    final p = state.provider;
    final yes = context.t('yes');
    final no = context.t('no');
    final lines = [
      if (state.account!.fullName != null)
        context.t('data_name', {'n': state.account!.fullName!}),
      context.t('data_account', {'p': maskPhone(state.account!.phone)}),
      if (p.saved) ...[
        context.t('data_profile', {'v': yes}),
        context.t('data_photos', {
          'n': '${p.workPhotos.length + (p.hasPhoto ? 1 : 0)}',
        }),
        context.t('data_cin', {'v': p.cinPhoto == null ? no : yes}),
      ],
      '',
      context.t('data_note'),
    ];
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.t('my_data')),
        content: Text(lines.join('\n')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(dialogContext.t('ok')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final lang = state.lang;
    final phone = state.account?.phone;
    final isProvider = state.role == UserRole.provider;

    return Scaffold(
      appBar: AppBar(title: Text(context.t('settings_title'))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            // ---- account
            _Section(context.t('sec_account')),
            _Group([
              if (phone != null)
                ListTile(
                  leading: Icon(
                    Icons.phone_iphone_rounded,
                    color: context.navy,
                  ),
                  title: Text(context.t('your_number')),
                  subtitle: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(maskPhone(phone)),
                    ),
                  ),
                  trailing: const InfoChip(label: '✓', color: AppTheme.success),
                ),
              ListTile(
                key: const Key('switch-mode'),
                leading: Icon(Icons.swap_horiz_rounded, color: context.navy),
                title: Text(
                  context.t(
                    isProvider
                        ? 'switch_to_client'
                        : state.hasOtherAccount
                        ? 'switch_to_provider'
                        : 'become_provider',
                  ),
                ),
                subtitle: Text(
                  context.t(
                    !isProvider && !state.hasOtherAccount
                        ? 'become_provider_sub'
                        : 'switch_sub',
                  ),
                ),
                onTap: () async {
                  final nav = Navigator.of(context);
                  if (await switchRole(context)) {
                    nav.popUntil((route) => route.isFirst);
                  }
                },
              ),
            ]),

            // ---- preferences
            _Section(context.t('sec_prefs')),
            _Group([
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.t('app_language'),
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    SegmentedButton<AppLang>(
                      key: const Key('language-switch'),
                      showSelectedIcon: false,
                      segments: [
                        for (final l in AppLang.values)
                          ButtonSegment(value: l, label: Text(l.label)),
                      ],
                      selected: {lang},
                      onSelectionChanged: (s) => state.setLanguage(s.first),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.t('theme'),
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    SegmentedButton<ThemeMode>(
                      key: const Key('theme-switch'),
                      showSelectedIcon: false,
                      segments: [
                        ButtonSegment(
                          value: ThemeMode.system,
                          label: Text(context.t('theme_system')),
                        ),
                        ButtonSegment(
                          value: ThemeMode.light,
                          label: Text(context.t('theme_light')),
                        ),
                        ButtonSegment(
                          value: ThemeMode.dark,
                          label: Text(context.t('theme_dark')),
                        ),
                      ],
                      selected: {state.themeMode},
                      onSelectionChanged: (s) => state.setThemeMode(s.first),
                    ),
                  ],
                ),
              ),
              SwitchListTile(
                key: const Key('large-text'),
                secondary: Icon(
                  Icons.text_increase_rounded,
                  color: context.navy,
                ),
                title: Text(context.t('large_text')),
                subtitle: Text(context.t('large_text_sub')),
                value: state.largeText,
                onChanged: state.setLargeText,
              ),
              ListTile(
                key: const Key('default-governorate'),
                leading: Icon(Icons.location_on_outlined, color: context.navy),
                title: Text(context.t('default_gov')),
                subtitle: Text(governorateName(state.governorate, lang)),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () async {
                  final g = await showGovernorateSheet(
                    context,
                    selected: state.governorate,
                  );
                  if (g != null && g != allGovernorates) {
                    state.setGovernorate(g);
                  }
                },
              ),
            ]),

            // ---- notifications
            _Section(context.t('sec_notifs')),
            _Group([
              for (final (key, label) in const [
                ('reviews', 'notif_reviews'),
                ('calls', 'notif_calls'),
                ('tips', 'notif_tips'),
              ])
                SwitchListTile(
                  key: Key('notif-$key'),
                  title: Text(context.t(label)),
                  value: state.notifications[key] ?? false,
                  onChanged: (v) => state.setNotification(key, v),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: Text(
                  context.t('notif_note'),
                  style: TextStyle(fontSize: 12.5, color: AppTheme.muted),
                ),
              ),
            ]),

            // ---- privacy
            _Section(context.t('sec_privacy')),
            _Group([
              ListTile(
                key: const Key('privacy-policy'),
                leading: Icon(Icons.privacy_tip_outlined, color: context.navy),
                title: Text(context.t('privacy_policy')),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const PrivacyPolicyScreen(),
                  ),
                ),
              ),
              if (state.account != null)
                ListTile(
                  key: const Key('my-data'),
                  leading: Icon(Icons.folder_open_rounded, color: context.navy),
                  title: Text(context.t('my_data')),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showMyData(context, state),
                ),
            ]),

            // ---- help
            _Section(context.t('sec_help')),
            _Group([
              ListTile(
                key: const Key('faq'),
                leading: Icon(Icons.help_outline_rounded, color: context.navy),
                title: Text(context.t('faq_title')),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const FaqScreen()),
                ),
              ),
              ListTile(
                key: const Key('support-call'),
                leading: Icon(Icons.support_agent_rounded, color: context.navy),
                title: Text(context.t('support_call')),
                subtitle: Text(formatPhone(supportPhone)),
                onTap: () => state.launcher.call(supportPhone),
              ),
              ListTile(
                key: const Key('support-whatsapp'),
                leading: Icon(Icons.chat_outlined, color: context.navy),
                title: Text(context.t('support_whatsapp')),
                subtitle: Text(context.t('support_forgot')),
                onTap: () => state.launcher.whatsapp(
                  supportPhone,
                  context.t('support_message', {
                    'phone': state.account?.phone ?? '',
                  }),
                ),
              ),
              ListTile(
                key: const Key('support-email'),
                leading: Icon(Icons.mail_outline_rounded, color: context.navy),
                title: Text(context.t('support_email')),
                subtitle: Text(supportEmail),
                onTap: () => state.launcher.openLink('mailto:$supportEmail'),
              ),
            ]),

            // ---- about
            _Section(context.t('sec_about')),
            _Group([
              ListTile(
                leading: Icon(Icons.info_outline_rounded, color: context.navy),
                title: Text(context.t('app_name')),
                subtitle: Text(context.t('about_version', {'v': appVersion})),
              ),
              ListTile(
                key: const Key('share-app'),
                leading: Icon(Icons.ios_share_rounded, color: context.navy),
                title: Text(context.t('share_app')),
                onTap: () => state.launcher.share(context.t('share_text')),
              ),
            ]),

            // ---- danger zone
            if (state.account != null) ...[
              const SizedBox(height: 24),
              OutlinedButton.icon(
                key: const Key('sign-out'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  foregroundColor: AppTheme.danger,
                  side: const BorderSide(color: AppTheme.danger),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () => _signOut(context),
                icon: const Icon(Icons.logout_rounded),
                label: Text(
                  context.t('sign_out'),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: TextButton(
                  key: const Key('delete-account'),
                  onPressed: () => _deleteAccount(context),
                  child: Text(
                    context.t('delete_account'),
                    style: const TextStyle(color: AppTheme.danger),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
    child: Text(
      title,
      style: const TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w800,
        color: AppTheme.orange,
      ),
    ),
  );
}

class _Group extends StatelessWidget {
  const _Group(this.children);

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const Divider(height: 1),
          children[i],
        ],
      ],
    ),
  );
}

/// Questions people ask most. Static text: it needs no backend.
class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.t('faq_title'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (var i = 1; i <= 5; i++)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ExpansionTile(
                key: Key('faq-$i'),
                shape: const Border(),
                title: Text(
                  context.t('faq_q$i'),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                expandedCrossAxisAlignment: CrossAxisAlignment.start,
                children: [Text(context.t('faq_a$i'))],
              ),
            ),
        ],
      ),
    );
  }
}

void openSettings(BuildContext context) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const SettingsScreen()));

/// The gear icon of the app bars.
class SettingsButton extends StatelessWidget {
  const SettingsButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    key: const Key('open-settings'),
    tooltip: context.t('settings_title'),
    icon: const Icon(Icons.settings_outlined),
    onPressed: () => openSettings(context),
  );
}
