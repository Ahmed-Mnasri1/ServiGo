import '../models/shop_place.dart';

import 'package:flutter/material.dart';

import '../data/pro_options.dart';
import '../l10n/strings.dart';
import '../models/artisan.dart';
import '../models/review.dart';
import '../models/service_category.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/hours_grid.dart';
import '../widgets/month_calendar.dart';
import '../widgets/problem_sheet.dart';
import '../widgets/artisan_avatar.dart';
import '../widgets/small_widgets.dart';
import 'report_screen.dart';
import 'review_screen.dart';

/// Screen "6 · Profil du prestataire": badges, note, work photos, opinions,
/// and the Call / WhatsApp buttons fixed at the bottom.
class ArtisanProfileScreen extends StatefulWidget {
  const ArtisanProfileScreen({super.key, required this.artisanId});

  final String artisanId;

  @override
  State<ArtisanProfileScreen> createState() => _ArtisanProfileScreenState();
}

class _ArtisanProfileScreenState extends State<ArtisanProfileScreen>
    with WidgetsBindingObserver {
  /// The client left the app to call: when he comes back, we ask for a review.
  bool _askAfterReturn = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final state = AppScope.read(context);
      state.refreshArtisan(widget.artisanId);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState lifecycle) {
    if (lifecycle == AppLifecycleState.resumed && _askAfterReturn) {
      _askAfterReturn = false;
      _askForReview();
    }
  }

  Future<void> _contact(Artisan a, ContactKind kind) async {
    final state = AppScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    final failedText = context.t('open_failed');
    var message = context.t('wa_message');
    if (kind == ContactKind.whatsapp) {
      // The client may say what is wrong first (everything is optional).
      final described = await showProblemSheet(context, a);
      if (described == null || !mounted) return;
      message = described;
    }
    final ok = await state.contact(a, kind, message);
    if (!mounted) return;
    if (ok) {
      _askAfterReturn = true; // asked when the app is back in front
    } else {
      messenger.showSnackBar(SnackBar(content: Text(failedText)));
      _askForReview();
    }
  }

  Future<void> _askForReview() async {
    final state = AppScope.read(context);
    final a = state.artisanById(widget.artisanId);
    if (a == null || !mounted || state.hasReviewed(a.id)) return;
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.t('after_contact_title')),
        content: Text(
          dialogContext.t('after_contact_body', {
            'name': a.displayName(dialogContext.lang),
          }),
        ),
        actions: [
          TextButton(
            key: const Key('review-later'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(dialogContext.t('later')),
          ),
          TextButton(
            key: const Key('review-now'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(dialogContext.t('leave_review')),
          ),
        ],
      ),
    );
    if (yes == true && mounted) _openReview(a);
  }

  void _openReview(Artisan a) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => ReviewScreen(artisanId: a.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final lang = state.lang;
    final a = state.artisanById(widget.artisanId);
    if (a == null) return const Scaffold(body: SizedBox.shrink());
    final category = ServiceCategory.byId(a.categoryId);
    final reviews = state.reviewsFor(a);
    final reviewCount = state.reviewCountOf(a);
    final rating = state.ratingOf(a);
    final contacted = state.lastContact(a.id) != null;
    final canReview = contacted && !state.hasReviewed(a.id);

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _Header(artisan: a, category: category),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        a.displayName(lang),
                        key: const Key('profile-name'),
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(fontSize: 24),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        // a set: "Ben Arous" is not written twice
                        {
                          category.job(lang),
                          if (a.city != null)
                            cityName(a.governorate, a.city!, lang),
                          governorateName(a.governorate, lang),
                          if (a.experienceYears > 0)
                            context.t('years_full', {
                              'n': '${a.experienceYears}',
                            }),
                        }.join(' · '),
                        style: TextStyle(fontSize: 13.5, color: AppTheme.muted),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          if (a.phoneVerified)
                            InfoChip(
                              label: context.t('number_verified'),
                              icon: Icons.verified_user_outlined,
                            ),
                          if (a.profileComplete)
                            InfoChip(
                              label: context.t('profile_complete'),
                              icon: Icons.star_rounded,
                              color: const Color(0xFFB45309),
                              background: const Color(0xFFFFEDD5),
                            ),
                          InfoChip(
                            label: context.t(
                              a.available ? 'available' : 'unavailable',
                            ),
                            dot: true,
                            color: a.available
                                ? AppTheme.success
                                : Colors.blueGrey,
                          ),
                        ],
                      ),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton.icon(
                          key: const Key('badges-info'),
                          onPressed: () => _showBadgesInfo(context),
                          icon: const Icon(
                            Icons.info_outline_rounded,
                            size: 18,
                          ),
                          label: Text(context.t('badges_info')),
                        ),
                      ),
                      const SizedBox(height: 8),
                      _Stats(
                        rating: reviewCount == 0
                            ? '—'
                            : rating.toStringAsFixed(1),
                        reviews: '$reviewCount',
                        distance: Strings.number(lang, a.distanceKm),
                      ),
                      _Details(artisan: a),
                      _Availability(artisan: a),
                      if (a.galleryCount > 0) ...[
                        const SizedBox(height: 20),
                        _SectionTitle(title: context.t('realisations')),
                        const SizedBox(height: 10),
                        Row(
                          spacing: 8,
                          children: [
                            for (var i = 0; i < 3; i++)
                              Expanded(
                                child: AspectRatio(
                                  aspectRatio: 1,
                                  child: i < a.galleryCount
                                      ? WorkPhoto(
                                          index: a.id.hashCode + i,
                                          icon: category.icon,
                                        )
                                      : const SizedBox.shrink(),
                                ),
                              ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 20),
                      _SectionTitle(
                        title: context.t('reviews'),
                        trailing: reviewCount == 0
                            ? null
                            : context.t('reviews_n', {'n': '$reviewCount'}),
                      ),
                      const SizedBox(height: 10),
                      if (reviews.isEmpty)
                        Text(
                          context.t('no_reviews_list'),
                          style: TextStyle(color: AppTheme.muted),
                        ),
                      for (final r in reviews) ...[
                        _ReviewCard(review: r),
                        const SizedBox(height: 8),
                      ],
                      if (canReview)
                        TextButton.icon(
                          key: const Key('leave-review'),
                          onPressed: () => _openReview(a),
                          icon: const Icon(Icons.rate_review_outlined),
                          label: Text(context.t('leave_review')),
                        ),
                      const SizedBox(height: 4),
                      TextButton.icon(
                        key: const Key('report-link'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppTheme.danger,
                          padding: EdgeInsets.zero,
                        ),
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ReportScreen(artisanId: a.id),
                          ),
                        ),
                        icon: const Icon(Icons.outlined_flag_rounded, size: 18),
                        label: Text(context.t('report_link')),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Call and WhatsApp stay fixed at the bottom of the profile.
          Material(
            elevation: 12,
            color: context.card,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        key: const Key('call'),
                        onPressed: () => _contact(a, ContactKind.call),
                        icon: const Icon(Icons.call_rounded),
                        label: Text(context.t('call')),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        key: const Key('whatsapp'),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF1F7A3D),
                        ),
                        onPressed: () => _contact(a, ContactKind.whatsapp),
                        icon: const Icon(Icons.chat_rounded),
                        label: Text(context.t('whatsapp')),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Services, area, hours and price given by the provider.
class _Details extends StatelessWidget {
  const _Details({required this.artisan});

  final Artisan artisan;

  @override
  Widget build(BuildContext context) {
    final a = artisan;
    final lang = context.lang;
    final days = [...a.days]..sort();
    final hours = [
      if (days.isNotEmpty) days.map((d) => dayName(d, lang)).join(', '),
      if (a.slots.isNotEmpty)
        a.slots.map((s) => context.t('slot_$s')).join(', '),
    ].join(' · ');
    final lines = <(IconData, String)>[
      if (a.areas.isNotEmpty)
        (
          Icons.directions_car_outlined,
          context.t('travels_to', {
            'n': a.areas
                .map((c) => cityName(a.governorate, c, lang))
                .join(', '),
          }),
        ),
      if (hours.isNotEmpty) (Icons.schedule_rounded, hours),
      if (a.priceFrom > 0)
        (
          Icons.payments_outlined,
          context.t('price_value', {'n': '${a.priceFrom}'}),
        ),
      if (a.hasCertificate)
        (Icons.school_outlined, context.t('certificate_badge')),
    ];
    if (lines.isEmpty &&
        a.shops.isEmpty &&
        a.services.isEmpty &&
        a.description.isEmpty &&
        !a.emergency) {
      return const SizedBox.shrink();
    }
    return Column(
      key: const Key('profile-details'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        _SectionTitle(title: context.t('details')),
        const SizedBox(height: 10),
        if (a.description.isNotEmpty) ...[
          Text(a.description, style: const TextStyle(height: 1.4)),
          const SizedBox(height: 10),
        ],
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final s in a.services)
              InfoChip(label: serviceName(a.categoryId, s, lang)),
            if (a.emergency)
              InfoChip(
                label: context.t('emergency_badge'),
                icon: Icons.bolt_rounded,
                color: AppTheme.danger,
              ),
          ],
        ),
        for (final (icon, text) in lines)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 18, color: context.navy),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(text, style: const TextStyle(fontSize: 13.5)),
                ),
              ],
            ),
          ),
        for (final (i, shop) in a.shops.indexed)
          _ShopRow(artisan: a, shop: shop, index: i),
      ],
    );
  }
}

