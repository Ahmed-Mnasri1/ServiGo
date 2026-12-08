import '../data/pro_options.dart';
import '../l10n/strings.dart';
import '../models/artisan.dart';
import '../models/service_category.dart';
import '../utils/calendar.dart';
import '../utils/text.dart';
import '../utils/validators.dart';

enum ArtisanSort { distance, rating }

/// Filters and sorts artisans (the rules of the "Résultats" screen).
///
/// - [governorate] `null` means the whole country.
/// - Unavailable artisans stay visible, greyed, at the bottom of the list
///   (use case 3a), unless [onlyAvailable] hides them.
List<Artisan> filterArtisans(
  Iterable<Artisan> source, {
  String? categoryId,
  String? governorate,
  String query = '',
  bool onlyAvailable = false,
  DateTime? freeOn,
  ArtisanSort sort = ArtisanSort.distance,
}) {
  final q = normalizeText(query.trim());
  final result = source.where((a) {
    if (categoryId != null && a.categoryId != categoryId) return false;
    if (governorate != null && a.governorate != governorate) return false;
    // With a date: free at least one hour today; without: just available.
    if (onlyAvailable &&
        !(freeOn == null ? a.available : isFreeToday(a, freeOn))) {
      return false;
    }
    if (q.isEmpty) return true;
    final category = ServiceCategory.byId(a.categoryId);
    final words = [
      a.name,
      a.nameAr,
      a.governorate,
      tunisianGovernorates[a.governorate] ?? '',
      category.label(AppLang.fr),
      category.label(AppLang.ar),
      category.job(AppLang.fr),
      category.job(AppLang.ar),
      for (final s in a.services) ...[
        serviceName(a.categoryId, s, AppLang.fr),
        serviceName(a.categoryId, s, AppLang.ar),
      ],
      if (a.city != null) ...[
        a.city!,
        cityName(a.governorate, a.city!, AppLang.ar),
      ],
    ].join(' ');
    return normalizeText(words).contains(q);
  }).toList();

  int byDistance(Artisan a, Artisan b) => a.distanceKm.compareTo(b.distanceKm);
  int byRating(Artisan a, Artisan b) {
    final c = b.rating.compareTo(a.rating);
    return c != 0 ? c : byDistance(a, b);
  }

  result.sort((a, b) {
    if (a.available != b.available) return a.available ? -1 : 1;
    return sort == ArtisanSort.rating ? byRating(a, b) : byDistance(a, b);
  });
  return result;
}

/// Simulated API: it answers after a short delay, like a real server would.
/// Replacing the body of [fetchArtisans] by an HTTP call (or Firestore) is
/// all that is needed to connect a real backend later.
class ArtisanApi {
  const ArtisanApi({this.delay = const Duration(milliseconds: 400)});

  final Duration delay;

  Future<List<Artisan>> fetchArtisans({
    required Iterable<Artisan> source,
    String? categoryId,
    String? governorate,
    String query = '',
    bool onlyAvailable = false,
    DateTime? freeOn,
    ArtisanSort sort = ArtisanSort.distance,
  }) async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    return filterArtisans(
      source,
      categoryId: categoryId,
      governorate: governorate,
      query: query,
      onlyAvailable: onlyAvailable,
      freeOn: freeOn,
      sort: sort,
    );
  }
}
