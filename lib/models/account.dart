import 'shop_place.dart';

/// Who is using the app: a customer or a service provider.
enum UserRole { client, provider }

/// A person registered with a verified phone number (no password).
class Account {
  const Account({
    required this.phone,
    required this.role,
    required this.createdAt,
    this.firstName,
    this.lastName,
  });

  /// Eight digits, without +216.
  final String phone;
  final UserRole role;
  final DateTime createdAt;

  /// Asked when a client account is created (a provider has a profile name).
  final String? firstName;
  final String? lastName;

  /// "Prénom Nom", or `null` when no name was given.
  String? get fullName {
    final n = [firstName, lastName].whereType<String>().join(' ').trim();
    return n.isEmpty ? null : n;
  }

  Map<String, Object?> toJson() => {
    'phone': phone,
    'role': role.name,
    'createdAt': createdAt.toIso8601String(),
    if (firstName != null) 'firstName': firstName,
    if (lastName != null) 'lastName': lastName,
  };

  factory Account.fromJson(Map<String, dynamic> json) => Account(
    phone: json['phone'] as String,
    role: UserRole.values.firstWhere(
      (r) => r.name == json['role'],
      orElse: () => UserRole.client,
    ),
    createdAt: DateTime.parse(json['createdAt'] as String),
    firstName: json['firstName'] as String?,
    lastName: json['lastName'] as String?,
  );
}

/// Identity check of a provider. Nothing checks it yet: a backend will.
enum VerificationStatus { pending, verified, rejected }

/// The professional profile of a provider (screen "10 · Profil pro").
class ProviderProfile {
  const ProviderProfile({
    this.name = '',
    this.categoryId,
    this.governorate,
    this.years = 0,
    this.photoPath,
    this.workPhotos = const [],
    this.available = true,
    this.busy = const [],
    this.saved = false,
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
    this.certificatePath,
    this.cinPhoto,
    this.privacyAccepted = false,
    this.verification = VerificationStatus.pending,
  });

  final String name;
  final String? categoryId;
  final String? governorate;
  final int years;

  /// Profile photo file; `null` = none yet.
  final String? photoPath;

  /// Work photo files, in the order they were added.
  final List<String> workPhotos;
  final bool available;

  /// Hours already taken, "2026-12-10_14" (day, hour): the provider ticks them
  /// after a phone confirmation; clients see them as busy.
  final List<String> busy;

  /// The form was saved at least once.
  final bool saved;

  /// Example numbers of the week, growing with real use on this phone.

  /// Keys of the services offered (see `servicesByTrade`).
  final List<String> services;

  /// City or delegation inside the governorate.
  final String? city;

  /// Other cities where the provider travels.
  final List<String> areas;

  /// Workshops that clients can visit (optional, never a home): each one is
  /// an address written, or a Google Maps link.
  final List<ShopPlace> shops;

  /// Working days, 1 = Monday ... 7 = Sunday.
  final List<int> days;

  /// Parts of the day: morning, afternoon, evening.
  final List<String> slots;

  /// Accepts urgent work.
  final bool emergency;

  /// Starting price in dinars, 0 = not given.
  final int priceFrom;
  final String description;

  /// Eight digits; empty = same number as the account.
  final String whatsapp;

  /// Diploma photo added by the provider (nobody verifies it).
  final String? certificatePath;

  /// File picked for the CIN (identity card) photo; `null` = none yet.
  /// Never shown to clients. shortcut: local path only, upload it with the backend.
  final String? cinPhoto;

  /// The provider accepted the privacy policy.
  final bool privacyAccepted;

  final VerificationStatus verification;

  /// A provider without a workshop travels to the clients.
  bool get hasShop => shops.isNotEmpty;
  bool get hasPhoto => photoPath != null;
  bool get hasCertificate => certificatePath != null;
  int get gallery => workPhotos.length;

  /// Points out of 10: identity (name, trade, governorate), services, city,
  /// experience, working hours, description, profile photo (1 each) and three
  /// work photos (1 each).
  int get points {
    var p = 0;
    if (name.trim().isNotEmpty && categoryId != null && governorate != null) {
      p++;
    }
    if (services.isNotEmpty) p++;
    if (city != null) p++;
    if (years > 0) p++;
    if (days.isNotEmpty && slots.isNotEmpty) p++;
    if (description.trim().isNotEmpty) p++;
    if (hasPhoto) p++;
    p += gallery.clamp(0, 3);
    return p.clamp(0, 10);
  }

  int get percent => points * 10;

  /// Badge "Profil complet": every point is earned.
  bool get isComplete => points >= 10;

