import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../widgets/switch_role.dart';
import '../models/account.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/artisan_avatar.dart';
import '../widgets/identity_status.dart';
import '../widgets/small_widgets.dart';
import 'artisan_profile_screen.dart';
import 'provider_profile_form.dart';
import 'settings_screen.dart';

/// The "Profil" tab of the client: who is signed in, the mode, and a gear
/// icon that opens the settings.
class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final phone = state.account?.phone;
    final isProvider = state.role == UserRole.provider;
    final me = isProvider ? state.myArtisan : null;
    return Scaffold(
      appBar: AppBar(
        title: Text(context.t('nav_profile')),
        actions: const [SettingsButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  if (me == null)
                    const CircleAvatar(
                      radius: 28,
                      backgroundColor: AppTheme.orange,
                      child: Icon(Icons.person_rounded, color: Colors.white),
                    )
                  else
                    ArtisanAvatar(artisan: me, size: 56),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (me != null)
                          Text(
                            me.name,
                            key: const Key('profile-name'),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        if (me == null && state.account?.fullName != null)
                          Text(
                            state.account!.fullName!,
                            key: const Key('client-name'),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        if (phone != null)
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              maskPhone(phone),
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        const SizedBox(height: 4),
                        InfoChip(
                          label: context.t(
                            isProvider ? 'mode_provider' : 'mode_client',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // A provider sees how complete the public profile is, and can look
          // at it the way the clients do or edit it.
          if (me != null) ...[
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IdentityStatus(status: state.provider.verification),
                    const SizedBox(height: 14),
                    Text(
                      context.t('profile_pct', {
                        'p': '${state.provider.percent}',
                      }),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(
                      value: state.provider.percent / 100,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  ListTile(
                    key: const Key('view-public'),
                    leading: Icon(
                      Icons.visibility_outlined,
                      color: context.navy,
                    ),
                    title: Text(context.t('view_public')),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ArtisanProfileScreen(artisanId: me.id),
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    key: const Key('edit-profile'),
                    leading: Icon(Icons.edit_outlined, color: context.navy),
                    title: Text(context.t('edit_info')),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ProviderProfileFormScreen(
                          embedded: true,
                          // After saving, back to the Profil page.
                          onSaved: () => Navigator.of(context).pop(),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              key: const Key('profile-switch-mode'),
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
              onTap: () => switchRole(context),
            ),
          ),
        ],
      ),
    );
  }
}
