import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

import '../models/account.dart';
import '../models/artisan.dart';
import '../models/review.dart';
import '../models/shop_place.dart';
import 'auth_service.dart' show AuthException;

/// What a client gets back on a new phone.
typedef ClientBackup = ({
  String? firstName,
  String? lastName,
  Set<String> favorites,
  List<ContactRecord> contacts,
});

/// Who owns a phone number in the database.
enum PhoneState { unknown, free, taken }

/// The shared database (Firestore). Everything here can fail (no network,
/// rules): callers must keep working with the data saved on the phone.
class CloudStore {
  const CloudStore();

  /// Checks the password of this number (or creates it when [create]) and
  /// signs in to the database. Throws an `AuthException` (key of the message).
  /// One number = one identity, whatever the phone: the same account comes
  /// back on a new phone.
  Future<void> authenticate(
    String phone,
    String password, {
    required bool create,
  }) async {}

  /// Is the database signed in with this number? (the app was reopened)
  Future<bool> sessionMatches(String phone) async => true;

  Future<void> signOut() async {}

  /// The provider profile saved in the database for this identity, with its
  /// pictures written on the phone; `null` = none. Used on a new phone so
  /// that the first save does not erase the pictures of the old one.
  Future<ProviderProfile?> restoreMine() async => null;

  /// The name, favorites and contacts of this client; `null` = none.
  Future<ClientBackup?> restoreClient() async => null;

  /// The visible reviews of a provider (written by real clients).
  Future<List<Review>> fetchReviews(String providerUid) async => const [];

  /// A client's review of a provider he contacted (one per client, kept up to date).
  Future<void> pushReview(
    String providerUid, {
    required int stars,
    required String text,
    required List<String> tags,
    required String authorName,
  }) async {}

  /// A client adds or removes a favorite (`providerUid` without `c_`).
  Future<void> pushFavorite(String providerUid, bool on) async {}

  /// Registers the number and the name of the signed in identity.
  Future<void> signIn(
    String phone,
    UserRole role, {
    String? firstName,
    String? lastName,
  }) async {}

  /// Is the number already registered? `unknown` = no database.
  Future<PhoneState> phoneState(String phone, UserRole role) async =>
      PhoneState.unknown;

  /// Publishes the provider profile so that clients on other phones see it.
  Future<void> pushProvider(String phone, ProviderProfile p) async {}

  /// Sends a private document (`cin` or `diploma`), only the owner and the
  /// admin can read it. [path] is the picture file on the phone.
  Future<void> pushDocument(String kind, String path) async {}

  /// Makes the photos of the profile (own picture, work photos) the same in
  /// the database: new ones are sent, removed ones deleted. Clients can read
  /// them once the provider is verified.
  Future<void> syncPhotos(String? profile, List<String> work) async {}

  /// The public provider profiles (saved, not suspended).
  Future<List<Artisan>> fetchProviders() async => const [];

  /// A client called or wrote: the provider sees it in his contacts, and the
  /// client may now write a review.
  Future<void> pushContact(String providerUid, ContactKind kind) async {}

  /// My own provider profile: the decision of the admin, and how many clients
  /// contacted me in the last 7 days. `null` if there is no profile yet.
  Future<({VerificationStatus status, int weekContacts})?> fetchMine() async =>
      null;

  /// One public profile again (its calendar changes often); `null` if it is
  /// not public any more.
  Future<Artisan?> fetchProvider(String uid) async => null;

  /// Removes the [role] account of this phone from the database.
  Future<void> deleteMine(UserRole role) async {}
}

/// Firestore + Firebase Auth. See `firebase/firestore.rules`.
///
/// One Firebase user per number (Email/Password provider, the e-mail is made
/// from the number), so both accounts of a number share one identity.
/// shortcut: the number is not proved (no SMS); add a code later.
class FirebaseCloudStore extends CloudStore {
  const FirebaseCloudStore();

