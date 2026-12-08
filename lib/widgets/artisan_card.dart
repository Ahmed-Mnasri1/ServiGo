import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../models/artisan.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/calendar.dart';
import '../utils/open_now.dart';
import 'artisan_avatar.dart';
import 'small_widgets.dart';

/// One line of the lists: portrait, name, note, distance and badges.
/// An unavailable artisan is shown greyed.
class ArtisanCard extends StatelessWidget {
  const ArtisanCard({super.key, required this.artisan, required this.onTap});

  final Artisan artisan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final lang = state.lang;
    final reviews = state.reviewCountOf(artisan);
    final rating = state.ratingOf(artisan);
    final available = artisan.available;
    final openNow = isOpenAt(artisan, state.now());
    final freeToday = isFreeToday(artisan, state.now());
    final details = reviews == 0
        ? context.t('no_reviews_yet')
        : context.t('reviews_n', {'n': '$reviews'});
    final info =
        '$details · ${context.t('km', {'n': Strings.number(lang, artisan.distanceKm)})}'
        '${artisan.experienceYears > 0 ? ' · ${context.t('years_exp', {'n': '${artisan.experienceYears}'})}' : ''}';

    return Opacity(
      opacity: available ? 1 : 0.55,
      child: Card(
        child: InkWell(
          key: Key('artisan-${artisan.id}'),
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                ArtisanAvatar(artisan: artisan, size: 54),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              artisan.displayName(lang),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: context.navy,
                              ),
                            ),
                          ),
                          if (artisan.isNew)
                            InfoChip(
                              label: context.t('new_badge'),
                              color: const Color(0xFFB45309),
                              background: const Color(0xFFFFEDD5),
                            )
                          else
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  size: 17,
                                  color: AppTheme.amber,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  rating.toStringAsFixed(1),
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: context.navy,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        info,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12.5, color: AppTheme.muted),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          if (artisan.phoneVerified)
                            InfoChip(
                              label: context.t('verified'),
                              icon: Icons.verified_user_outlined,
                              color: context.navy,
                            ),
                          InfoChip(
                            label: context.t(
                              available
                                  ? (openNow
                                        ? 'open_now'
                                        : freeToday
                                        ? 'free_today'
                                        : 'available')
                                  : 'unavailable',
                            ),
                            dot: true,
                            color: available
                                ? AppTheme.success
                                : Colors.blueGrey,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
