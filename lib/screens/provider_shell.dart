import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../widgets/switch_role.dart';
import '../models/review.dart';
import '../models/service_category.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/artisan_avatar.dart';
import '../widgets/identity_status.dart';
import '../widgets/small_widgets.dart';
import 'artisan_profile_screen.dart';
import 'profile_tab.dart';
import 'provider_calendar_tab.dart';
import 'settings_screen.dart' show SettingsButton;

Future<void> _addPhotos(AppState state) async =>
    state.addWorkPhotos(await state.photos.pickMany());

/// The provider app: dashboard, photos, opinions and profile.
class ProviderShell extends StatefulWidget {
  const ProviderShell({super.key});

  @override
  State<ProviderShell> createState() => _ProviderShellState();
}

class _ProviderShellState extends State<ProviderShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    // The decision of the admin and the contacts may have changed.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) AppScope.read(context).refreshCloud();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          _Dashboard(onManagePhotos: () => setState(() => _index = 1)),
          const _PhotosTab(),
          const _ReviewsTab(),
          const ProviderCalendarTab(),
          const ProfileTab(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(
            key: const Key('pro-nav-home'),
            icon: const Icon(Icons.bar_chart_rounded),
            label: context.t('nav_home'),
          ),
          NavigationDestination(
            key: const Key('pro-nav-photos'),
            icon: const Icon(Icons.photo_library_outlined),
            label: context.t('nav_photos'),
          ),
          NavigationDestination(
            key: const Key('pro-nav-reviews'),
            icon: const Icon(Icons.star_outline_rounded),
            label: context.t('nav_reviews'),
          ),
          NavigationDestination(
            key: const Key('pro-nav-calendar'),
            icon: const Icon(Icons.calendar_month_outlined),
            label: context.t('nav_calendar'),
          ),
          NavigationDestination(
            key: const Key('pro-nav-profile'),
            icon: const Icon(Icons.person_outline_rounded),
            label: context.t('nav_profile'),
          ),
        ],
      ),
    );
  }
}

/// Screen "11 · Tableau de bord": everything the provider needs in one place.
class _Dashboard extends StatelessWidget {
  const _Dashboard({required this.onManagePhotos});