  FirebaseFirestore get _db => FirebaseFirestore.instance;
  FirebaseAuth get _auth => FirebaseAuth.instance;
  String get _uid => _auth.currentUser!.uid;

  @override
  Future<void> signIn(
    String phone,
    UserRole role, {
    String? firstName,
    String? lastName,
  }) async {
    final user = _auth.currentUser;
    if (user == null || user.isAnonymous) throw StateError('Not signed in');
    // One number = one account: the claim is created once, never replaced.
    final claim = _db.doc('phones/${role.name}_$phone');
    final owner = (await claim.get()).data()?['uid'];
    if (owner == null) {
      await claim.set({
        'uid': user.uid,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
    // Clients and providers are separate tables: `clients/{uid}` here,
    // `providers/{uid}` (created with the first save of the profile) for the other.
    if (role == UserRole.client) {
      final doc = _db.doc('clients/${user.uid}');
      if (!(await doc.get()).exists) {
        await doc.set({
          'phone': phone,
          'createdAt': FieldValue.serverTimestamp(),
          'firstName': ?firstName,
          'lastName': ?lastName,
        });
      }
    }
  }

  String _email(String phone) => '$phone@phone.servigo.app';

  @override
  Future<void> authenticate(
    String phone,
    String password, {
    required bool create,
  }) async {
    final email = _email(phone);
    // The anonymous identity only served to read the claim of the number:
    // it is deleted now, so that it does not pile up in the console.
    final temp = _auth.currentUser;
    if (temp != null && temp.isAnonymous) {
      try {
        await temp.delete();
      } on FirebaseAuthException {
        await _auth.signOut(); // offline: it stays, the sign in goes on
      }
    }
    try {
      if (!create) {
        await _auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
        return;
      }
      try {
        await _auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
      } on FirebaseAuthException catch (e) {
        if (e.code != 'email-already-in-use') rethrow;
        // The number has its other account already: same password.
        try {
          await _auth.signInWithEmailAndPassword(
            email: email,
            password: password,
          );
        } on FirebaseAuthException {
          throw const AuthException('password_exists');
        }
      }
    } on FirebaseAuthException catch (e) {
      throw AuthException(switch (e.code) {
        'weak-password' => 'password_short',
        'too-many-requests' => 'password_blocked',
        'operation-not-allowed' => 'password_disabled',
        'network-request-failed' => 'phone_offline',
        _ => 'password_wrong', // also "unknown number": the API does not say
      });
    }
  }

  @override
  Future<ClientBackup?> restoreClient() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;
    final d = (await _db.doc('clients/$uid').get()).data();
    if (d == null) return null;
    final favs = await _db.collection('clients/$uid/favorites').get();
    final sent = await _db
        .collection('contacts')
        .where('clientId', isEqualTo: uid)
        .get();
    return (
      firstName: d['firstName'] as String?,
      lastName: d['lastName'] as String?,
      favorites: {for (final f in favs.docs) 'c_${f.id}'},
      contacts: [
        for (final c in sent.docs)
          ContactRecord(
            artisanId: 'c_${c.data()['providerId']}',
            kind:
                ContactKind.values.asNameMap()[c.data()['kind']] ??
                ContactKind.call,
            at: (c.data()['at'] as Timestamp?)?.toDate() ?? DateTime.now(),
          ),
      ],
    );
  }

  @override
  Future<List<Review>> fetchReviews(String providerUid) async {
    final me = _auth.currentUser?.uid;
    final snap = await _db
        .collection('reviews')
        .where('providerId', isEqualTo: providerUid)
        .where('hidden', isEqualTo: false)
        .limit(100)
        .get();
    final list = [
      for (final d in snap.docs)
        Review(
          id: d.id,
          artisanId: 'c_$providerUid',
          authorFr: d.data()['authorName'] as String? ?? 'Client',
          authorAr: d.data()['authorName'] as String? ?? 'عميل',
          stars: (d.data()['stars'] as num?)?.toInt() ?? 0,
          textFr: d.data()['text'] as String? ?? '',
          textAr: d.data()['text'] as String? ?? '',
          tags: [for (final t in d.data()['tags'] as List? ?? const []) '$t'],
          createdAt: (d.data()['createdAt'] as Timestamp?)?.toDate(),
          mine: d.data()['authorId'] == me,
        ),
    ];
    list.sort(
      (a, b) => (b.createdAt ?? DateTime(2000)).compareTo(
        a.createdAt ?? DateTime(2000),
      ),
    );
    return list;
  }

  @override
  Future<void> pushReview(
    String providerUid, {
    required int stars,
    required String text,
    required List<String> tags,
    required String authorName,
  }) async {
    await _db.doc('reviews/${providerUid}_$_uid').set({
      'authorId': _uid,
      'providerId': providerUid,
      'authorName': authorName,
      'stars': stars,
      'text': text,
      'tags': tags,
      'hidden': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> pushFavorite(String providerUid, bool on) async {
    final doc = _db.doc('clients/$_uid/favorites/$providerUid');
    on
        ? await doc.set({'at': FieldValue.serverTimestamp()})
        : await doc.delete();
  }

  @override
  Future<bool> sessionMatches(String phone) async {
    final u = _auth.currentUser;
    return u != null && !u.isAnonymous && u.email == _email(phone);
  }

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  Future<ProviderProfile?> restoreMine() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;
    final d = (await _db.doc('providers/$uid').get()).data();
    if (d == null || d['saved'] != true) return null;
    final dir = Directory(
      '${(await getApplicationDocumentsDirectory()).path}/photos',
    );
    await dir.create(recursive: true);
    String? profile;
    final work = <String>[];
    final photos = await _db.collection('providers/$uid/photos').get();
    final ids = photos.docs.map((e) => e.id).toList()..sort();
    for (final p in photos.docs) {
      final file = File('${dir.path}/restored_${p.id}.jpg');
      await file.writeAsBytes(base64Decode(p.data()['data'] as String));
      if (p.id == 'profile') profile = file.path;
    }
    // w0, w1, ... w10: in the order they were added
    final order = ids.where((i) => i != 'profile').toList()
      ..sort((a, b) => int.parse(a.substring(1)) - int.parse(b.substring(1)));
    for (final id in order) {
      work.add('${dir.path}/restored_$id.jpg');
    }
    // The ID card and the diploma come back too (kept private).
    final papers = <String, String>{};
    for (final kind in ['cin', 'diploma']) {
      final doc = (await _db.doc('providers/$uid/private/$kind').get()).data();
      if (doc == null) continue;
      final file = File('${dir.path}/restored_$kind.jpg');
      await file.writeAsBytes(base64Decode(doc['data'] as String));
      papers[kind] = file.path;
    }
    return ProviderProfile.fromJson({
      ...d,
      'cinPhoto': papers['cin'],
      'certificatePath': papers['diploma'],
      'photoPath': profile,
      'workPhotos': work,
      'privacyAccepted': true,
    });
  }

  @override
  Future<PhoneState> phoneState(String phone, UserRole role) async {
    // Reading the claims needs an identity, even before the password.
    if (_auth.currentUser == null) await _auth.signInAnonymously();
    final claim = await _db.doc('phones/${role.name}_$phone').get();
    return claim.exists ? PhoneState.taken : PhoneState.free;
  }

  @override
  Future<void> pushProvider(String phone, ProviderProfile p) async {
    final doc = _db.doc('providers/$_uid');
    final data = <String, Object?>{
      'name': p.name,
      'categoryId': p.categoryId,
      'governorate': p.governorate,
      'city': p.city,
      'years': p.years,
      'services': p.services,
      'areas': p.areas,
      'shops': [for (final s in p.shops) s.toJson()],
      'days': p.days,
      'slots': p.slots,
      'emergency': p.emergency,
      'priceFrom': p.priceFrom,
      'description': p.description,
      'whatsapp': p.whatsapp,
      // Clients need it to call: it is public by design.
      'phone': phone,
      'available': p.available,
      'busy': p.busy,
      'hasCertificate': p.hasCertificate,
      'saved': p.saved,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if ((await doc.get()).exists) {
      // Verification, suspension and rating are never sent: the rules refuse them.
      await doc.update(data);
    } else {
      await doc.set({
        ...data,
        'verification': 'pending',
        'suspended': false,
        'ratingAvg': 0,
        'ratingCount': 0,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  @override
  Future<void> pushDocument(String kind, String path) async {
    final bytes = await File(path).readAsBytes();
    final doc = _db.doc('providers/$_uid/private/$kind');
    // The same picture is not sent twice.
    final sig = '${bytes.length}';
    final old = await doc.get();
    if (old.exists && old.data()?['sig'] == sig) return;
    final data = shrinkPicture(bytes);
    await doc.set({
      'data': base64Encode(data),
      'mime': 'image/jpeg',
      'sig': sig,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    // A new document after a refusal sends the profile back to review.
    final p = await _db.doc('providers/$_uid').get();
    if (p.data()?['verification'] == 'rejected') {
      await p.reference.update({'verification': 'pending'});
    }
  }

  @override
  Future<void> syncPhotos(String? profile, List<String> work) async {
    final col = _db.collection('providers/$_uid/photos');
    final wanted = {
      'profile': ?profile,
      for (var i = 0; i < work.length; i++) 'w$i': work[i],
    };
    final stored = {
      for (final d in (await col.get()).docs) d.id: d.data()['sig'],
    };
    for (final e in wanted.entries) {
      final bytes = await File(e.value).readAsBytes();
      // size + a sample of the bytes: an unchanged picture is not sent again.
      final sig = '${bytes.length}-${Object.hashAll(bytes.take(4096))}';
      if (stored[e.key] == sig) continue;
      await col.doc(e.key).set({
        'data': base64Encode(shrinkPicture(bytes)),
        'mime': 'image/jpeg',
        'sig': sig,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
    for (final id in stored.keys.where((id) => !wanted.containsKey(id))) {
      await col.doc(id).delete();
    }
  }

  @override
  Future<void> pushContact(String providerUid, ContactKind kind) async {
    await _db.doc('contacts/${_uid}_$providerUid').set({
      'clientId': _uid,
      'providerId': providerUid,
      'kind': kind.name,
      'at': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<({VerificationStatus status, int weekContacts})?> fetchMine() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;
    final d = (await _db.doc('providers/$uid').get()).data();
    if (d == null) return null;
    final since = DateTime.now().subtract(const Duration(days: 7));
    // shortcut: one document per client and provider (the last contact), counted here.
    final contacts = await _db
        .collection('contacts')
        .where('providerId', isEqualTo: uid)
        .limit(500)
        .get();
    return (
      status:
          VerificationStatus.values.asNameMap()[d['verification']] ??
          VerificationStatus.pending,
      weekContacts: contacts.docs
          .where(
            (c) =>
                (c.data()['at'] as Timestamp?)?.toDate().isAfter(since) ??
                false,
          )
          .length,
    );
  }

  @override
  Future<Artisan?> fetchProvider(String uid) async {
    final d = (await _db.doc('providers/$uid').get()).data();
    final public =
        d != null &&
        d['saved'] == true &&
        d['suspended'] == false &&
        d['verification'] == 'verified';
    return public ? artisanFromCloud(uid, d) : null;
  }

  @override
  Future<List<Artisan>> fetchProviders() async {
    // The rules only allow queries that repeat their own conditions.
    final snap = await _db
        .collection('providers')
        .where('saved', isEqualTo: true)
        .where('suspended', isEqualTo: false)
        .where('verification', isEqualTo: 'verified')
        .limit(100)
        .get();
    // My own profile is not repeated: the copy on the phone shows it in client mode.
    final mine = _auth.currentUser?.uid;
    return [
      for (final d in snap.docs)
        if (d.id != mine) artisanFromCloud(d.id, d.data()),
    ];
  }

  @override
  Future<void> deleteMine(UserRole role) async {
    final user = _auth.currentUser;
    if (user == null) return;
    final table = role == UserRole.client ? 'clients' : 'providers';
    final phone = (await _db.doc('$table/${user.uid}').get()).data()?['phone'];
    if (role == UserRole.provider) {
      // The ID and diploma pictures are separate documents: delete them too.
      for (final kind in ['cin', 'diploma']) {
        await _db.doc('providers/${user.uid}/private/$kind').delete();
      }
      final photos = await _db.collection('providers/${user.uid}/photos').get();
      for (final d in photos.docs) {
        await d.reference.delete();
      }
    }
    await _db.doc('$table/${user.uid}').delete();
    if (phone != null) await _db.doc('phones/${role.name}_$phone').delete();
    // The identity goes only with the last of the two accounts.
    final other = role == UserRole.client ? UserRole.provider : UserRole.client;
    final left = phone == null
        ? null
        : (await _db.doc('phones/${other.name}_$phone').get()).data()?['uid'];
    if (left == user.uid) return;
    await user.delete();
  }
}

/// Reduces a picture to a JPEG small enough for one Firestore document
/// (the limit is 1 MB): 1280 px wide at most, then lower quality if needed.
/// shortcut: runs on the main thread (one picture, a second at most); move to
/// an isolate if it ever shows a hitch. Move to Storage when there are many.
Uint8List shrinkPicture(Uint8List bytes) {
  final src = img.decodeImage(bytes);
  if (src == null) throw const FormatException('Not a picture');
  var out = src.width > 1280 ? img.copyResize(src, width: 1280) : src;
  for (final quality in [80, 65, 50, 35]) {
    final jpg = img.encodeJpg(out, quality: quality);
    // base64 is a third bigger: keep the text under the 900 000 limit of the rules.
    if (jpg.length * 4 / 3 < 850000) return jpg;
  }
  out = img.copyResize(out, width: 800);
  return img.encodeJpg(out, quality: 50);
}

/// A provider document as the card shown to clients.
Artisan artisanFromCloud(String uid, Map<String, dynamic> d) {
  List<T> list<T>(String k) => [...?(d[k] as List?)?.cast<T>()];
  final name = d['name'] as String? ?? '';
  return Artisan(
    id: 'c_$uid',
    name: name,
    nameAr: name,
    categoryId: d['categoryId'] as String? ?? 'plomberie',
    governorate: d['governorate'] as String? ?? 'Tunis',
    // shortcut: the stored rating needs Cloud Functions (Blaze); stays 0 until then.
    rating: (d['ratingAvg'] as num?)?.toDouble() ?? 0,
    reviews: (d['ratingCount'] as num?)?.toInt() ?? 0,
    distanceKm: 1,
    experienceYears: (d['years'] as num?)?.toInt() ?? 0,
    phone: d['phone'] as String? ?? '',
    available: d['available'] as bool? ?? true,
    isNew: true,
    profileComplete: false,
    galleryCount: 0,
    services: list<String>('services'),
    city: d['city'] as String?,
    areas: list<String>('areas'),
    shops: [
      for (final s in list<Map<String, dynamic>>('shops'))
        ShopPlace.fromJson(s),
    ],
    days: list<num>('days').map((n) => n.toInt()).toList(),
    slots: list<String>('slots'),
    emergency: d['emergency'] as bool? ?? false,
    priceFrom: (d['priceFrom'] as num?)?.toInt() ?? 0,
    description: d['description'] as String? ?? '',
    whatsapp: d['whatsapp'] as String? ?? '',
    hasCertificate: d['hasCertificate'] as bool? ?? false,
    busy: list<String>('busy'),
    // The number is not checked by SMS yet (anonymous identity).
    phoneVerified: false,
  );
}
