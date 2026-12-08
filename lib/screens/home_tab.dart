import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../models/artisan.dart';
import '../models/service_category.dart';
import '../services/artisan_api.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/artisan_card.dart';
import '../widgets/category_tile.dart';
import '../widgets/small_widgets.dart';
import 'artisan_profile_screen.dart';
import 'results_screen.dart';

/// Screen "4 · Accueil" (client): place, six trades, best rated.
/// Searching is in the middle tab.
class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  bool _refreshing = false;

  /// Reloads the providers from the database (new approvals, suspensions).
  Future<void> _refresh() async {
    final state = AppScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.t('refresh_failed');
    setState(() => _refreshing = true);
    await state.refreshCloud();
    if (!mounted) return;
    setState(() => _refreshing = false);
    if (state.cloudFailed) {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    }
  }

  void _open(Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  Future<void> _pickGovernorate() async {
    final state = AppScope.read(context);
    final g = await showGovernorateSheet(context, selected: state.governorate);
    if (g != null && g != allGovernorates) state.setGovernorate(g);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final lang = state.lang;
    List<Artisan> best(String? governorate) => filterArtisans(
      state.allArtisans,
      governorate: governorate,
      sort: ArtisanSort.rating,
    ).where((a) => a.available).take(3).toList();
    // Nobody in the chosen governorate yet: show the best of the country.
    final near = best(state.governorate);
    final top = near.isEmpty ? best(null) : near;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Row(
            children: [
              const AppLogo(height: 40),
              const Spacer(),
              _refreshing
                  ? const Padding(
                      padding: EdgeInsets.all(8),
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      ),
                    )
                  : IconButton(
                      key: const Key('refresh-list'),
                      tooltip: context.t('refresh'),
                      visualDensity: VisualDensity.compact,
                      onPressed: _refresh,
                      icon: const Icon(Icons.refresh_rounded),
                    ),
              PlaceChip(
                key: const Key('place-chip'),
                label: governorateName(state.governorate, lang),
                onTap: _pickGovernorate,
              ),
              const SizedBox(width: 8),
              LanguageToggle(onTap: () => state.setLanguage(lang.other)),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            context.t('hello'),
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(fontSize: 24, height: 1.2),
          ),
          const SizedBox(height: 20),
          Text(
            context.t('trades'),
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: context.navy,
            ),
          ),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.05,
            children: [
              for (final c in ServiceCategory.all)
                CategoryTile(
                  category: c,
                  onTap: () => _open(ResultsScreen(categoryId: c.id)),
                ),
            ],
          ),
          if (state.favoriteArtisans.isNotEmpty) ...[
            const SizedBox(height: 22),
            Text(
              context.t('favorites'),
              key: const Key('favorites-title'),
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: context.navy,
              ),
            ),
            const SizedBox(height: 10),
            for (final a in state.favoriteArtisans) ...[
              ArtisanCard(
                artisan: a,
                onTap: () => _open(ArtisanProfileScreen(artisanId: a.id)),
              ),
              const SizedBox(height: 10),
            ],
          ],
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: Text(
                  context.t('top_rated'),
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: context.navy,
                  ),
                ),
              ),
              TextButton(
                key: const Key('see-all'),
                onPressed: () =>
                    _open(const ResultsScreen(initialSort: ArtisanSort.rating)),
                child: Text(context.t('see_all')),
              ),
            ],
          ),
          for (final a in top) ...[
            ArtisanCard(
              artisan: a,
              onTap: () => _open(ArtisanProfileScreen(artisanId: a.id)),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}
