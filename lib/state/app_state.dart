import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/mock_artisans.dart';
import '../l10n/strings.dart';
import '../models/account.dart';
import '../models/artisan.dart';
import '../models/review.dart';
import '../services/artisan_api.dart';
import '../services/cloud_store.dart';
import '../services/auth_service.dart';
import '../models/shop_place.dart';
import '../services/contact_launcher.dart';
import '../services/location_service.dart';
import '../services/photo_picker.dart';

/// Everything the screens share: language, account, provider profile,
/// contacts, reviews and reports. Saved on the phone with `shared_preferences`.
class AppState extends ChangeNotifier {
  AppState({
    ArtisanApi? api,
    this.prefs,
    AuthService? auth,
    this.cloud = const CloudStore(),
    ContactLauncher? launcher,
    PhotoPicker? photoPicker,
    LocationService? locationService,
    DateTime Function()? clock,
    Account? existingAccount,
    bool signedIn = true,
    AppLang? language,
    String? governorate,
    this.sampleReviewsEnabled = true,
    this.examples = const [],
  }) : api = api ?? const ArtisanApi(),
       auth = auth ?? AuthService(prefs: prefs),
       launcher = launcher ?? const UrlContactLauncher(),
       photos = photoPicker ?? const PhotoPicker(),
       location = locationService ?? const LocationService(),
       now = clock ?? DateTime.now {
    // Tests can start with an account already created (and signed in).
    if (existingAccount != null) {
      this.auth.seed(existingAccount, signedIn: signedIn);
    }
    _load();
    if (language != null) {
      _lang = language;
      _languageChosen = true;
    }
    if (governorate != null) _governorate = governorate;
  }

  final ArtisanApi api;
  final AuthService auth;

  /// The shared database. Tests use the do-nothing one.
  final CloudStore cloud;
  final ContactLauncher launcher;

  /// Chooses photos from the phone (replaced by a fake one in tests).
  final PhotoPicker photos;

  /// Gives the position of the phone (replaced by a fake one in tests).
  final LocationService location;

  /// The current time (a fixed one in tests).
  final DateTime Function() now;

  /// Where data is saved. `null` = nothing is saved (tests).
  final SharedPreferences? prefs;

  /// Show the example opinions on the profiles of the example artisans.
  final bool sampleReviewsEnabled;

  /// Fake artisans, for tests only: the real app shows real providers.
  final List<Artisan> examples;

  AppLang _lang = AppLang.fr;
  ThemeMode _themeMode = ThemeMode.system;
  bool _largeText = false;
  final Map<String, bool> _notifications = {
    'reviews': true,
    'calls': true,
    'tips': false,
  };
  bool _languageChosen = false;
  String _governorate = 'Ben Arous';
  final Map<String, ProviderProfile> _providers = {};
  final List<Review> _reviews = [];
  final List<Report> _reports = [];
  List<ContactRecord> _contacts = [];
  Set<String> _favorites = {};

  // ---- Language and place ------------------------------------------------------

