/// One place where clients can visit a provider: an address written by the
/// provider, or a Google Maps link, or both. Only workshops, never a home.
class ShopPlace {
  const ShopPlace({this.text = '', this.link = '', this.lat, this.lng});

  /// The address as written (may be empty when only a link was given).
  final String text;

  /// A Google Maps link the provider pasted; the Maps buttons open it.
  final String link;

  /// GPS pin taken on the spot (optional).
  final double? lat;
  final double? lng;

  bool get hasPin => lat != null && lng != null;

  /// Only a link: there is no address to read.
  bool get isLinkOnly => text.isEmpty;

  /// Where Maps should go when there is no link: the pin, else the address.
  String mapsQuery(String? city, String governorate) => hasPin
      ? '$lat,$lng'
      : [text, city, governorate, 'Tunisie'].whereType<String>().join(', ');

  Map<String, Object?> toJson() => {
    'text': text,
    'link': link,
    'lat': lat,
    'lng': lng,
  };

  factory ShopPlace.fromJson(Map<String, dynamic> json) => ShopPlace(
    text: json['text'] as String? ?? '',
    link: json['link'] as String? ?? '',
    lat: (json['lat'] as num?)?.toDouble(),
    lng: (json['lng'] as num?)?.toDouble(),
  );
}
