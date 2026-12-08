import '../l10n/strings.dart';

/// The 24 governorates of Tunisia: French name and Arabic name.
const Map<String, String> tunisianGovernorates = {
  'Ariana': 'أريانة',
  'Béja': 'باجة',
  'Ben Arous': 'بن عروس',
  'Bizerte': 'بنزرت',
  'Gabès': 'قابس',
  'Gafsa': 'قفصة',
  'Jendouba': 'جندوبة',
  'Kairouan': 'القيروان',
  'Kasserine': 'القصرين',
  'Kébili': 'قبلي',
  'Le Kef': 'الكاف',
  'Mahdia': 'المهدية',
  'La Manouba': 'منوبة',
  'Médenine': 'مدنين',
  'Monastir': 'المنستير',
  'Nabeul': 'نابل',
  'Sfax': 'صفاقس',
  'Sidi Bouzid': 'سيدي بوزيد',
  'Siliana': 'سليانة',
  'Sousse': 'سوسة',
  'Tataouine': 'تطاوين',
  'Tozeur': 'توزر',
  'Tunis': 'تونس',
  'Zaghouan': 'زغوان',
};

/// Name of a governorate in the chosen language.
String governorateName(String french, AppLang lang) =>
    lang.isArabic ? (tunisianGovernorates[french] ?? french) : french;

/// "22345678" -> "+216 22 345 678".
String formatPhone(String digits) {
  if (digits.length != 8) return '+216 $digits';
  return '+216 ${digits.substring(0, 2)} ${digits.substring(2, 5)} '
      '${digits.substring(5)}';
}

/// "22345678" -> "+216 ** *** 678" (the number is never shown in full).
String maskPhone(String digits) {
  if (digits.length != 8) return '+216 ********';
  return '+216 ** *** ${digits.substring(5)}';
}

/// Keeps only the digits of what the user typed.
String phoneDigits(String input) => input.replaceAll(RegExp(r'\D'), '');

/// Checks a Tunisian mobile number typed without +216.
/// Returns the key of the error message, or null when the number is fine.
String? phoneErrorKey(String input) {
  final d = phoneDigits(input);
  if (d.startsWith('0')) return 'phone_err_zero';
  if (d.length != 8) return 'phone_err_len';
  if (!'2459'.contains(d[0])) return 'phone_err_start';
  return null;
}

String formatDate(DateTime d, AppLang lang) => Strings.date(lang, d);

/// A link to Google Maps: `https://maps.app.goo.gl/...`, `https://goo.gl/maps/...`
/// or `https://www.google.com/maps/...`. Nothing else is accepted, because
/// clients will open it.
bool isMapsLink(String text) {
  final uri = Uri.tryParse(text.trim());
  if (uri == null || uri.scheme != 'https') return false;
  final host = uri.host.toLowerCase();
  if (host == 'maps.app.goo.gl') return uri.path.length > 1;
  final google = host == 'google.com' || host.endsWith('.google.com');
  return (google || host == 'goo.gl') && uri.path.startsWith('/maps');
}