  ThemeMode get themeMode => _themeMode;
  bool get largeText => _largeText;
  Map<String, bool> get notifications => Map.unmodifiable(_notifications);

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    _save();
    notifyListeners();
  }

  void setLargeText(bool value) {
    _largeText = value;
    _save();
    notifyListeners();
  }

  /// Saved choice only: nothing is sent until there is a backend.
  void setNotification(String key, bool value) {
    _notifications[key] = value;
    _save();
    notifyListeners();
  }

  AppLang get lang => _lang;

  /// `false` until the user has seen the first screen ("1 · Langue").
  bool get languageChosen => _languageChosen;

  void setLanguage(AppLang lang) {
    _lang = lang;
    _languageChosen = true;
    _save();
    notifyListeners();
  }

  /// Back to the first screen ("1 · Langue") from the sign up screen.
  void showLanguageScreen() {
    _languageChosen = false;
    notifyListeners();
  }

  /// Governorate used to look for artisans (default Ben Arous).
  String get governorate => _governorate;

  void setGovernorate(String governorate) {
    _governorate = governorate;
    _save();
    notifyListeners();
  }

  // ---- Account -----------------------------------------------------------------

  Account? get account => auth.current;
  bool get isSignedIn => account != null;

  /// A provider profile being filled in by a client number: the provider
  /// account is created only when the profile is saved (see [_setProvider]).
  bool _pendingProvider = false;

  /// The provider form was opened from a client account (not from sign up).
  bool get pendingProvider => _pendingProvider;

  /// Client or provider. A number can have both accounts, kept apart.
  UserRole? get role => account == null
      ? null
      : (_pendingProvider ? UserRole.provider : account!.role);

  UserRole? get otherRole => role == null
      ? null
      : (role == UserRole.provider ? UserRole.client : UserRole.provider);

  /// Does this number already have the other account (client or provider)?
  bool get hasOtherAccount =>
      account != null && auth.accountFor(account!.phone, otherRole) != null;

  /// Moves to the other account of this number, creating it if it is missing.
  void switchMode({String? firstName, String? lastName}) {
    final target = otherRole;
    if (target == null) return;
    if (_pendingProvider) {
      _pendingProvider = false; // back to the client account, nothing was saved
    } else if (!hasOtherAccount && target == UserRole.provider) {
      _pendingProvider =
          true; // the form opens; the account comes with the profile
    } else {
      final created = !hasOtherAccount;
      auth.switchTo(target, firstName: firstName, lastName: lastName);
      if (created) unawaited(_connectCloud(account!.phone, target));
    }
    notifyListeners();
  }

  /// Can this number be used on the sign up / sign in screen? `null` = yes,
  /// otherwise the key of the message to show. A number has one account only.
  Future<String?> checkPhone(
    String phone,
    UserRole role, {
    required bool create,
  }) async {
    final local = auth.accountFor(phone, role) != null;
    final PhoneState cloudState;
    try {
      cloudState = await cloud.phoneState(phone, role);
    } catch (e) {
      debugPrint('Database: $e');
      return create || !local ? 'phone_offline' : null;
    }
    if (create) {
      // The database says the number is free: an account left on this phone
      // (wiped or released since) must not block the sign up.
      if (cloudState == PhoneState.free) return null;
      return local || cloudState == PhoneState.taken ? 'phone_taken' : null;
    }
    return local || cloudState == PhoneState.taken ? null : 'phone_unknown';
  }

  /// Checks the password and signs in (or creates the account).
  Future<Account> signIn(
    String phone,
    String password, {
    required UserRole role,
    required bool create,
    String? firstName,
    String? lastName,
  }) async {
    await cloud.authenticate(phone, password, create: create);
    if (create && auth.accountFor(phone, role) != null) {
      // A leftover of an account the database no longer has: start clean.
      if (role == UserRole.provider) {
        _providers.remove(phone);
      } else {
        prefs?.remove('contacts_$phone');
        prefs?.remove('favorites_$phone');
      }
      await auth.deleteAccount(phone, role);
    }
    var draft =
        role == UserRole.provider &&
        auth.accountFor(phone, UserRole.provider) == null;
    if (draft && !create) {
      // A new phone: the profile and the pictures come back from the database.
      // (A save before that would erase them there.)
      try {
        final back = await cloud.restoreMine();
        if (back != null) {
          _providers[phone] = back;
          draft = false;
        }
      } catch (e) {
        await cloud.signOut();
        throw const AuthException('phone_offline');
      }
    }
    // A new phone: a client gets his name, favorites and contacts back.
    ClientBackup? back;
    if (role == UserRole.client &&
        !create &&
        auth.accountFor(phone, UserRole.client) == null) {
      try {
        back = await cloud.restoreClient();
      } catch (e) {
        await cloud.signOut();
        throw const AuthException('phone_offline');
      }
    }
    // A new provider account is recorded only when the profile is saved.
    final account = auth.signIn(
      phone,
      role: role,
      firstName: firstName ?? back?.firstName,
      lastName: lastName ?? back?.lastName,
      draft: draft,
    );
    _save();
    _loadContacts();
    if (back != null) {
      _favorites = back.favorites;
      _contacts = back.contacts;
      _save();
    }
    notifyListeners();
    // The database is a bonus: if it fails, the app keeps working on the phone.
    if (!auth.isDraft) unawaited(_connectCloud(account.phone, role));
    return account;
  }

  /// The providers of other phones (database), shown with the examples.
  List<Artisan> _cloudArtisans = [];

  /// The last database call failed (no network, rules...).
  bool cloudFailed = false;

  Future<void> _connectCloud(String phone, UserRole role) async {
    try {
      final a = auth.accountFor(phone, role);
      await cloud.signIn(
        phone,
        role,
        firstName: a?.firstName,
        lastName: a?.lastName,
      );
      final p = provider;
      if (p.saved) {
        await cloud.pushProvider(phone, p);
        await _pushDocuments(p);
      }
      await refreshCloud();
    } catch (e) {
      _cloudFailed(e);
    }
  }

  void _cloudFailed(Object e) {
    debugPrint('Database: $e');
    cloudFailed = true;
    notifyListeners();
  }

  /// Reloads one provider (the profile that is opened): its calendar may have
  /// changed since the list was loaded.
  Future<void> refreshArtisan(String id) async {
    if (!id.startsWith('c_')) return;
    try {
      final fresh = await cloud.fetchProvider(id.substring(2));
      _cloudReviews[id] = await cloud.fetchReviews(id.substring(2));
      _cloudArtisans = [
        for (final a in _cloudArtisans)
          if (a.id != id) a else ?fresh,
      ];
    } catch (e) {
      _cloudFailed(e);
      return;
    }
    notifyListeners();
  }

  /// Clients who contacted me in the last 7 days (database), for the dashboard.
  int weekContacts = 0;

  /// My own profile in the database: the admin's decision and my contacts.
  Future<void> _refreshMine() async {
    final phone = account?.phone;
    if (phone == null || !provider.saved) return;
    final mine = await cloud.fetchMine();
    if (mine == null) return;
    weekContacts = mine.weekContacts;
    if (mine.status != provider.verification) {
      _providers[phone] = provider.copyWith(verification: mine.status);
      _save();
    }
  }

  /// Reloads the providers from the database.
  Future<void> refreshCloud() async {
    try {
      _cloudArtisans = await cloud.fetchProviders();
      await _refreshMine();
      cloudFailed = false;
    } catch (e) {
      _cloudFailed(e);
      return;
    }
    notifyListeners();
  }

  Future<void> signOut() async {
    try {
      await cloud.signOut();
    } catch (e) {
      debugPrint('Database: $e');
    }
    await auth.signOut();
    _pendingProvider = false;
    _contacts = [];
    _favorites = {};
    weekContacts = 0;
    notifyListeners();
  }

  /// Called when the app is opened with an account still signed in: the
  /// database connection is made again (list of providers, profile).
  Future<void> resumeCloud() async {
    final a = account;
    if (a == null) return;
    if (!await cloud.sessionMatches(a.phone)) {
      // The database lost the identity (old install): the password is asked again.
      await signOut();
      return;
    }
    unawaited(_connectCloud(a.phone, role ?? a.role));
  }

  /// Deleting an account needs the password again.
  Future<void> confirmDeletion(String password) async {
    await cloud.authenticate(account!.phone, password, create: false);
    await deleteAccount();
  }

  // ---- Provider profile ----------------------------------------------------------

  ProviderProfile get provider =>
      _providers[account?.phone] ?? const ProviderProfile();

  void _setProvider(ProviderProfile p) {
    final phone = account?.phone;
    if (phone == null) return;
    final firstSave = !(_providers[phone]?.saved ?? false) && p.saved;
    _providers[phone] = p;
    if ((_pendingProvider || auth.isDraft) && p.saved) {
      // First save: only now does the provider account exist.
      _pendingProvider = false;
      if (auth.isDraft) {
        auth.commitDraft();
      } else {
        auth.switchTo(UserRole.provider);
      }
      _save();
      notifyListeners();
      unawaited(_connectCloud(phone, UserRole.provider));
      return;
    }
    _save();
    notifyListeners();
    if (p.saved) {
      cloud
          .pushProvider(phone, p)
          // Pictures chosen before the first save go with it; later ones go one by one.
          .then((_) => firstSave ? _pushDocuments(p) : null)
          .then((_) => refreshCloud(), onError: _cloudFailed);
    }
  }

  /// The CIN and the diploma chosen on the phone (a picture already sent is skipped).
  Future<void> _pushDocuments(ProviderProfile p) async {
    await cloud.syncPhotos(p.photoPath, p.workPhotos);
    if (p.cinPhoto != null) await cloud.pushDocument('cin', p.cinPhoto!);
    if (p.certificatePath != null) {
      await cloud.pushDocument('diploma', p.certificatePath!);
    }
  }

  /// Saves the form "10 · Profil professionnel".
  void saveProvider({
    required String name,
    required String categoryId,
    required String governorate,
    required int years,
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
    bool privacyAccepted = false,
  }) {
    _setProvider(
      provider.copyWith(
        name: name.trim(),
        categoryId: categoryId,
        governorate: governorate,
        years: years,
        saved: true,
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
        privacyAccepted: privacyAccepted || provider.privacyAccepted,
      ),
    );
  }

  void setAvailable(bool value) =>
      _setProvider(provider.copyWith(available: value));

  /// Ticks or unticks an hour ("2026-12-10_14") on my calendar.
  void toggleBusy(String key) {
    final busy = [...provider.busy];
    busy.contains(key) ? busy.remove(key) : busy.add(key);
    _setProvider(provider.copyWith(busy: busy));
  }

  /// Photos and documents. The paths come from `PhotoPicker`.
  void setProfilePhoto(String path) {
    _setProvider(provider.copyWith(photoPath: path));
    _pushPhotos();
  }

  /// Keeps the photos of the database the same as the ones on the phone.
  /// Before the first save it waits: `_setProvider` sends them with the profile.
  void _pushPhotos() {
    if (!provider.saved) return;
    cloud
        .syncPhotos(provider.photoPath, provider.workPhotos)
        .then((_) => null, onError: _cloudFailed);
  }

  void setCertificate(String path) {
    _setProvider(provider.copyWith(certificatePath: path));
    _pushDocument('diploma', path);
  }

  void setCinPhoto(String path) {
    _setProvider(provider.copyWith(cinPhoto: path));
    _pushDocument('cin', path);
  }

  /// Sends the picture to the database (private, readable by the admin only).
  /// Before the first save it waits: `_setProvider` sends it with the profile.
  void _pushDocument(String kind, String path) {
    if (!provider.saved) return;
    cloud.pushDocument(kind, path).then((_) => null, onError: _cloudFailed);
  }

  static const maxWorkPhotos = 12;

  void addWorkPhotos(List<String> paths) {
    final all = [...provider.workPhotos, ...paths];
    _setProvider(
      provider.copyWith(workPhotos: all.take(maxWorkPhotos).toList()),
    );
    _pushPhotos();
  }

  void removeWorkPhoto(int index) {
    final all = [...provider.workPhotos];
    if (index < 0 || index >= all.length) return;
    all.removeAt(index);
    _setProvider(provider.copyWith(workPhotos: all));
    _pushPhotos();
  }

  void acceptPrivacy() =>
      _setProvider(provider.copyWith(privacyAccepted: true));

  /// Deletes the account in use (client or provider). The other account of
  /// the same number stays. A provider account loses its profile and files
  /// (the CIN is sensitive); a client account loses its contacts and favorites.
  Future<void> deleteAccount() async {
    final phone = account?.phone;
    final role = account?.role;
    if (phone == null || role == null) return;
    _pendingProvider = false;
    if (role == UserRole.provider) {
      final p = provider;
      for (final path in [
        p.photoPath,
        p.certificatePath,
        p.cinPhoto,
        ...p.workPhotos,
      ]) {
        if (path == null) continue;
        try {
          await File(path).delete();
        } catch (_) {} // already gone
      }
      _providers.remove(phone);
    } else {
      prefs?.remove('contacts_$phone');
      prefs?.remove('favorites_$phone');
    }
    try {
      await cloud.deleteMine(role);
    } catch (e) {
      _cloudFailed(e); // the local account is deleted anyway
    }
    await auth.deleteAccount(phone, role);
    _contacts = [];
    _favorites = {};
    _save();
    notifyListeners();
  }

  // ---- Artisans ---------------------------------------------------------------------

  /// The example artisans, the providers of other phones (database) and the
  /// ones who signed up on this phone.
  List<Artisan> get allArtisans => [
    for (final a in examples) withExampleDetails(a),
    ..._cloudArtisans,
    for (final e in _providers.entries)
      if (e.value.saved &&
          e.value.categoryId != null &&
          e.value.verification == VerificationStatus.verified)
        _artisanFromProfile(e.key, e.value),
  ];

  Artisan _artisanFromProfile(String phone, ProviderProfile p) {
    final id = 'p_$phone';
    final mine = _reviews.where((r) => r.artisanId == id).toList();
    final avg = mine.isEmpty
        ? 0.0
        : mine.map((r) => r.stars).reduce((a, b) => a + b) / mine.length;
    return Artisan(
      id: id,
      name: p.name,
      nameAr: p.name,
      categoryId: p.categoryId!,
      governorate: p.governorate ?? 'Tunis',
      rating: double.parse(avg.toStringAsFixed(1)),
      reviews: mine.length,
      distanceKm: 1.0,
      experienceYears: p.years,
      phone: phone,
      available: p.available,
      isNew: mine.isEmpty,
      profileComplete: p.isComplete,
      galleryCount: p.gallery,
      services: p.services,
      city: p.city,
      areas: p.areas,
      shops: p.shops,
      days: p.days,
      slots: p.slots,
      emergency: p.emergency,
      priceFrom: p.priceFrom,
      description: p.description,
      whatsapp: p.whatsapp,
      hasCertificate: p.hasCertificate,
      busy: p.busy,
    );
  }

  /// The artisan card of the signed in provider (what clients see).
  Artisan? get myArtisan {
    final p = provider;
    if (!p.saved || p.categoryId == null) return null;
    return _artisanFromProfile(account!.phone, p);
  }

  /// The admin's decision on this provider. Clients only see verified ones.
  void setVerification(VerificationStatus v) =>
      _setProvider(provider.copyWith(verification: v));

  Artisan? artisanById(String id) {
    // A provider always sees their own profile, verified or not.
    final mine = myArtisan;
    if (mine != null && mine.id == id) return mine;
    for (final a in allArtisans) {
      if (a.id == id) return a;
    }
    return null;
  }

  // ---- Reviews ----------------------------------------------------------------------

  /// The reviews of the providers of the database, read when a profile opens.
  final Map<String, List<Review>> _cloudReviews = {};

  /// Opinions about an artisan: the ones written on this phone first, then
  /// the examples (only for the example artisans that have opinions).
  List<Review> reviewsFor(Artisan a) {
    final real = _cloudReviews[a.id];
    if (real != null) return real; // written by real clients
    final mine = _reviews.where((r) => r.artisanId == a.id).toList()
      ..sort(
        (x, y) => (y.createdAt ?? DateTime(2000)).compareTo(
          x.createdAt ?? DateTime(2000),
        ),
      );
    final samples = <Review>[];
    if (sampleReviewsEnabled && !a.id.startsWith('p_') && a.reviews > 0) {
      final n = int.tryParse(a.id.substring(1)) ?? 0;
      for (var i = 0; i < 2 && i < a.reviews; i++) {
        final s = sampleReviews[(n + i) % sampleReviews.length];
        samples.add(
          Review(
            id: '${a.id}_${s.id}',
            artisanId: a.id,
            authorFr: s.authorFr,
            authorAr: s.authorAr,
            stars: s.stars,
            textFr: s.textFr,
            textAr: s.textAr,
          ),
        );
      }
    }
    return [...mine, ...samples];
  }

  /// Number of opinions shown on the card (example number + the new ones).
  int reviewCountOf(Artisan a) {
    final real = _cloudReviews[a.id];
    if (real != null) return real.length;
    if (a.id.startsWith('p_')) return a.reviews;
    return a.reviews + _reviews.where((r) => r.artisanId == a.id).length;
  }

  /// Average note, taking the new opinions into account.
  double ratingOf(Artisan a) {
    final real = _cloudReviews[a.id];
    if (real != null) {
      if (real.isEmpty) return 0;
      final total = real.fold<int>(0, (s, r) => s + r.stars);
      return double.parse((total / real.length).toStringAsFixed(1));
    }
    final mine = _reviews.where((r) => r.artisanId == a.id).toList();
    if (a.id.startsWith('p_') || mine.isEmpty) return a.rating;
    final total =
        a.rating * a.reviews + mine.fold<int>(0, (s, r) => s + r.stars);
    return double.parse((total / (a.reviews + mine.length)).toStringAsFixed(1));
  }

  bool hasReviewed(String artisanId) =>
      _reviews.any((r) => r.artisanId == artisanId) ||
      (_cloudReviews[artisanId]?.any((r) => r.mine) ?? false);

  /// A review needs a call or a message started from the app first.
  void addReview(
    String artisanId, {
    required int stars,
    List<String> tags = const [],
    String text = '',
  }) {
    if (lastContact(artisanId) == null) return;
    _reviews.add(
      Review(
        id: 'r${DateTime.now().microsecondsSinceEpoch}',
        artisanId: artisanId,
        authorFr: 'Vous',
        authorAr: 'أنت',
        stars: stars,
        textFr: text.trim(),
        textAr: text.trim(),
        tags: tags,
        createdAt: DateTime.now(),
        mine: true,
      ),
    );
    _save();
    notifyListeners();
    if (artisanId.startsWith('c_')) {
      // The real review goes to the database; the list is read again after.
      cloud
          .pushReview(
            artisanId.substring(2),
            stars: stars,
            text: text.trim(),
            tags: tags,
            authorName: _authorName(),
          )
          .then((_) => refreshArtisan(artisanId), onError: _cloudFailed);
    }
  }

  /// "Sami B.": the name shown under a review (never the number).
  String _authorName() {
    final a = account;
    final first = a?.firstName?.trim() ?? '';
    final last = a?.lastName?.trim() ?? '';
    if (first.isEmpty) return 'Client';
    return last.isEmpty ? first : '$first ${last[0].toUpperCase()}.';
  }

  // ---- Contacts ----------------------------------------------------------------------

  // ---- Favorites (kept per phone number) ------------------------------------------
  bool isFavorite(String artisanId) => _favorites.contains(artisanId);

  /// The favorite artisans that still exist, in the order they were added.
  List<Artisan> get favoriteArtisans => [
    for (final id in _favorites) ?artisanById(id),
  ];

  void toggleFavorite(String artisanId) {
    _favorites = {..._favorites};
    if (!_favorites.remove(artisanId)) _favorites.add(artisanId);
    if (artisanId.startsWith('c_')) {
      cloud
          .pushFavorite(artisanId.substring(2), _favorites.contains(artisanId))
          .then((_) => null, onError: (Object e) => debugPrint('Favori: $e'));
    }
    _save();
    notifyListeners();
  }

  String get _favoritesKey => 'favorites_${account?.phone}';

  ContactRecord? lastContact(String artisanId) {
    for (final c in _contacts.reversed) {
      if (c.artisanId == artisanId) return c;
    }
    return null;
  }

  /// Records the contact, then opens the phone or WhatsApp.
  /// Returns `false` when the other application could not be opened (the
  /// contact is recorded anyway, so the client can still leave a review).
  Future<bool> contact(Artisan a, ContactKind kind, String message) async {
    _contacts.add(
      ContactRecord(artisanId: a.id, kind: kind, at: DateTime.now()),
    );
    if (a.id.startsWith('c_')) {
      // The provider counts it, and a review becomes possible in the database.
      cloud
          .pushContact(a.id.substring(2), kind)
          .then((_) => null, onError: (Object e) => debugPrint('Contact: $e'));
    }
    _save();
    notifyListeners();
    return kind == ContactKind.call
        ? launcher.call(a.phone)
        : launcher.whatsapp(a.whatsappNumber, message);
  }

  // ---- Reports -----------------------------------------------------------------------

  List<Report> get reports => List.unmodifiable(_reports);

  void addReport(String artisanId, String reason, String details) {
    _reports.add(
      Report(
        artisanId: artisanId,
        reason: reason,
        details: details.trim(),
        at: DateTime.now(),
      ),
    );
    _save();
    notifyListeners();
  }

  // ---- Saving ------------------------------------------------------------------------

  String get _contactsKey => 'contacts_${account?.phone}';

  void _save() {
    final p = prefs;
    if (p == null) return;
    p.setString('lang', _lang.code);
    p.setBool('lang_chosen', _languageChosen);
    p.setString('governorate', _governorate);
    p.setString('theme', _themeMode.name);
    p.setBool('large_text', _largeText);
    _notifications.forEach((k, v) => p.setBool('notif_$k', v));
    p.setString(
      'providers',
      jsonEncode({for (final e in _providers.entries) e.key: e.value.toJson()}),
    );
    p.setString('reviews', jsonEncode([for (final r in _reviews) r.toJson()]));
    p.setString('reports', jsonEncode([for (final r in _reports) r.toJson()]));
    if (account != null) {
      p.setString(
        _contactsKey,
        jsonEncode([for (final c in _contacts) c.toJson()]),
      );
      p.setStringList(_favoritesKey, _favorites.toList());
    }
  }

  void _load() {
    final p = prefs;
    if (p == null) return;
    _lang = AppLang.fromCode(p.getString('lang'));
    _languageChosen = p.getBool('lang_chosen') ?? false;
    _governorate = p.getString('governorate') ?? 'Ben Arous';
    _themeMode = ThemeMode.values.firstWhere(
      (m) => m.name == p.getString('theme'),
      orElse: () => ThemeMode.system,
    );
    _largeText = p.getBool('large_text') ?? false;
    for (final k in _notifications.keys) {
      _notifications[k] = p.getBool('notif_$k') ?? _notifications[k]!;
    }
    try {
      final providers = p.getString('providers');
      if (providers != null) {
        (jsonDecode(providers) as Map<String, dynamic>).forEach((phone, v) {
          _providers[phone] = ProviderProfile.fromJson(
            v as Map<String, dynamic>,
          );
        });
      }
      for (final item in jsonDecode(p.getString('reviews') ?? '[]') as List) {
        _reviews.add(Review.fromJson(item as Map<String, dynamic>));
      }
      for (final item in jsonDecode(p.getString('reports') ?? '[]') as List) {
        _reports.add(Report.fromJson(item as Map<String, dynamic>));
      }
    } catch (_) {
      _providers.clear(); // damaged data: start again
      _reviews.clear();
      _reports.clear();
    }
    _loadContacts();
  }

  void _loadContacts() {
    _contacts = [];
    _favorites = {};
    final p = prefs;
    if (p == null || account == null) return;
    _favorites = {...?p.getStringList(_favoritesKey)};
    try {
      for (final item
          in jsonDecode(p.getString(_contactsKey) ?? '[]') as List) {
        _contacts.add(ContactRecord.fromJson(item as Map<String, dynamic>));
      }
    } catch (_) {
      _contacts = [];
    }
  }
}

/// Gives every screen access to the [AppState].
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);

  /// Use in `build`: the widget rebuilds when the state changes.
  static AppState of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
  }

  /// Use in `initState` or in callbacks: no rebuild.
  static AppState read(BuildContext context) {
    return context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
  }
}