  final VoidCallback onManagePhotos;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final lang = state.lang;
    final p = state.provider;
    final me = state.myArtisan;
    if (me == null) return const SizedBox.shrink();
    final category = ServiceCategory.byId(me.categoryId);
    final reviews = state.reviewsFor(me);
    final note = state.reviewCountOf(me) == 0
        ? '—'
        : state.ratingOf(me).toStringAsFixed(1);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Row(
            children: [
              Image.asset(
                'assets/images/logo_clear.png',
                height: 40,
                semanticLabel: 'ServiGo',
              ),
              // Takes what is left; the chip shrinks instead of overflowing.
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: InfoChip(
                    label: context.t('verified'),
                    icon: Icons.verified_user_outlined,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              LanguageToggle(onTap: () => state.setLanguage(lang.other)),
              const SettingsButton(),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              ArtisanAvatar(artisan: me, size: 52),
              const SizedBox(width: 12),
              Expanded(
                child: InkWell(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ArtisanProfileScreen(artisanId: me.id),
                    ),
                  ),
                  child: Text(
                    context.t('hello_name', {'name': p.name}),
                    key: const Key('hello-name'),
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      color: context.navy,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          IdentityStatus(status: p.verification),
          const SizedBox(height: 16),
          // The big switch: clients see at once if the provider can come.
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: p.available
                  ? AppTheme.success.withValues(alpha: 0.1)
                  : Colors.blueGrey.shade50,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: p.available
                    ? AppTheme.success
                    : Colors.blueGrey.shade200,
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.t('i_available'),
                        style: TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                          color: context.navy,
                        ),
                      ),
                      Text(
                        context.t(
                          p.available ? 'available_sub' : 'unavailable_sub',
                        ),
                        style: TextStyle(fontSize: 12.5, color: AppTheme.muted),
                      ),
                    ],
                  ),
                ),
                Switch(
                  key: const Key('availability-switch'),
                  value: p.available,
                  activeThumbColor: Colors.white,
                  activeTrackColor: AppTheme.success,
                  onChanged: state.setAvailable,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            context.t('this_week'),
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: context.navy,
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(
                children: [
                  _Stat(
                    value: '${state.weekContacts}',
                    label: context.t('calls'),
                    valueKey: const Key('stat-contacts'),
                  ),
                  _Stat(
                    value: note,
                    label: context.t('stat_note_l'),
                    star: true,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Text(
                  context.t('my_work'),
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: context.navy,
                  ),
                ),
              ),
              TextButton(
                key: const Key('manage-photos'),
                onPressed: onManagePhotos,
                child: Text(context.t('manage')),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: InkWell(
                    key: const Key('add-photo'),
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => _addPhotos(state),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.blueGrey.shade200),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_rounded, color: context.navy),
                          Text(
                            context.t('add'),
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              for (var i = 0; i < 2; i++) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: i < p.gallery
                        ? WorkPhoto(
                            index: i,
                            icon: category.icon,
                            path: p.workPhotos[i],
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Text(
                  context.t('last_reviews'),
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: context.navy,
                  ),
                ),
              ),
              Text(
                context.t('reviews_n', {'n': '${reviews.length}'}),
                style: TextStyle(fontSize: 13, color: AppTheme.muted),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (reviews.isEmpty)
            Text(
              context.t('no_reviews_list'),
              style: TextStyle(color: AppTheme.muted),
            )
          else
            _ReviewTile(review: reviews.first),
          const SizedBox(height: 20),
          // The same number is also a client: one tap to go there.
          OutlinedButton.icon(
            key: const Key('dash-switch-client'),
            onPressed: () => switchRole(context),
            icon: const Icon(Icons.swap_horiz_rounded),
            label: Text(context.t('switch_to_client')),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.value,
    required this.label,
    this.star = false,
    this.valueKey,
  });

  final String value;
  final String label;
  final bool star;
  final Key? valueKey;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                value,
                key: valueKey,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: context.navy,
                ),
              ),
              if (star)
                const Icon(Icons.star_rounded, size: 18, color: AppTheme.amber),
            ],
          ),
          Text(label, style: TextStyle(fontSize: 12, color: AppTheme.muted)),
        ],
      ),
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.review});

  final Review review;

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    final text = lang.isArabic ? review.textAr : review.textFr;
    final author = lang.isArabic ? review.authorAr : review.authorFr;
    final stars = review.stars;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    author,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: context.navy,
                    ),
                  ),
                ),
                for (var i = 0; i < 5; i++)
                  Icon(
                    i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
                    size: 16,
                    color: AppTheme.amber,
                  ),
              ],
            ),
            if (text.isNotEmpty) Text(text),
          ],
        ),
      ),
    );
  }
}

class _PhotosTab extends StatelessWidget {
  const _PhotosTab();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = state.provider;
    final category = ServiceCategory.byId(p.categoryId ?? 'plomberie');
    return Scaffold(
      appBar: AppBar(title: Text(context.t('photos_title'))),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add-photo-fab'),
        backgroundColor: AppTheme.orange,
        foregroundColor: Colors.white,
        onPressed: () => _addPhotos(state),
        icon: const Icon(Icons.add_a_photo_outlined),
        label: Text(context.t('add')),
      ),
      body: p.gallery == 0
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  context.t('photos_empty'),
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15, color: AppTheme.muted),
                ),
              ),
            )
          : GridView.count(
              padding: const EdgeInsets.all(16),
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              children: [
                for (var i = 0; i < p.gallery; i++)
                  WorkPhoto(
                    index: i,
                    icon: category.icon,
                    path: p.workPhotos[i],
                    onRemove: () => state.removeWorkPhoto(i),
                  ),
              ],
            ),
    );
  }
}

class _ReviewsTab extends StatelessWidget {
  const _ReviewsTab();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final me = state.myArtisan;
    final List<Review> reviews = me == null ? [] : state.reviewsFor(me);
    return Scaffold(
      appBar: AppBar(title: Text(context.t('my_reviews'))),
      body: reviews.isEmpty
          ? Center(
              child: Text(
                context.t('no_reviews_list'),
                style: TextStyle(color: AppTheme.muted),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: reviews.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (_, i) => _ReviewTile(review: reviews[i]),
            ),
    );
  }
}
