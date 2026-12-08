import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:servigo/models/shop_place.dart';
import 'package:servigo/services/cloud_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servigo/data/mock_artisans.dart';
import 'package:servigo/data/pro_options.dart';
import 'package:servigo/l10n/strings.dart';
import 'package:servigo/models/account.dart';
import 'package:servigo/models/artisan.dart';
import 'package:servigo/utils/calendar.dart';
import 'package:servigo/models/review.dart';
import 'package:servigo/models/suggestion.dart';
import 'package:servigo/services/artisan_api.dart';
import 'package:servigo/services/auth_service.dart';
import 'package:servigo/services/suggestions.dart';
import 'package:servigo/state/app_state.dart';
import 'package:servigo/utils/open_now.dart';
import 'package:servigo/utils/validators.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_helpers.dart';

void main() {
  group('phone number', () {
    test('accepts a Tunisian mobile number', () {
      expect(phoneErrorKey('22 345 678'), isNull);
      expect(phoneErrorKey('98765432'), isNull);
    });

    test('explains what is wrong', () {
      expect(phoneErrorKey('0222345678'), 'phone_err_zero');
      expect(phoneErrorKey('2234'), 'phone_err_len');
      expect(phoneErrorKey('12345678'), 'phone_err_start');
    });

    test('is written with +216 and never shown in full', () {
      expect(formatPhone('22345678'), '+216 22 345 678');
      expect(maskPhone('22345678'), '+216 ** *** 678');
    });
  });

  group('AuthService (accounts on this phone)', () {
    test('a new number becomes an account with the chosen role', () {
      final auth = AuthService();
      final account = auth.signIn('22345678', role: UserRole.provider);
      expect(account.role, UserRole.provider);
      expect(auth.current?.phone, '22345678');
    });

    test(
      'one number has a client and a provider account, kept apart',
      () async {
        final auth = AuthService();
        auth.signIn('22345678', role: UserRole.provider);
        await auth.signOut();
        expect(auth.current, isNull);

        final client = auth.signIn('22345678', role: UserRole.client);
        expect(client.role, UserRole.client);
        expect(auth.accountFor('22345678', UserRole.provider), isNotNull);

        // Deleting one leaves the other.
        await auth.deleteAccount('22345678', UserRole.client);
        expect(auth.accountFor('22345678', UserRole.client), isNull);
        expect(auth.accountFor('22345678', UserRole.provider), isNotNull);
      },
    );

    test('a draft is signed in but not recorded until it is committed', () {
      final auth = AuthService();
      auth.signIn('22345678', role: UserRole.provider, draft: true);
      expect(auth.isDraft, isTrue);
      expect(auth.accountFor('22345678'), isNull);
      auth.commitDraft();
      expect(auth.isDraft, isFalse);
      expect(auth.accountFor('22345678', UserRole.provider), isNotNull);
    });

    test('the session and the accounts are kept on the phone', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      AuthService(prefs: prefs).signIn('22345678', role: UserRole.client);

      final reopened = AuthService(prefs: prefs);
      expect(reopened.current?.phone, '22345678');
      await reopened.signOut();
      expect(AuthService(prefs: prefs).current, isNull);
    });
  });

  group('password sign in', () {
    test(
      'wrong password refused, right one signs in, same number twice',
      () async {
        final cloud = FakeCloud();
        final state = testState(cloud: cloud);
        await state.signIn(
          '22345678',
          testPassword,
          role: UserRole.client,
          create: true,
        );
        await state.signOut();
        expect(cloud.signedOut, 1);
        await expectLater(
          state.signIn(
            '22345678',
            'nope-nope',
            role: UserRole.client,
            create: false,
          ),
          throwsA(
            isA<AuthException>().having((e) => e.key, 'key', 'password_wrong'),
          ),
        );
        expect(state.isSignedIn, isFalse);
        await state.signIn(
          '22345678',
          testPassword,
          role: UserRole.client,
          create: false,
        );
        expect(state.isSignedIn, isTrue);
        // the other account of the number must use the same password
        await state.signOut();
        await expectLater(
          state.signIn(
            '22345678',
            'other-pass',
            role: UserRole.provider,
            create: true,
          ),
          throwsA(
            isA<AuthException>().having((e) => e.key, 'key', 'password_exists'),
          ),
        );
      },
    );

    test(
      'a provider on a new phone gets the profile back before any save',
      () async {
        final saved = const ProviderProfile(
          name: 'Hédi',
          categoryId: 'plomberie',
          governorate: 'Tunis',
          saved: true,
          workPhotos: ['/restored_w0.jpg'],
        );
        final cloud = FakeCloud()
          ..restored = saved
          ..passwords['98765432'] = testPassword;
        final state = testState(cloud: cloud);
        await state.signIn(
          '98765432',
          testPassword,
          role: UserRole.provider,
          create: false,
        );
        expect(state.provider.name, 'Hédi');
        expect(state.provider.workPhotos, ['/restored_w0.jpg']);
        expect(state.auth.isDraft, isFalse);
      },
    );

    test(
      'a client on a new phone gets name, favorites and contacts back',
      () async {
        final cloud = FakeCloud()
          ..passwords['22345678'] = testPassword
          ..clientBackup = (
            firstName: 'Sami',
            lastName: 'Ben Ali',
            favorites: {'c_p1'},
            contacts: [
              ContactRecord(
                artisanId: 'c_p1',
                kind: ContactKind.call,
                at: DateTime(2026, 1, 2),
              ),
            ],
          );
        final state = testState(cloud: cloud);
        await state.signIn(
          '22345678',
          testPassword,
          role: UserRole.client,
          create: false,
        );
        expect(state.account!.fullName, 'Sami Ben Ali');
        expect(state.isFavorite('c_p1'), isTrue);
        // a new favorite goes to the database too
        state.toggleFavorite('c_p2');
        expect(cloud.favorited, ['p2:true']);
      },
    );

    test('the reviews of a provider of the database come from real clients', () async {
      final cloud = FakeCloud()
        ..providers = [
          const Artisan(
            id: 'c_p1',
            name: 'Hédi',
            nameAr: 'Hédi',
            categoryId: 'plomberie',
            governorate: 'Tunis',
            rating: 4.0,
            reviews: 9,
            distanceKm: 1,
            experienceYears: 3,
            phone: '29912345',
          ),
        ]
        ..reviews = [
          Review(
            id: 'r1',
            artisanId: 'c_p1',
            authorFr: 'Sami B.',
            authorAr: 'Sami B.',
            stars: 5,
            textFr: 'Parfait',
            textAr: 'Parfait',
          ),
          Review(
            id: 'r2',
            artisanId: 'c_p1',
            authorFr: 'Amel F.',
            authorAr: 'Amel F.',
            stars: 3,
            textFr: 'Correct',
            textAr: 'Correct',
          ),
        ];
      final state = testState(account: clientAccount(), cloud: cloud);
      final a = cloud.providers.single;
      // before the profile opens: the stored note
      expect(state.reviewCountOf(a), 9);
      await state.refreshArtisan('c_p1');
      // then only the real reviews, no invented example
      expect(state.reviewsFor(a).map((r) => r.authorFr), [
        'Sami B.',
        'Amel F.',
      ]);
      expect(state.reviewCountOf(a), 2);
      expect(state.ratingOf(a), 4.0);
      // a new review goes to the database with a short name (never the number)
      await state.contact(a, ContactKind.call, '');
      state.addReview('c_p1', stars: 4, text: 'Bien');
      await Future<void>.delayed(Duration.zero);
      expect(cloud.reviewed, ['p1:4:Client']);
    });

    test('an account left on the phone does not block a number the database no longer has', () async {
      final state = testState(
        account: clientAccount('44112447'),
        cloud: FakeCloud(),
      );
      // the database says "free" (it was wiped): the sign up is allowed
      expect(
        await state.checkPhone('44112447', UserRole.client, create: true),
        isNull,
      );
      await state.signOut();
      await state.signIn(
        '44112447',
        testPassword,
        role: UserRole.client,
        create: true,
        firstName: 'Neuf',
        lastName: 'Compte',
      );
      expect(state.account!.firstName, 'Neuf');
      // but a number the database knows is still refused
      final taken = testState(cloud: FakeCloud(phones: {'client_22345678'}));
      expect(
        await taken.checkPhone('22345678', UserRole.client, create: true),
        'phone_taken',
      );
    });

    test(
      'if the profile cannot be read, nobody is signed in (no empty save)',
      () async {
        final cloud = FakeCloud(failsRestore: true)
          ..passwords['98765432'] = testPassword;
        final state = testState(cloud: cloud);
        await expectLater(
          state.signIn(
            '98765432',
            testPassword,
            role: UserRole.provider,
            create: false,
          ),
          throwsA(isA<AuthException>()),
        );
        expect(state.isSignedIn, isFalse);
        expect(cloud.signedOut, 1);
      },
    );

    test(
      'a session the database lost is closed when the app reopens',
      () async {
        final cloud = FakeCloud(sessionOk: false);
        final state = testState(account: clientAccount(), cloud: cloud);
        await state.resumeCloud();
        expect(state.isSignedIn, isFalse);
      },
    );

    test('deleting an account asks the password again', () async {
      final cloud = FakeCloud();
      final state = testState(cloud: cloud);
      await state.signIn(
        '22345678',
        testPassword,
        role: UserRole.client,
        create: true,
      );
      await expectLater(
        state.confirmDeletion('wrong-one'),
        throwsA(isA<AuthException>()),
      );
      expect(state.isSignedIn, isTrue);
      await state.confirmDeletion(testPassword);
      expect(state.isSignedIn, isFalse);
      expect(cloud.deleted, 1);
    });
  });

  group('artisans list', () {
    test('Ben Arous plumbers, like the prototype (screen 5)', () {
      final list = filterArtisans(
        mockArtisans,
        categoryId: 'plomberie',
        governorate: 'Ben Arous',
      );
      expect(list.map((a) => a.name), [
        'Hédi Mejri',
        'Sami Toumi',
        'Nabil Haddad',
        'Mourad Kefi', // unavailable: greyed, at the bottom
      ]);
      expect(list.last.available, isFalse);
      expect(list[2].isNew, isTrue);
    });

    test('"Disponibles" hides the unavailable ones', () {
      final list = filterArtisans(
        mockArtisans,
        categoryId: 'plomberie',
        governorate: 'Ben Arous',
        onlyAvailable: true,
      );
      expect(list.length, 3);
      expect(list.every((a) => a.available), isTrue);
    });

    test('sorting by note puts the best first (available ones first)', () {
      final list = filterArtisans(
        mockArtisans,
        governorate: 'Ben Arous',
        sort: ArtisanSort.rating,
      );
      expect(list.first.rating, 4.9);
      final firstUnavailable = list.indexWhere((a) => !a.available);
      expect(list.skip(firstUnavailable).every((a) => !a.available), isTrue);
    });

    test('the search finds names in French and in Arabic, without accents', () {
      expect(filterArtisans(mockArtisans, query: 'hedi').map((a) => a.id), [
        'a01',
      ]);
      expect(filterArtisans(mockArtisans, query: 'الهادي').map((a) => a.id), [
        'a01',
      ]);
      expect(
        filterArtisans(mockArtisans, query: 'plombier').length,
        greaterThan(5),
      );
      expect(
        filterArtisans(mockArtisans, query: 'sousse').map((a) => a.governorate),
        everyElement('Sousse'),
      );
    });

    test('every example artisan has a phone that cannot ring anyone', () {
      expect(mockArtisans.every((a) => a.phone.startsWith('0000')), isTrue);
    });
  });

  group('suggestions', () {
    test('"plo" suggests Plomberie first', () {
      final s = buildSuggestions(
        'plo',
        lang: AppLang.fr,
        artisans: mockArtisans,
      );
      expect(s.first.text, 'Plomberie');
      expect(s.first.kind, SuggestionKind.trade);
    });

    test('accents and capitals do not matter', () {
      final s = buildSuggestions(
        'ELECTR',
        lang: AppLang.fr,
        artisans: mockArtisans,
      );
      expect(s.map((e) => e.text), contains('Électricité'));
    });

    test('suggestions follow the language', () {
      final s = buildSuggestions(
        'سب',
        lang: AppLang.ar,
        artisans: mockArtisans,
      );
      expect(s.map((e) => e.text), contains('السباكة'));
    });

    test('governorates and artisans are suggested too', () {
      final s = buildSuggestions(
        'ben',
        lang: AppLang.fr,
        artisans: mockArtisans,
      );
      expect(s.any((e) => e.kind == SuggestionKind.governorate), isTrue);
      final names = buildSuggestions(
        'hed',
        lang: AppLang.fr,
        artisans: mockArtisans,
      );
      expect(names.first.text, 'Hédi Mejri');
    });

    test('nothing is suggested for an empty text', () {
      expect(
        buildSuggestions('  ', lang: AppLang.fr, artisans: mockArtisans),
        isEmpty,
      );
    });
  });

  group('AppState', () {
    test('a review needs a contact started from the app', () async {
      final state = testState(account: clientAccount(), language: AppLang.fr);
      final hedi = state.artisanById('a01')!;

      state.addReview('a01', stars: 5);
      expect(state.hasReviewed('a01'), isFalse); // no contact yet

      final launcher = FakeLauncher();
      final withLauncher = testState(
        account: clientAccount(),
        language: AppLang.fr,
        launcher: launcher,
      );
      final ok = await withLauncher.contact(hedi, ContactKind.call, 'hello');
      expect(ok, isTrue);
      expect(launcher.calls, ['00000001']);
      expect(withLauncher.lastContact('a01')?.kind, ContactKind.call);

      final before = withLauncher.reviewCountOf(hedi);
      withLauncher.addReview(
        'a01',
        stars: 1,
        tags: const ['punctual'],
        text: 'Bien',
      );
      expect(withLauncher.hasReviewed('a01'), isTrue);
      expect(withLauncher.reviewCountOf(hedi), before + 1);
      // 47 reviews at 4.9 + one 1-star review
      expect(withLauncher.ratingOf(hedi), lessThan(4.9));
      expect(withLauncher.reviewsFor(hedi).first.mine, isTrue);
    });

    test('a failed call is recorded anyway', () async {
      final state = testState(
        account: clientAccount(),
        language: AppLang.fr,
        launcher: FakeLauncher(works: false),
      );
      final ok = await state.contact(
        state.artisanById('a02')!,
        ContactKind.whatsapp,
        'hello',
      );
      expect(ok, isFalse);
      expect(state.lastContact('a02'), isNotNull);
    });

    test('reports are kept', () {
      final state = testState(account: clientAccount(), language: AppLang.fr);
      state.addReport('a04', 'price', ' Il a demandé 120 DT ');
      expect(state.reports.single.reason, 'price');
      expect(state.reports.single.details, 'Il a demandé 120 DT');
    });

    test('the gauge of the provider profile goes from 0 to 10', () {
      var p = const ProviderProfile();
      expect(p.points, 0);
      p = p.copyWith(
        name: 'Hédi',
        categoryId: 'plomberie',
        governorate: 'Ben Arous',
        years: 20,
        saved: true,
      );
      expect(p.points, 2);
      p = p.copyWith(services: ['leaks'], city: 'Radès');
      expect(p.points, 4);
      p = p.copyWith(
        days: [1, 2],
        slots: ['morning'],
        description: 'Plombier à Radès',
      );
      expect(p.points, 6);
      expect(p.isComplete, isFalse);
      expect(p.missingPhotos, 3);
      p = p.copyWith(photoPath: 'me.jpg', workPhotos: ['a', 'b', 'c']);
      expect(p.points, 10);
      expect(p.isComplete, isTrue);
    });

    test('the professional details are saved and shown to clients', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final launcher = FakeLauncher();
      AppState open() => AppState(
        prefs: prefs,
        api: const ArtisanApi(delay: Duration.zero),
        auth: AuthService(prefs: prefs),
        launcher: launcher,
      );
      final state = open();
      await state.signIn(
        '98765432',
        testPassword,
        role: UserRole.provider,
        create: true,
      );
      state.saveProvider(
        name: 'Nour Trabelsi',
        categoryId: 'plomberie',
        governorate: 'Ben Arous',
        years: 0,
        services: ['heater'],
        city: 'Radès',
        areas: ['Mégrine'],
        shops: const [ShopPlace(text: 'Rue de la Gare')],
        days: [1, 6],
        slots: ['evening'],
        emergency: true,
        priceFrom: 40,
        description: 'Chauffe-eau',
        whatsapp: '22111222',
      );
      state.setCertificate('diploma.jpg');
      state.setVerification(VerificationStatus.verified);

      final me = open().myArtisan!;
      expect(me.services, ['heater']);
      expect(me.city, 'Radès');
      expect(me.areas, ['Mégrine']);
      expect(me.shops.single.text, 'Rue de la Gare');
      expect(me.days, [1, 6]);
      expect(me.slots, ['evening']);
      expect(me.emergency, isTrue);
      expect(me.priceFrom, 40);
      expect(me.hasCertificate, isTrue);
      expect(me.whatsappNumber, '22111222');
      expect(me.phone, '98765432');

      // WhatsApp uses its own number, the call keeps the verified one.
      await state.contact(state.myArtisan!, ContactKind.whatsapp, '');
      await state.contact(state.myArtisan!, ContactKind.call, '');
      expect(launcher.messages, ['22111222']);
      expect(launcher.calls, ['98765432']);

      // Clients can search by city and by service.
      final found = filterArtisans(state.allArtisans, query: 'radès');
      expect(found.map((a) => a.id), contains(me.id));
    });

    test('reopening keeps the user signed in, on the home screen, with the profile', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      AppState open() => AppState(
        prefs: prefs,
        auth: AuthService(prefs: prefs),
      );
      final first = open();
      first.setLanguage(AppLang.fr);
      await first.signIn(
        '98765432',
        testPassword,
        role: UserRole.provider,
        create: true,
      );
      first.saveProvider(
        name: 'Nour Trabelsi',
        categoryId: 'plomberie',
        governorate: 'Ben Arous',
        years: 2,
      );

      final again = open();
      expect(again.languageChosen, isTrue);
      expect(again.isSignedIn, isTrue);
      expect(again.provider.saved, isTrue);
      expect(again.provider.name, 'Nour Trabelsi');
    });

    test(
      'a number has one account per role: create refuses a used one',
      () async {
        const client = UserRole.client;
        const pro = UserRole.provider;
        final state = testState(cloud: FakeCloud(phones: {'client_55111222'}));
        expect(
          await state.checkPhone('55111222', client, create: true),
          'phone_taken',
        );
        // The same number can still get the other kind of account.
        expect(await state.checkPhone('55111222', pro, create: true), isNull);
        expect(
          await state.checkPhone('55111223', client, create: true),
          isNull,
        );
        // Sign in: an unknown number is refused, a known one is accepted.
        expect(
          await state.checkPhone('55111223', client, create: false),
          'phone_unknown',
        );
        expect(
          await state.checkPhone('55111222', client, create: false),
          isNull,
        );
        // An account known on this phone cannot be created again.
        final known = testState(account: clientAccount('22345678'));
        expect(
          await known.checkPhone('22345678', client, create: true),
          'phone_taken',
        );
        expect(
          await known.checkPhone('22345678', client, create: false),
          isNull,
        );
        expect(await known.checkPhone('22345678', pro, create: true), isNull);
        // No connection: creating is refused (cannot check), signing in works.
        final offline = testState(
          account: clientAccount('22345678'),
          cloud: FakeCloud(fails: true),
        );
        expect(
          await offline.checkPhone('22345679', client, create: true),
          'phone_offline',
        );
        expect(
          await offline.checkPhone('22345678', client, create: false),
          isNull,
        );
      },
    );

    test('every example artisan has services and a city', () {
      for (final a in mockArtisans) {
        final full = withExampleDetails(a);
        expect(full.services, isNotEmpty, reason: a.id);
        expect(full.city, isNotNull, reason: a.id);
      }
    });

    test('every governorate has cities', () {
      expect(
        citiesByGovernorate.keys.toSet(),
        tunisianGovernorates.keys.toSet(),
      );
    });

    test('a saved provider appears in the list of artisans', () {
      final state = testState(account: providerAccount(), language: AppLang.fr);
      expect(state.myArtisan, isNull); // nothing saved yet
      state.saveProvider(
        name: 'Nour Trabelsi',
        categoryId: 'electricite',
        governorate: 'Ariana',
        years: 4,
      );
      // Clients do not see it before the admin verifies it.
      expect(state.allArtisans.any((a) => a.id.startsWith('p_')), isFalse);
      state.setVerification(VerificationStatus.verified);
      final me = state.allArtisans.last;
      expect(me.name, 'Nour Trabelsi');
      expect(me.isNew, isTrue);
      expect(me.available, isTrue);

      state.setAvailable(false);
      expect(state.artisanById(me.id)!.available, isFalse);
    });

    test('everything is saved on the phone', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final launcher = FakeLauncher();
      final state = AppState(
        prefs: prefs,
        api: const ArtisanApi(delay: Duration.zero),
        auth: AuthService(prefs: prefs),
        launcher: launcher,
        examples: mockArtisans,
      );
      state.setLanguage(AppLang.ar);
      state.setGovernorate('Sfax');
      await state.signIn(
        '22345678',
        testPassword,
        role: UserRole.client,
        create: true,
      );
      await state.contact(state.artisanById('a01')!, ContactKind.call, '');
      state.addReview('a01', stars: 4, text: 'جيد');
      state.addReport('a04', 'absent', '');

      final reopened = AppState(
        prefs: prefs,
        api: const ArtisanApi(delay: Duration.zero),
        launcher: launcher,
        examples: mockArtisans,
      );
      expect(reopened.lang, AppLang.ar);
      expect(reopened.languageChosen, isTrue);
      expect(reopened.governorate, 'Sfax');
      expect(reopened.isSignedIn, isTrue);
      expect(reopened.role, UserRole.client);
      expect(reopened.lastContact('a01'), isNotNull);
      expect(reopened.hasReviewed('a01'), isTrue);
      expect(reopened.reports.length, 1);
    });
  });

  group('texts', () {
    test('every French text has an Arabic one', () {
      // Touch a few keys of each screen in both languages.
      for (final key in [
        'tagline',
        'phone_q',
        'password_enter',
        'hello',
        'top_rated',
        'realisations',
        'how_went',
        'report_title',
        'thanks',
        'pro_profile',
        'i_available',
        'sign_out',
        'trade_plomberie',
        'job_peinture',
      ]) {
        expect(Strings.get(AppLang.fr, key), isNot(key));
        expect(Strings.get(AppLang.ar, key), isNot(key));
        expect(
          Strings.get(AppLang.ar, key),
          isNot(Strings.get(AppLang.fr, key)),
          reason: key,
        );
      }
    });

    test('blanks are filled', () {
      expect(Strings.get(AppLang.fr, 'km', {'n': '1,2'}), '1,2 km');
      expect(Strings.get(AppLang.ar, 'data_photos', {'n': '7'}), contains('7'));
    });
  });

  group('provider photos and account', () {
    test(
      'any work photo can be removed; the policy and the check are saved',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        AppState open() => AppState(
          prefs: prefs,
          api: const ArtisanApi(delay: Duration.zero),
          auth: AuthService(prefs: prefs),
        );
        final state = open();
        await state.signIn(
          '98765432',
          testPassword,
          role: UserRole.provider,
          create: true,
        );
        state.saveProvider(
          name: 'Nour',
          categoryId: 'plomberie',
          governorate: 'Tunis',
          years: 1,
        );
        state.addWorkPhotos(['a.jpg', 'b.jpg', 'c.jpg']);
        state.removeWorkPhoto(1);
        state.removeWorkPhoto(9); // out of range: ignored
        state.acceptPrivacy();

        final again = open().provider;
        expect(again.workPhotos, ['a.jpg', 'c.jpg']);
        expect(again.privacyAccepted, isTrue);
        expect(again.verification, VerificationStatus.pending);
      },
    );

    test('several workshops, each an address or a link, survive a restart', () {
      final state = testState(account: providerAccount());
      void save(List<ShopPlace> shops) => state.saveProvider(
        name: 'Ali',
        categoryId: 'plomberie',
        governorate: 'Ben Arous',
        years: 3,
        shops: shops,
      );

      save(const [
        ShopPlace(text: 'Rue 1', lat: 36.8, lng: 10.2),
        ShopPlace(link: 'https://maps.app.goo.gl/abc'),
      ]);
      expect(state.provider.hasShop, isTrue);
      final again = ProviderProfile.fromJson(state.provider.toJson());
      expect(again.shops.length, 2);
      expect(again.shops[0].hasPin, isTrue);
      expect(again.shops[1].isLinkOnly, isTrue);
      expect(state.myArtisan!.shops.length, 2);

      // Profiles saved before (one address, pin and link) become one workshop.
      final old = ProviderProfile.fromJson({
        ...state.provider.toJson(),
        'shops': null,
        'shopAddress': 'Rue 9',
        'shopLat': 1.5,
        'shopLng': 2.5,
        'mapsLink': 'https://maps.app.goo.gl/old',
      });
      expect(old.shops.single.text, 'Rue 9');
      expect(old.shops.single.link, 'https://maps.app.goo.gl/old');
      expect(old.shops.single.hasPin, isTrue);

      save(const []);
      expect(state.provider.hasShop, isFalse);
      expect(state.myArtisan!.shops, isEmpty);
    });

    test('deleting the account removes the profile and the sign in', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      AppState open() => AppState(
        prefs: prefs,
        api: const ArtisanApi(delay: Duration.zero),
        auth: AuthService(prefs: prefs),
      );
      final state = open();
      await state.signIn(
        '98765432',
        testPassword,
        role: UserRole.provider,
        create: true,
      );
      state.setCinPhoto('missing-cin.jpg'); // the file does not exist: no crash
      await state.deleteAccount();

      expect(state.isSignedIn, isFalse);
      final again = open();
      expect(again.auth.accountFor('98765432'), isNull);
      expect(again.provider.cinPhoto, isNull);
    });
  });

  test('only Google Maps links are accepted', () {
    expect(isMapsLink('https://maps.app.goo.gl/AbC123'), isTrue);
    expect(isMapsLink('https://www.google.com/maps/place/Atelier'), isTrue);
    expect(isMapsLink('https://goo.gl/maps/xyz'), isTrue);
    expect(isMapsLink('http://maps.app.goo.gl/AbC123'), isFalse); // not https
    expect(isMapsLink('https://evil.example/maps/x'), isFalse);
    expect(isMapsLink('https://google.com.evil.example/maps/x'), isFalse);
    expect(isMapsLink('https://www.google.com/search?q=x'), isFalse);
    expect(isMapsLink('not a link'), isFalse);
  });

  test('favorites are kept per phone number', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    AppState make(String phone) => AppState(
      api: const ArtisanApi(delay: Duration.zero),
      prefs: prefs,
      auth: AuthService(),
      examples: mockArtisans,
      existingAccount: Account(
        phone: phone,
        role: UserRole.client,
        createdAt: DateTime(2026),
      ),
    );

    final a = make('22345678')..toggleFavorite('a01');
    expect(a.favoriteArtisans.map((x) => x.id), ['a01']);
    // Same phone, new start: still there. Another phone: nothing.
    expect(make('22345678').isFavorite('a01'), isTrue);
    expect(make('55111222').isFavorite('a01'), isFalse);

    await a.deleteAccount();
    expect(prefs.getStringList('favorites_22345678'), isNull);
  });

  group('shared database', () {
    const other = Artisan(
      id: 'c_other',
      name: 'Karim Ben Salah',
      nameAr: 'Karim Ben Salah',
      categoryId: 'plomberie',
      governorate: 'Tunis',
      rating: 0,
      reviews: 0,
      distanceKm: 1,
      experienceYears: 5,
      phone: '55123456',
      phoneVerified: false,
    );

    test(
      'signing in connects, publishes the profile and loads the others',
      () async {
        final cloud = FakeCloud(providers: [other]);
        final state = testState(account: providerAccount(), cloud: cloud);
        state.saveProvider(
          name: 'Ali',
          categoryId: 'plomberie',
          governorate: 'Ben Arous',
          years: 3,
        );
        await pumpEventQueue();
        // Saving publishes it, and the providers of other phones show up.
        expect(cloud.pushed.single.name, 'Ali');
        expect(state.allArtisans.any((a) => a.id == 'c_other'), isTrue);
        expect(state.cloudFailed, isFalse);

        // A new sign in connects again with the same number.
        await state.signOut();
        cloud.passwords['98765432'] = testPassword;
        await state.signIn(
          '98765432',
          testPassword,
          role: UserRole.provider,
          create: false,
        );
        await pumpEventQueue();
        expect(cloud.signedIn, ['98765432']);
        expect(cloud.pushed.length, 2);
      },
    );

    test('a database that fails never breaks the app', () async {
      final state = testState(
        account: providerAccount(),
        cloud: FakeCloud(fails: true),
      );
      state.saveProvider(
        name: 'Ali',
        categoryId: 'plomberie',
        governorate: 'Ben Arous',
        years: 3,
      );
      await pumpEventQueue();
      // Saved on the phone anyway; the failure is known.
      expect(state.provider.saved, isTrue);
      expect(state.myArtisan, isNotNull);
      expect(state.cloudFailed, isTrue);
    });

    test(
      'the CIN and the diploma are sent once the profile is saved',
      () async {
        final cloud = FakeCloud();
        final state = testState(account: providerAccount(), cloud: cloud);
        // Chosen before the first save: nothing is sent yet.
        state.setCinPhoto('cin.jpg');
        await pumpEventQueue();
        expect(cloud.documents, isEmpty);

        state.saveProvider(
          name: 'Ali',
          categoryId: 'plomberie',
          governorate: 'Ben Arous',
          years: 3,
        );
        await pumpEventQueue();
        expect(cloud.documents, ['cin:cin.jpg']);

        // Chosen after: sent at once.
        state.setCertificate('diploma.jpg');
        await pumpEventQueue();
        expect(cloud.documents, ['cin:cin.jpg', 'diploma:diploma.jpg']);
      },
    );

    test('a picture is reduced to fit one database document', () {
      // A big noisy picture, like a phone photo.
      final big = img.Image(width: 3000, height: 2000);
      for (var y = 0; y < big.height; y += 1) {
        for (var x = 0; x < big.width; x += 1) {
          big.setPixelRgb(x, y, (x * 7) % 256, (y * 13) % 256, (x ^ y) % 256);
        }
      }
      final jpg = shrinkPicture(img.encodeJpg(big, quality: 95));
      expect(jpg.length * 4 / 3, lessThan(900000));
      expect(img.decodeJpg(jpg)!.width, lessThanOrEqualTo(1280));
      expect(
        () => shrinkPicture(Uint8List.fromList([1, 2, 3])),
        throwsFormatException,
      );
    });

    test('deleting the account also deletes it from the database', () async {
      final cloud = FakeCloud();
      final state = testState(account: providerAccount(), cloud: cloud);
      await state.deleteAccount();
      expect(cloud.deleted, 1);
    });

    test('a provider of the database has no verified-number badge', () {
      expect(other.phoneVerified, isFalse);
      expect(withExampleDetails(mockArtisans.first).phoneVerified, isTrue);
    });
  });

  group('open now', () {
    Artisan make({
      bool available = true,
      List<int> days = const [1, 2, 3, 4, 5],
      List<String> slots = const ['morning', 'evening'],
    }) => Artisan(
      id: 'x',
      name: 'X',
      nameAr: 'X',
      categoryId: 'plomberie',
      governorate: 'Tunis',
      rating: 4,
      reviews: 1,
      distanceKm: 1,
      experienceYears: 1,
      phone: '22222222',
      available: available,
      days: days,
      slots: slots,
    );

    test('needs the day, the part of the day and the availability', () {
      final monday10 = DateTime(2026, 1, 5, 10);
      expect(isOpenAt(make(), monday10), isTrue);
      expect(
        isOpenAt(make(), DateTime(2026, 1, 5, 14)),
        isFalse,
      ); // afternoon not chosen
      expect(isOpenAt(make(), DateTime(2026, 1, 5, 18)), isTrue); // evening
      expect(isOpenAt(make(), DateTime(2026, 1, 5, 23)), isFalse); // too late
      expect(isOpenAt(make(), DateTime(2026, 1, 3, 10)), isFalse); // Saturday
      expect(isOpenAt(make(available: false), monday10), isFalse);
      expect(isOpenAt(make(days: const []), monday10), isFalse);
    });
  });

  test(
    'switching: a missing account is created, a deleted one stays apart',
    () async {
      final state = AppState(
        api: const ArtisanApi(delay: Duration.zero),
        auth: AuthService(),
      );
      await state.signIn(
        '98765432',
        testPassword,
        role: UserRole.provider,
        create: true,
      );
      state.saveProvider(
        name: 'Nour',
        categoryId: 'plomberie',
        governorate: 'Tunis',
        years: 1,
      );
      expect(state.hasOtherAccount, isFalse);

      state.switchMode(
        firstName: 'Nour',
        lastName: 'B',
      ); // provider -> client: created with its name
      expect(state.role, UserRole.client);
      expect(state.hasOtherAccount, isTrue);
      expect(state.account!.fullName, 'Nour B');
      state.switchMode();
      expect(state.role, UserRole.provider);

      // Deleting the provider account keeps the client one.
      await state.confirmDeletion(testPassword);
      expect(state.isSignedIn, isFalse);
      await state.signIn(
        '98765432',
        testPassword,
        role: UserRole.client,
        create: true,
      );
      expect(state.hasOtherAccount, isFalse);
    },
  );

  test('a provider account exists only once the profile is saved', () async {
    final cloud = FakeCloud();
    final state = AppState(
      api: const ArtisanApi(delay: Duration.zero),
      auth: AuthService(),
      cloud: cloud,
    );
    await state.signIn(
      '25252525',
      testPassword,
      create: true,
      role: UserRole.client,
      firstName: 'Sami',
      lastName: 'Ben Ali',
    );
    state.switchMode(); // "become a provider": the form opens
    expect(state.role, UserRole.provider);
    expect(state.auth.accountFor('25252525', UserRole.provider), isNull);

    // Signing out without saving records nothing: the number is still free.
    await state.signOut();
    expect(
      await state.checkPhone('25252525', UserRole.provider, create: true),
      isNull,
    );
    await state.signIn(
      '25252525',
      testPassword,
      role: UserRole.client,
      create: true,
    );
    state.switchMode();
    state.saveProvider(
      name: 'Sami B.',
      categoryId: 'plomberie',
      governorate: 'Tunis',
      years: 2,
    );
    expect(state.auth.accountFor('25252525', UserRole.provider), isNotNull);
    expect(state.role, UserRole.provider);
    await state.signOut();
    expect(
      await state.checkPhone('25252525', UserRole.provider, create: true),
      'phone_taken',
    );
  });

  test('a provider signing up from the first page is recorded only at the first save', () async {
    final cloud = FakeCloud();
    final state = AppState(
      api: const ArtisanApi(delay: Duration.zero),
      auth: AuthService(),
      cloud: cloud,
    );
    await state.signIn(
      '25252525',
      testPassword,
      role: UserRole.provider,
      create: true,
    );
    expect(state.isSignedIn, isTrue);
    expect(state.auth.accountFor('25252525', UserRole.provider), isNull);
    expect(cloud.signedIn, isEmpty); // nothing sent to the database

    // Cancelling records nothing: the number can still be used.
    await state.signOut();
    expect(
      await state.checkPhone('25252525', UserRole.provider, create: true),
      isNull,
    );
    await state.signIn(
      '25252525',
      testPassword,
      role: UserRole.provider,
      create: true,
    );
    state.saveProvider(
      name: 'Sami B.',
      categoryId: 'plomberie',
      governorate: 'Tunis',
      years: 2,
    );
    expect(state.auth.accountFor('25252525', UserRole.provider), isNotNull);
    await Future<void>.delayed(Duration.zero);
    expect(cloud.signedIn, ['25252525']);
    expect(cloud.pushed, isNotEmpty);
    await state.signOut();
    expect(
      await state.checkPhone('25252525', UserRole.provider, create: true),
      'phone_taken',
    );
  });

  test('the photos of the profile follow the database', () async {
    final cloud = FakeCloud();
    final state = testState(account: providerAccount(), cloud: cloud);
    // Before the first save nothing is sent.
    state.setProfilePhoto('me.jpg');
    expect(cloud.photoProfile, isNull);
    state.saveProvider(
      name: 'Ali',
      categoryId: 'plomberie',
      governorate: 'Tunis',
      years: 2,
    );
    await Future<void>.delayed(Duration.zero);
    state.addWorkPhotos(['a.jpg', 'b.jpg']);
    state.removeWorkPhoto(0);
    await Future<void>.delayed(Duration.zero);
    expect(cloud.photoProfile, 'me.jpg');
    expect(cloud.photoWork, ['b.jpg']);
  });

  group('free today, real stats, verification', () {
    Artisan pro({List<String> busy = const [], bool available = true}) =>
        Artisan(
          id: 'c_p',
          name: 'N',
          nameAr: 'N',
          categoryId: 'plomberie',
          governorate: 'Tunis',
          rating: 0,
          reviews: 0,
          distanceKm: 1,
          experienceYears: 1,
          phone: '98765432',
          available: available,
          days: const [1, 2, 3, 4, 5],
          busy: busy,
        );

    test('free today: works today and has an hour left', () {
      final tuesday = DateTime(2026, 1, 6, 10); // 10:00
      expect(isFreeToday(pro(), tuesday), isTrue);
      expect(isFreeToday(pro(), DateTime(2026, 1, 4, 10)), isFalse); // Sunday
      expect(isFreeToday(pro(available: false), tuesday), isFalse);
      expect(isFreeToday(pro(), DateTime(2026, 1, 6, 19, 30)), isFalse); // late
      final allBusy = [for (final h in calendarHours) hourKey(tuesday, h)];
      expect(isFreeToday(pro(busy: allBusy), tuesday), isFalse);
      // the filter uses it
      final list = filterArtisans(
        [pro(), pro(busy: allBusy)],
        onlyAvailable: true,
        freeOn: tuesday,
      );
      expect(list.length, 1);
    });

    test(
      'a contact goes to the database; stats and status come back',
      () async {
        final cloud = FakeCloud()
          ..mineStatus = VerificationStatus.verified
          ..mineWeekContacts = 3;
        final client = testState(account: clientAccount(), cloud: cloud);
        await client.contact(pro(), ContactKind.call, '');
        expect(cloud.contacted, ['p:call']);

        final provider = testState(account: providerAccount(), cloud: cloud);
        provider.saveProvider(
          name: 'Ali',
          categoryId: 'plomberie',
          governorate: 'Tunis',
          years: 2,
        );
        expect(provider.provider.verification, VerificationStatus.pending);
        await provider.refreshCloud();
        expect(provider.provider.verification, VerificationStatus.verified);
        expect(provider.weekContacts, 3);
      },
    );
  });
}