  int get missingPhotos => (3 - gallery).clamp(0, 3);

  ProviderProfile copyWith({
    String? name,
    String? categoryId,
    String? governorate,
    int? years,
    String? photoPath,
    List<String>? workPhotos,
    bool? available,
    List<String>? busy,
    bool? saved,
    List<String>? services,
    String? city,
    List<String>? areas,
    List<ShopPlace>? shops,
    List<int>? days,
    List<String>? slots,
    bool? emergency,
    int? priceFrom,
    String? description,
    String? whatsapp,
    String? certificatePath,
    String? cinPhoto,
    bool? privacyAccepted,
    VerificationStatus? verification,
  }) => ProviderProfile(
    name: name ?? this.name,
    categoryId: categoryId ?? this.categoryId,
    governorate: governorate ?? this.governorate,
    years: years ?? this.years,
    photoPath: photoPath ?? this.photoPath,
    workPhotos: workPhotos ?? this.workPhotos,
    available: available ?? this.available,
    busy: busy ?? this.busy,
    saved: saved ?? this.saved,
    services: services ?? this.services,
    city: city ?? this.city,
    areas: areas ?? this.areas,
    shops: shops ?? this.shops,
    days: days ?? this.days,
    slots: slots ?? this.slots,
    emergency: emergency ?? this.emergency,
    priceFrom: priceFrom ?? this.priceFrom,
    description: description ?? this.description,
    whatsapp: whatsapp ?? this.whatsapp,
    certificatePath: certificatePath ?? this.certificatePath,
    cinPhoto: cinPhoto ?? this.cinPhoto,
    privacyAccepted: privacyAccepted ?? this.privacyAccepted,
    verification: verification ?? this.verification,
  );

  Map<String, Object?> toJson() => {
    'name': name,
    'categoryId': categoryId,
    'governorate': governorate,
    'years': years,
    'photoPath': photoPath,
    'workPhotos': workPhotos,
    'available': available,
    'busy': busy,
    'saved': saved,
    'services': services,
    'city': city,
    'areas': areas,
    'shops': [for (final s in shops) s.toJson()],
    'days': days,
    'slots': slots,
    'emergency': emergency,
    'priceFrom': priceFrom,
    'description': description,
    'whatsapp': whatsapp,
    'certificatePath': certificatePath,
    'cinPhoto': cinPhoto,
    'privacyAccepted': privacyAccepted,
    'verification': verification.name,
  };

  factory ProviderProfile.fromJson(Map<String, dynamic> json) =>
      ProviderProfile(
        name: json['name'] as String? ?? '',
        categoryId: json['categoryId'] as String?,
        governorate: json['governorate'] as String?,
        years: json['years'] as int? ?? 0,
        photoPath: json['photoPath'] as String?,
        workPhotos: _texts(json['workPhotos']),
        available: json['available'] as bool? ?? true,
        busy: _texts(json['busy']),
        saved: json['saved'] as bool? ?? false,
        services: _texts(json['services']),
        city: json['city'] as String?,
        areas: _texts(json['areas']),
        shops: _shops(json),
        days: [for (final d in json['days'] as List? ?? const []) d as int],
        slots: _texts(json['slots']),
        emergency: json['emergency'] as bool? ?? false,
        priceFrom: json['priceFrom'] as int? ?? 0,
        description: json['description'] as String? ?? '',
        whatsapp: json['whatsapp'] as String? ?? '',
        certificatePath: json['certificatePath'] as String?,
        cinPhoto: json['cinPhoto'] as String?,
        privacyAccepted: json['privacyAccepted'] as bool? ?? false,
        verification: VerificationStatus.values.firstWhere(
          (v) => v.name == json['verification'],
          orElse: () => VerificationStatus.pending,
        ),
      );
}

/// The workshops of a saved profile. Older saves had one address with its
/// pin and link: they become one workshop.
List<ShopPlace> _shops(Map<String, dynamic> json) {
  final list = json['shops'];
  if (list is List) {
    return [
      for (final s in list) ShopPlace.fromJson(s as Map<String, dynamic>),
    ];
  }
  final text = json['shopAddress'] as String? ?? '';
  final link = json['mapsLink'] as String? ?? '';
  if (text.isEmpty && link.isEmpty) return const [];
  return [
    ShopPlace(
      text: text,
      link: link,
      lat: (json['shopLat'] as num?)?.toDouble(),
      lng: (json['shopLng'] as num?)?.toDouble(),
    ),
  ];
}

List<String> _texts(Object? value) => [
  for (final v in value as List? ?? const []) v as String,
];
