import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servigo/app.dart';
import 'package:servigo/data/mock_artisans.dart';
import 'package:servigo/l10n/strings.dart';
import 'package:servigo/models/account.dart';
import 'package:servigo/services/artisan_api.dart';
import 'package:servigo/models/artisan.dart';
import 'package:servigo/models/review.dart';
import 'package:servigo/services/auth_service.dart';
import 'package:servigo/services/cloud_store.dart';
import 'package:servigo/services/contact_launcher.dart';
import 'package:servigo/services/location_service.dart';
import 'package:servigo/services/photo_picker.dart';
import 'package:servigo/state/app_state.dart';

/// A launcher that opens nothing and remembers what was asked.
class FakeLauncher extends ContactLauncher {
  FakeLauncher({this.works = true});

  final bool works;
  final List<String> calls = [];
  final List<String> messages = [];
  final List<String> texts = [];
  final List<String> mapsQueries = [];
  final List<String> directionsTo = [];
  final List<String> links = [];

  @override
  Future<bool> call(String phoneDigits) async {
    calls.add(phoneDigits);
    return works;
  }

  @override
  Future<bool> whatsapp(String phoneDigits, String message) async {
    messages.add(phoneDigits);
    texts.add(message);
    return works;
  }

  @override
  Future<bool> maps(String query) async {
    mapsQueries.add(query);
    return works;
  }

  @override
  Future<bool> openLink(String url) async {
    links.add(url);
    return works;
  }

  @override
  Future<bool> directions(String destination) async {
    directionsTo.add(destination);
    return works;
  }
}

/// A location service that gives [position] (or nothing when `null`).
class FakeLocation extends LocationService {
  const FakeLocation([this.position = (36.8065, 10.1815)]);

  final (double, double)? position;

  @override
  Future<(double, double)?> current() async => position;
}

/// A picker that opens nothing: [pickOne] gives the queued paths in order,
/// [pickMany] always gives [many].
class FakePhotoPicker extends PhotoPicker {
  FakePhotoPicker({
    List<String>? queue,
    this.many = const ['w1.jpg', 'w2.jpg', 'w3.jpg'],
  }) : queue = queue ?? ['photo.jpg', 'diploma.jpg', 'cin.jpg'];

  final List<String> queue;
  final List<String> many;

  @override
  Future<String?> pickOne() async => queue.isEmpty ? null : queue.removeAt(0);

  @override
  Future<List<String>> pickMany() async => many;
}

/// A database that remembers what it was asked (nothing goes online).
class FakeCloud extends CloudStore {
  FakeCloud({
    this.providers = const [],
    this.fails = false,
    Set<String> phones = const {},
    this.failsRestore = false,
    this.sessionOk = true,
  }) : phones = {...phones};

  /// Passwords of the numbers (a password is made at the first sign up).
  final Map<String, String> passwords = {};
  final bool failsRestore;
  final bool sessionOk;
  ProviderProfile? restored;
  ClientBackup? clientBackup;
  List<Review> reviews = [];
  final List<String> reviewed = [];

  @override
  Future<List<Review>> fetchReviews(String providerUid) async {
    _check();
    return reviews;
  }

  @override
  Future<void> pushReview(
    String providerUid, {
    required int stars,
    required String text,
    required List<String> tags,
    required String authorName,
  }) async {
    _check();
    reviewed.add('$providerUid:$stars:$authorName');
  }

  final List<String> favorited = [];

  @override
  Future<ClientBackup?> restoreClient() async {
    _check();
    if (failsRestore) throw StateError('offline');
    return clientBackup;
  }

  @override
  Future<void> pushFavorite(String providerUid, bool on) async {
    _check();
    favorited.add('$providerUid:$on');
  }

  int signedOut = 0;

  @override
  Future<void> authenticate(
    String phone,
    String password, {
    required bool create,
  }) async {
    _check();
    final known = passwords[phone];
    if (create) {
      if (known != null && known != password) {
        throw const AuthException('password_exists');
      }
      passwords[phone] = password;
    } else if (known != password) {
      throw const AuthException('password_wrong');
    }
  }

