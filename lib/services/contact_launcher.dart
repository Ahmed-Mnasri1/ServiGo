import 'package:url_launcher/url_launcher.dart';

/// Opens the phone or WhatsApp. Replaced by a fake one in tests.
abstract class ContactLauncher {
  const ContactLauncher();

  /// Opens the dialer on the number. `false` if nothing could be opened.
  Future<bool> call(String phoneDigits);

  /// Opens WhatsApp with a first message. `false` if it could not be opened.
  Future<bool> whatsapp(String phoneDigits, String message);

  /// Opens Google Maps (or the browser) on a place search.
  Future<bool> maps(String query) async => false;

  /// Opens a link (a Google Maps link the provider gave).
  Future<bool> openLink(String url) async => false;

  /// Opens the navigation to [destination] (an address or "lat,lng").
  Future<bool> directions(String destination) async => false;

  /// Opens WhatsApp to share [text] with someone.
  Future<bool> share(String text) async => false;
}

class UrlContactLauncher extends ContactLauncher {
  const UrlContactLauncher();

  @override
  Future<bool> call(String phoneDigits) =>
      _open(Uri(scheme: 'tel', path: '+216$phoneDigits'));

  @override
  Future<bool> whatsapp(String phoneDigits, String message) =>
      _open(Uri.https('wa.me', '/216$phoneDigits', {'text': message}));

  @override
  Future<bool> maps(String query) => _open(
    Uri.https('www.google.com', '/maps/search/', {'api': '1', 'query': query}),
  );

  @override
  Future<bool> openLink(String url) {
    final uri = Uri.tryParse(url);
    return uri == null ? Future.value(false) : _open(uri);
  }

  @override
  Future<bool> directions(String destination) => _open(
    Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': destination,
    }),
  );

  @override
  Future<bool> share(String text) =>
      _open(Uri.https('wa.me', '/', {'text': text}));

  Future<bool> _open(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
