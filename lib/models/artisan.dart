import '../l10n/strings.dart';
import 'shop_place.dart';

/// A professional offering a service (example data in this MVP, plus the
/// profile of a provider who signed up on this phone).
class Artisan {
  const Artisan({
    required this.id,
    required this.name,
    required this.nameAr,
    required this.categoryId,
    required this.governorate,
    required this.rating,
    required this.reviews,
    required this.distanceKm,
    required this.experienceYears,
    required this.phone,
    this.available = true,
    this.isNew = false,
    this.profileComplete = true,
    this.galleryCount = 3,
    this.services = const [],
    this.city,
    this.areas = const [],
    this.shops = const [],
    this.days = const [],
    this.slots = const [],
    this.emergency = false,
    this.priceFrom = 0,
    this.description = '',
    this.whatsapp = '',
    this.hasCertificate = false,
    this.busy = const [],
    this.phoneVerified = true,
  });

  final String id;
  final String name;
  final String nameAr;
  final String categoryId;

  /// Name of the governorate in French (see `tunisianGovernorates`).
  final String governorate;
  final double rating;
  final int reviews;
  final double distanceKm;
  final int experienceYears;

  /// Eight digits, without +216.
  final String phone;
  final bool available;
  final bool isNew;
  final bool profileComplete;

  /// Number of work photos (drawn pictures in this MVP).
  final int galleryCount;

  /// Details given by the provider (see `ProviderProfile`).
  final List<String> services;
  final String? city;
  final List<String> areas;
  final List<ShopPlace> shops;
  final List<int> days;
  final List<String> slots;
  final bool emergency;
  final int priceFrom;
  final String description;
  final String whatsapp;
  final bool hasCertificate;

  /// The number was checked by an SMS code. Providers saved in the database
  /// are not checked yet (anonymous identity, see `FirebaseCloudStore`).
  /// Hours taken, "2026-12-10_14" (see `ProviderProfile.busy`).
  final List<String> busy;

  final bool phoneVerified;

  /// Number used by the WhatsApp button.
  String get whatsappNumber => whatsapp.isEmpty ? phone : whatsapp;

  /// The same artisan with the details of the profile.
  Artisan withDetails({
    required List<String> services,
    required String? city,
    required List<String> areas,
    List<ShopPlace> shops = const [],
    required List<int> days,
    required List<String> slots,
    required bool emergency,
    required int priceFrom,
    required String description,
    required String whatsapp,
    required bool hasCertificate,
  }) => Artisan(
    id: id,
    name: name,
    nameAr: nameAr,
    categoryId: categoryId,
    governorate: governorate,
    rating: rating,
    reviews: reviews,
    distanceKm: distanceKm,
    experienceYears: experienceYears,
    phone: phone,
    available: available,
    isNew: isNew,
    profileComplete: profileComplete,
    galleryCount: galleryCount,
    services: services,
    city: city,
    areas: areas,
    shops: shops,
    days: days,
    slots: slots,
    emergency: emergency,
    priceFrom: priceFrom,
    description: description,
    whatsapp: whatsapp,
    hasCertificate: hasCertificate,
    busy: busy,
    phoneVerified: phoneVerified,
  );

  String displayName(AppLang lang) => lang.isArabic ? nameAr : name;

  String get initials => name
      .split(' ')
      .where((p) => p.isNotEmpty)
      .take(2)
      .map((p) => p[0].toUpperCase())
      .join();
}