/// What each badge really checks (and what is not checked yet).
void _showBadgesInfo(BuildContext context) => showDialog<void>(
  context: context,
  builder: (dialogContext) => AlertDialog(
    title: Text(dialogContext.t('badges_title')),
    content: SingleChildScrollView(child: Text(dialogContext.t('badges_body'))),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(dialogContext).pop(),
        child: Text(dialogContext.t('ok')),
      ),
    ],
  ),
);

/// One workshop: the written address, or a tappable "see on Google Maps" when
/// the provider only gave a link.
class _ShopRow extends StatelessWidget {
  const _ShopRow({
    required this.artisan,
    required this.shop,
    required this.index,
  });

  final Artisan artisan;
  final ShopPlace shop;
  final int index;

  @override
  Widget build(BuildContext context) {
    final launcher = AppScope.read(context).launcher;
    final query = shop.mapsQuery(artisan.city, artisan.governorate);
    final hasLink = shop.link.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.storefront_outlined, size: 18, color: context.navy),
              const SizedBox(width: 10),
              Expanded(
                child: shop.isLinkOnly
                    ? InkWell(
                        key: Key('shop-link-$index'),
                        onTap: () => launcher.openLink(shop.link),
                        child: Text(
                          context.t('see_on_maps'),
                          style: TextStyle(
                            fontSize: 13.5,
                            color: context.navy,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      )
                    : Text(
                        context.t('workshop', {'n': shop.text}),
                        style: const TextStyle(fontSize: 13.5),
                      ),
              ),
            ],
          ),
          Wrap(
            spacing: 4,
            children: [
              TextButton.icon(
                key: Key('open-maps-$index'),
                onPressed: () => hasLink
                    ? launcher.openLink(shop.link)
                    : launcher.maps(query),
                icon: const Icon(Icons.map_outlined),
                label: Text(context.t('open_maps')),
              ),
              TextButton.icon(
                key: Key('directions-$index'),
                onPressed: () => hasLink
                    ? launcher.openLink(shop.link)
                    : launcher.directions(query),
                icon: const Icon(Icons.directions_rounded),
                label: Text(context.t('directions')),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.artisan, required this.category});

  final Artisan artisan;
  final ServiceCategory category;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 190,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            height: 150,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF0B2A66), Color(0xFF2F5FB3)],
              ),
            ),
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(end: 24, top: 20),
                child: Icon(
                  category.icon,
                  size: 96,
                  color: Colors.white.withValues(alpha: 0.18),
                ),
              ),
            ),
          ),
          PositionedDirectional(
            top: MediaQuery.of(context).padding.top + 6,
            start: 8,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: BackButton(key: const Key('profile-back')),
            ),
          ),
          PositionedDirectional(
            top: MediaQuery.of(context).padding.top + 6,
            end: 8,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                key: const Key('favorite'),
                tooltip: context.t(
                  AppScope.of(context).isFavorite(artisan.id)
                      ? 'favorite_remove'
                      : 'favorite_add',
                ),
                onPressed: () =>
                    AppScope.read(context).toggleFavorite(artisan.id),
                icon: Icon(
                  AppScope.of(context).isFavorite(artisan.id)
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: AppTheme.danger,
                ),
              ),
            ),
          ),
          PositionedDirectional(
            start: 20,
            top: 100,
            child: ArtisanAvatar(
              artisan: artisan,
              size: 84,
              ringColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats({
    required this.rating,
    required this.reviews,
    required this.distance,
  });

  final String rating;
  final String reviews;
  final String distance;

  @override
  Widget build(BuildContext context) {
    Widget cell(Widget value, String label) => Expanded(
      child: Column(
        children: [
          value,
          const SizedBox(height: 2),
          Text(label, style: TextStyle(fontSize: 12, color: AppTheme.muted)),
        ],
      ),
    );
    final valueStyle = TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w800,
      color: context.navy,
    );
    final divider = Container(
      width: 1,
      height: 34,
      color: Colors.blueGrey.shade100,
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            cell(
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(rating, style: valueStyle),
                  const SizedBox(width: 3),
                  const Icon(
                    Icons.star_rounded,
                    color: AppTheme.amber,
                    size: 20,
                  ),
                ],
              ),
              context.t('stat_note'),
            ),
            divider,
            cell(Text(reviews, style: valueStyle), context.t('stat_reviews')),
            divider,
            cell(
              Text(context.t('km', {'n': distance}), style: valueStyle),
              context.t('stat_distance'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: context.navy,
            ),
          ),
        ),
        if (trailing != null)
          Text(
            trailing!,
            style: TextStyle(fontSize: 13, color: AppTheme.muted),
          ),
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});

  final Review review;

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    final text = lang.isArabic ? review.textAr : review.textFr;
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
                    lang.isArabic ? review.authorAr : review.authorFr,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: context.navy,
                    ),
                  ),
                ),
                for (var i = 0; i < 5; i++)
                  Icon(
                    i < review.stars
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    size: 16,
                    color: AppTheme.amber,
                  ),
              ],
            ),
            if (text.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(text, style: const TextStyle(fontSize: 13.5, height: 1.4)),
            ],
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                if (review.verifiedContact)
                  InfoChip(
                    label: context.t('contact_verified'),
                    icon: Icons.check_rounded,
                    color: AppTheme.success,
                  ),
                for (final t in review.tags)
                  InfoChip(label: context.t('tag_$t')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The calendar of the provider, read only: the hours already taken. The
/// client calls to agree on a time; the provider ticks it on his side.
class _Availability extends StatefulWidget {
  const _Availability({required this.artisan});

  final Artisan artisan;

  @override
  State<_Availability> createState() => _AvailabilityState();
}

class _AvailabilityState extends State<_Availability> {
  DateTime? _day;

  @override
  Widget build(BuildContext context) {
    final busy = widget.artisan.busy;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        _SectionTitle(title: context.t('avail_title')),
        const SizedBox(height: 6),
        Text(
          context.t('avail_hint'),
          style: TextStyle(fontSize: 13, color: AppTheme.muted),
        ),
        const SizedBox(height: 8),
        MonthCalendar(
          selected: _day,
          marks: {for (final k in busy) k.split('_').first},
          onSelect: (d) => setState(() => _day = d),
        ),
        const SizedBox(height: 8),
        if (_day == null)
          Text(context.t('cal_pick_day'))
        else
          HoursGrid(day: _day!, busy: busy),
      ],
    );
  }
}
