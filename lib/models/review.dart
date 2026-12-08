/// An opinion left by a customer after contacting an artisan.
class Review {
  const Review({
    required this.id,
    required this.artisanId,
    required this.authorFr,
    required this.authorAr,
    required this.stars,
    required this.textFr,
    required this.textAr,
    this.tags = const [],
    this.verifiedContact = true,
    this.createdAt,
    this.mine = false,
  });

  final String id;
  final String artisanId;
  final String authorFr;
  final String authorAr;
  final int stars;
  final String textFr;
  final String textAr;

  /// Keys of the little tags: punctual, price, clean, kind.
  final List<String> tags;

  /// The customer really contacted the artisan from the app.
  final bool verifiedContact;
  final DateTime? createdAt;

  /// Written on this phone (saved), not an example.
  final bool mine;

  Map<String, Object?> toJson() => {
    'id': id,
    'artisanId': artisanId,
    'stars': stars,
    'text': textFr,
    'tags': tags,
    'createdAt': createdAt?.toIso8601String(),
  };

  factory Review.fromJson(Map<String, dynamic> json) => Review(
    id: json['id'] as String,
    artisanId: json['artisanId'] as String,
    authorFr: 'Vous',
    authorAr: 'أنت',
    stars: json['stars'] as int,
    textFr: json['text'] as String? ?? '',
    textAr: json['text'] as String? ?? '',
    tags: [for (final t in json['tags'] as List? ?? const []) t as String],
    createdAt: json['createdAt'] == null
        ? null
        : DateTime.parse(json['createdAt'] as String),
    mine: true,
  );
}

enum ContactKind { call, whatsapp }

/// A call or a message started from the app. It makes a review possible.
class ContactRecord {
  const ContactRecord({
    required this.artisanId,
    required this.kind,
    required this.at,
  });

  final String artisanId;
  final ContactKind kind;
  final DateTime at;

  Map<String, Object?> toJson() => {
    'artisanId': artisanId,
    'kind': kind.name,
    'at': at.toIso8601String(),
  };

  factory ContactRecord.fromJson(Map<String, dynamic> json) => ContactRecord(
    artisanId: json['artisanId'] as String,
    kind: ContactKind.values.firstWhere(
      (k) => k.name == json['kind'],
      orElse: () => ContactKind.call,
    ),
    at: DateTime.parse(json['at'] as String),
  );
}

/// The five reasons of the "Signaler un problème" screen.
const List<String> reportReasons = [
  'absent',
  'price',
  'work',
  'behavior',
  'fake',
];

/// A problem reported about an artisan.
class Report {
  const Report({
    required this.artisanId,
    required this.reason,
    required this.details,
    required this.at,
  });

  final String artisanId;
  final String reason;
  final String details;
  final DateTime at;

  Map<String, Object?> toJson() => {
    'artisanId': artisanId,
    'reason': reason,
    'details': details,
    'at': at.toIso8601String(),
  };

  factory Report.fromJson(Map<String, dynamic> json) => Report(
    artisanId: json['artisanId'] as String,
    reason: json['reason'] as String,
    details: json['details'] as String? ?? '',
    at: DateTime.parse(json['at'] as String),
  );
}