  @override
  Future<bool> sessionMatches(String phone) async => sessionOk;

  @override
  Future<void> signOut() async => signedOut++;

  @override
  Future<ProviderProfile?> restoreMine() async {
    _check();
    if (failsRestore) throw StateError('offline');
    return restored;
  }

  /// Accounts already registered on another phone: `client_22345678`.
  final Set<String> phones;

  List<Artisan> providers;
  final bool fails;
  final List<String> signedIn = [];
  final List<ProviderProfile> pushed = [];
  final List<String> documents = [];
  String? photoProfile;
  List<String> photoWork = [];
  int deleted = 0;
  int fetched = 0;

  void _check() {
    if (fails) throw StateError('offline');
  }

  @override
  Future<void> signIn(
    String phone,
    UserRole role, {
    String? firstName,
    String? lastName,
  }) async {
    _check();
    signedIn.add(phone);
    phones.add('${role.name}_$phone'); // the database records the number
  }

  final List<String> contacted = [];
  VerificationStatus mineStatus = VerificationStatus.pending;
  int mineWeekContacts = 0;

  @override
  Future<void> pushContact(String providerUid, ContactKind kind) async {
    _check();
    contacted.add('$providerUid:${kind.name}');
  }

  @override
  Future<({VerificationStatus status, int weekContacts})?> fetchMine() async {
    _check();
    return (status: mineStatus, weekContacts: mineWeekContacts);
  }

  @override
  Future<Artisan?> fetchProvider(String uid) async {
    _check();
    for (final a in providers) {
      if (a.id == 'c_$uid') return a;
    }
    return null;
  }

  @override
  Future<PhoneState> phoneState(String phone, UserRole role) async {
    _check();
    return phones.contains('${role.name}_$phone')
        ? PhoneState.taken
        : PhoneState.free;
  }

  @override
  Future<void> pushProvider(String phone, ProviderProfile p) async {
    _check();
    pushed.add(p);
  }

  @override
  Future<void> syncPhotos(String? profile, List<String> work) async {
    _check();
    photoProfile = profile;
    photoWork = [...work];
  }

  @override
  Future<void> pushDocument(String kind, String path) async {
    _check();
    documents.add('$kind:$path');
  }

  @override
  Future<List<Artisan>> fetchProviders() async {
    fetched++;
    _check();
    return providers;
  }

  @override
  Future<void> deleteMine(UserRole role) async {
    _check();
    deleted++;
  }
}

/// The password used in tests.
const testPassword = 'secret1';

AppState testState({
  Account? account,
  AppLang? language,
  FakeLauncher? launcher,
  FakePhotoPicker? photoPicker,
  LocationService? location,
  DateTime? now,
  CloudStore? cloud,
}) {
  return AppState(
    api: const ArtisanApi(delay: Duration.zero),
    auth: AuthService(),
    cloud: cloud ?? const CloudStore(),
    launcher: launcher ?? FakeLauncher(),
    photoPicker: photoPicker ?? FakePhotoPicker(),
    locationService: location ?? const FakeLocation(),
    // A fixed time (Saturday, 3 am: nobody is open) unless a test says so.
    clock: () => now ?? DateTime(2026, 1, 3, 3),
    existingAccount: account,
    language: language,
    examples: mockArtisans,
  );
}

Account clientAccount([String phone = '22345678']) =>
    Account(phone: phone, role: UserRole.client, createdAt: DateTime(2026));

Account providerAccount([String phone = '98765432']) =>
    Account(phone: phone, role: UserRole.provider, createdAt: DateTime(2026));

/// Shows the app on a phone-sized screen.
Future<void> pumpApp(WidgetTester tester, AppState state) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(ServiGoApp(state: state));
  await tester.pumpAndSettle();
}
