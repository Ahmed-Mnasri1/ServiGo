import 'package:servigo/models/shop_place.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servigo/l10n/strings.dart';
import 'package:servigo/models/account.dart';
import 'package:servigo/models/artisan.dart';
import 'package:servigo/screens/artisan_profile_screen.dart';

import 'package:servigo/screens/provider_profile_form.dart';

import 'test_helpers.dart';

/// Walks through the screens of the prototype of week 3.
void main() {
  Future<void> signUp(
    WidgetTester tester, {
    String phone = '22345678',
    bool provider = false,
  }) async {
    await tester.tap(find.byKey(const Key('create-account')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('phone-field')), phone);
    await tester.pump();
    if (provider) {
      await tester.tap(find.byKey(const Key('role-provider')));
      await tester.pump();
    }
    await tester.tap(find.byKey(const Key('get-code')));
    await tester.pumpAndSettle();
    if (!provider) {
      await tester.enterText(find.byKey(const Key('first-name')), 'Sami');
      await tester.enterText(find.byKey(const Key('last-name')), 'Ben Ali');
    }
    await tester.enterText(
      find.byKey(const Key('password-field')),
      testPassword,
    );
    await tester.enterText(
      find.byKey(const Key('password2-field')),
      testPassword,
    );
    if (!provider) {
      await tester.ensureVisible(find.byKey(const Key('signup-privacy-check')));
      await tester.tap(find.byKey(const Key('signup-privacy-check')));
      await tester.pump();
    }
    await tester.ensureVisible(find.byKey(const Key('validate-password')));
    await tester.tap(find.byKey(const Key('validate-password')));
    await tester.pumpAndSettle();
  }

  testWidgets('1 · Langue is the first screen, then 2 · Inscription', (
    tester,
  ) async {
    final state = testState();
    await pumpApp(tester, state);

    expect(find.text('Choisissez votre langue · اختر لغتك'), findsOneWidget);
    expect(find.text('العربية'), findsOneWidget);
    expect(find.text('Français'), findsOneWidget);

    await tester.tap(find.byKey(const Key('language-fr')));
    await tester.pumpAndSettle();
    expect(find.text('Se connecter'), findsOneWidget);
    await tester.tap(find.byKey(const Key('create-account')));
    await tester.pumpAndSettle();
    expect(find.text('Quel est votre numéro ?'), findsOneWidget);
    expect(find.text('Étape 1 sur 2'), findsOneWidget);
    expect(find.text('Je cherche un professionnel'), findsOneWidget);
    expect(find.text('Je suis un professionnel'), findsOneWidget);
  });

  testWidgets('the phone number is checked while the user types', (
    tester,
  ) async {
    await pumpApp(tester, testState(language: AppLang.fr));
    await tester.tap(find.byKey(const Key('create-account')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('phone-field')), '1234');
    await tester.tap(find.byKey(const Key('get-code')));
    await tester.pumpAndSettle();
    expect(find.text('Entrez les 8 chiffres de votre numéro.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('phone-field')), '12345678');
    await tester.pump();
    await tester.tap(find.byKey(const Key('get-code')));
    await tester.pumpAndSettle();
    expect(
      find.text('Un numéro mobile tunisien commence par 2, 4, 5 ou 9.'),
      findsOneWidget,
    );
    // The number is written "22 345 678" while typing.
    await tester.enterText(find.byKey(const Key('phone-field')), '22345678');
    await tester.pump();
    final field = tester.widget<TextField>(
      find.byKey(const Key('phone-field')),
    );
    expect(field.controller!.text, '22 345 678');
  });

  testWidgets('3 · every field is checked together, then the app opens', (
    tester,
  ) async {
    final state = testState(language: AppLang.fr);
    await pumpApp(tester, state);
    await tester.tap(find.byKey(const Key('create-account')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('phone-field')), '22345678');
    await tester.pump();
    await tester.tap(find.byKey(const Key('get-code')));
    await tester.pumpAndSettle();

    expect(find.text('Choisissez un mot de passe'), findsOneWidget);
    expect(find.textContaining('+216 22 345 678'), findsOneWidget);

    // Nothing filled: the names and the password are flagged together.
    await tester.tap(find.byKey(const Key('validate-password')));
    await tester.pumpAndSettle();
    expect(find.text('Ce champ est obligatoire.'), findsNothing);
    expect(find.text('Entrez votre nom.'), findsNWidgets(2));
    expect(find.text('Au moins 6 caractères.'), findsOneWidget);
    expect(
      find.text('Vous devez accepter la politique de confidentialité.'),
      findsOneWidget,
    );
    expect(state.isSignedIn, isFalse);

    // The order does not matter: password first, names after.
    await tester.enterText(
      find.byKey(const Key('password-field')),
      testPassword,
    );
    await tester.enterText(
      find.byKey(const Key('password2-field')),
      'different',
    );
    await tester.tap(find.byKey(const Key('validate-password')));
    await tester.pumpAndSettle();
    expect(
      find.text('Les deux mots de passe sont différents.'),
      findsOneWidget,
    );
    expect(state.isSignedIn, isFalse);

    await tester.enterText(
      find.byKey(const Key('password2-field')),
      testPassword,
    );
    await tester.enterText(find.byKey(const Key('first-name')), 'S');
    await tester.enterText(find.byKey(const Key('last-name')), 'B');
    // Everything is right except the policy: no account.
    await tester.ensureVisible(find.byKey(const Key('validate-password')));
    await tester.tap(find.byKey(const Key('validate-password')));
    await tester.pumpAndSettle();
    expect(state.isSignedIn, isFalse);
    await tester.ensureVisible(find.byKey(const Key('signup-privacy-check')));
    await tester.tap(find.byKey(const Key('signup-privacy-check')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('validate-password')));
    await tester.tap(find.byKey(const Key('validate-password')));
    await tester.pumpAndSettle();
    expect(state.isSignedIn, isTrue);
    expect(state.account!.firstName, 'S');
    expect(find.text('Bonjour, de quoi avez-vous besoin ?'), findsOneWidget);
  });

  testWidgets('4 and 5 · home, trades, results with greyed artisan', (
    tester,
  ) async {
    await pumpApp(
      tester,
      testState(account: clientAccount(), language: AppLang.fr),
    );

    expect(find.text('Bonjour, de quoi avez-vous besoin ?'), findsOneWidget);
    expect(find.text('Ben Arous'), findsOneWidget);
    for (final t in [
      'Plomberie',
      'Électricité',
      'Climatisation',
      'Électroménager',
      'Menuiserie',
      'Peinture',
    ]) {
      expect(find.text(t), findsOneWidget);
    }
    expect(find.text('Bien notés près de vous'), findsOneWidget);
    expect(find.byKey(const Key('artisan-a01')), findsOneWidget);

    await tester.tap(find.byKey(const Key('category-plomberie')));
    await tester.pumpAndSettle();
    expect(find.text('Ben Arous · 4 prestataires'), findsOneWidget);
    for (final id in ['a01', 'a02', 'a03', 'a04']) {
      expect(find.byKey(Key('artisan-$id')), findsOneWidget);
    }
    expect(find.text('Nouveau'), findsOneWidget);
    expect(find.text('Indisponible'), findsOneWidget);

    // "Libres aujourd'hui" hides the greyed one.
    await tester.ensureVisible(find.byKey(const Key('filter-available')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('filter-available')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('artisan-a04')), findsNothing);
    // Only the ones free today stay (some may not work today).
    expect(find.text('Ben Arous · 4 prestataires'), findsNothing);
  });

  testWidgets('a governorate without artisan offers to widen the area', (
    tester,
  ) async {
    await pumpApp(
      tester,
      testState(account: clientAccount(), language: AppLang.fr),
    );
    await tester.tap(find.byKey(const Key('category-plomberie')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('filter-governorate')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('governorate-Bizerte')));
    await tester.pumpAndSettle();
    expect(find.text('Aucun prestataire à Bizerte'), findsOneWidget);

    await tester.tap(find.text('Élargir la zone'));
    await tester.pumpAndSettle();
    expect(find.text('Toute la Tunisie · 8 prestataires'), findsOneWidget);
  });

  testWidgets('search suggestions complete what the user types', (
    tester,
  ) async {
    await pumpApp(
      tester,
      testState(account: clientAccount(), language: AppLang.fr),
    );

    // Searching lives in the middle tab, not on the home screen.
    expect(find.byType(TextField), findsNothing);
    await tester.tap(find.byKey(const Key('nav-search')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'elec');
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('suggestion-trade-Électricité')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('suggestion-trade-Électricité')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('artisan-a07')), findsOneWidget);
  });

  testWidgets('the search icon searches what was typed', (tester) async {
    await pumpApp(
      tester,
      testState(account: clientAccount(), language: AppLang.fr),
    );

    // Free text, no suggestion touched: only the magnifier is pressed.
    await tester.tap(find.byKey(const Key('nav-search')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Mejri');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('search-submit')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('artisan-a01')), findsOneWidget);
  });

  testWidgets('6 · profile, call, 7 · review, 9 · confirmation', (
    tester,
  ) async {
    final launcher = FakeLauncher();
    final state = testState(
      account: clientAccount(),
      language: AppLang.fr,
      launcher: launcher,
    );
    await pumpApp(tester, state);

    await tester.tap(find.byKey(const Key('category-plomberie')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('artisan-a01')));
    await tester.pumpAndSettle();

    expect(find.text('Hédi Mejri'), findsOneWidget);
    expect(find.text('Numéro vérifié'), findsOneWidget);
    expect(find.text('Profil complet'), findsOneWidget);
    expect(find.text('Réalisations'), findsOneWidget);
    expect(find.text('Contact vérifié'), findsWidgets);
    expect(find.text('Appeler'), findsOneWidget);
    expect(find.text('WhatsApp'), findsOneWidget);
    expect(find.text('Signaler un problème'), findsOneWidget);

    // Before any call, no review button.
    expect(find.byKey(const Key('leave-review')), findsNothing);

    await tester.tap(find.byKey(const Key('call')));
    await tester.pumpAndSettle();
    expect(launcher.calls, ['00000001']);
    expect(state.lastContact('a01'), isNotNull);

    // Coming back to the app: the review is proposed.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('Comment s\'est passé le contact ?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('review-now')));
    await tester.pumpAndSettle();

    expect(find.text('Votre avis'), findsOneWidget);
    expect(find.textContaining('Vous l\'avez appelé'), findsOneWidget);

    // No stars: refused.
    await tester.tap(find.byKey(const Key('publish-review')));
    await tester.pump();
    expect(find.byKey(const Key('stars-error')), findsOneWidget);

    await tester.tap(find.byKey(const Key('star-4')));
    await tester.pump();
    expect(find.text('Bien'), findsOneWidget);
    await tester.tap(find.byKey(const Key('tag-punctual')));
    await tester.enterText(
      find.byKey(const Key('review-text')),
      'Très sérieux',
    );
    await tester.tap(find.byKey(const Key('publish-review')));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Votre avis est publié. Il aide les autres clients à choisir en confiance.',
      ),
      findsOneWidget,
    );
    expect(state.hasReviewed('a01'), isTrue);

    await tester.tap(find.byKey(const Key('back-home')));
    await tester.pumpAndSettle();
    expect(find.text('Bonjour, de quoi avez-vous besoin ?'), findsOneWidget);
  });

  testWidgets('if the phone cannot be opened, the contact still counts', (
    tester,
  ) async {
    final state = testState(
      account: clientAccount(),
      language: AppLang.fr,
      launcher: FakeLauncher(works: false),
    );
    await pumpApp(tester, state);
    await tester.tap(find.byKey(const Key('category-plomberie')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('artisan-a02')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('whatsapp')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('problem-send')));
    await tester.pumpAndSettle();
    expect(find.text('Comment s\'est passé le contact ?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('review-later')));
    await tester.pumpAndSettle();
    // Later: the review button stays on the profile.
    expect(find.byKey(const Key('leave-review')), findsOneWidget);
  });

  testWidgets('WhatsApp opens the problem sheet and sends what was said', (
    tester,
  ) async {
    final launcher = FakeLauncher();
    final state = testState(
      account: clientAccount(),
      language: AppLang.fr,
      launcher: launcher,
    );
    await pumpApp(tester, state);
    await tester.tap(find.byKey(const Key('category-plomberie')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('artisan-a01')));
    await tester.pumpAndSettle();

    // Closing the sheet contacts nobody.
    await tester.tap(find.byKey(const Key('whatsapp')));
    await tester.pumpAndSettle();
    expect(find.text('Décrire mon problème'), findsOneWidget);
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    expect(launcher.texts, isEmpty);

    await tester.tap(find.byKey(const Key('whatsapp')));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ChoiceChip).first);
    await tester.tap(find.byKey(const Key('urgency-urgent')));
    await tester.enterText(
      find.byKey(const Key('problem-note')),
      'Fuite sous évier',
    );
    await tester.tap(find.byKey(const Key('problem-send')));
    await tester.pumpAndSettle();

    expect(launcher.messages, ['00000001']);
    final text = launcher.texts.single;
    expect(text, contains('Problème :'));
    expect(text, contains('Urgence : Urgent'));
    expect(text, contains('Fuite sous évier'));
  });

  testWidgets('"Ouvert maintenant" shows on a working day, in working hours', (
    tester,
  ) async {
    // Monday 10:00.
    final state = testState(
      account: clientAccount(),
      language: AppLang.fr,
      now: DateTime(2026, 1, 5, 10),
    );
    await pumpApp(tester, state);
    await tester.tap(find.byKey(const Key('category-plomberie')));
    await tester.pumpAndSettle();
    expect(find.text('Ouvert maintenant'), findsWidgets);
  });

  testWidgets('the Maps buttons open the link the provider pasted', (
    tester,
  ) async {
    final launcher = FakeLauncher();
    final state = testState(
      account: providerAccount(),
      language: AppLang.fr,
      launcher: launcher,
    );
    state.saveProvider(
      name: 'Ali',
      categoryId: 'plomberie',
      governorate: 'Ben Arous',
      years: 3,
      shops: const [
        ShopPlace(link: 'https://maps.app.goo.gl/abc', lat: 36.8, lng: 10.2),
        ShopPlace(text: 'Rue 2, Radès'),
      ],
    );
    state.acceptPrivacy();
    // A tall screen, so the whole profile is built.
    tester.view.physicalSize = const Size(800, 4000);
    addTearDown(tester.view.reset);
    await pumpApp(tester, state);

    await tester.tap(find.byKey(const Key('hello-name')));
    await tester.pumpAndSettle();
    // A link-only place shows a link, a written one shows its address.
    expect(find.text('Atelier : Rue 2, Radès'), findsOneWidget);
    for (final key in [
      'shop-link-0',
      'open-maps-0',
      'directions-0',
      'open-maps-1',
    ]) {
      await tester.ensureVisible(find.byKey(Key(key)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(Key(key)));
      await tester.pumpAndSettle();
    }
    // The link is opened as given; the written address goes to Maps.
    expect(launcher.links, List.filled(3, 'https://maps.app.goo.gl/abc'));
    expect(launcher.mapsQueries, ['Rue 2, Radès, Ben Arous, Tunisie']);
    expect(launcher.directionsTo, isEmpty);
  });

  testWidgets('a favorite shows on the home screen and can be removed', (
    tester,
  ) async {
    final state = testState(account: clientAccount(), language: AppLang.fr);
    await pumpApp(tester, state);
    expect(find.byKey(const Key('favorites-title')), findsNothing);

    await tester.tap(find.byKey(const Key('category-plomberie')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('artisan-a01')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('favorite')));
    await tester.pumpAndSettle();
    expect(state.isFavorite('a01'), isTrue);

    // The badges are explained, including what is not checked yet.
    await tester.tap(find.byKey(const Key('badges-info')));
    await tester.pumpAndSettle();
    expect(find.textContaining('pas encore contrôlés'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('profile-back')));
    await tester.pumpAndSettle();
    // Back from the list of plumbers.
    Navigator.of(tester.element(find.byKey(const Key('artisan-a01')))).pop();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('favorites-title')), findsOneWidget);

    state.toggleFavorite('a01');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('favorites-title')), findsNothing);
  });

  testWidgets('8 · report a problem, then 9 · confirmation', (tester) async {
    final state = testState(account: clientAccount(), language: AppLang.fr);
    await pumpApp(tester, state);
    await tester.tap(find.byKey(const Key('category-plomberie')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('artisan-a04')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('report-link')),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.byKey(const Key('report-link')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('report-link')));
    await tester.pumpAndSettle();

    expect(find.text('Que s\'est-il passé ?'), findsOneWidget);
    for (final r in [
      'Absent au rendez-vous',
      'Prix différent de celui annoncé',
      'Travail mal fait',
      'Comportement inapproprié',
      'Faux profil ou fausses photos',
    ]) {
      expect(find.text(r), findsOneWidget);
    }
    expect(
      find.text('Votre identité n\'est pas communiquée au prestataire.'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('send-report')));
    await tester.pump();
    expect(find.byKey(const Key('reason-error')), findsOneWidget);

    await tester.tap(find.byKey(const Key('reason-price')));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('report-text')), '120 DT');
    await tester.tap(find.byKey(const Key('send-report')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('confirmation-message')), findsOneWidget);
    expect(state.reports.single.reason, 'price');
    expect(state.reports.single.artisanId, 'a04');
  });

  testWidgets('the provider path: 10 · profile form, then 11 · dashboard', (
    tester,
  ) async {
    final launcher = FakeLauncher();
    final state = testState(language: AppLang.fr, launcher: launcher);
    await pumpApp(tester, state);

    await signUp(tester, phone: '98765432', provider: true);
    expect(find.text('Mon profil professionnel'), findsOneWidget);
    expect(find.byKey(const Key('profile-percent')), findsNothing);

    Future<void> tapOn(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    // Step 1 · my job: name, trade and one service are required.
    expect(find.text('Étape 1 sur 3'), findsOneWidget);
    await tapOn(find.byKey(const Key('step-next')));
    expect(find.text('Entrez votre nom.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('pro-name')), 'Hédi Mejri');
    await tapOn(find.byKey(const Key('pro-trade')));
    await tapOn(find.text('Plombier').last);
    await tapOn(find.byKey(const Key('step-next')));
    expect(find.text('Choisissez au moins un service.'), findsOneWidget);
    await tapOn(find.byKey(const Key('service-leaks')));
    await tester.enterText(find.byKey(const Key('pro-years')), '20');

    // Photo, diploma and CIN are required too (the picker is a fake one that
    // gives photo.jpg, diploma.jpg and cin.jpg in this order).
    await tapOn(find.byKey(const Key('step-next')));
    expect(find.text('Étape 1 sur 3'), findsOneWidget);
    expect(find.text('Ajoutez votre photo de profil.'), findsOneWidget);
    expect(find.text('Ajoutez votre diplôme ou certificat.'), findsOneWidget);
    expect(find.text('Ajoutez la photo de votre CIN.'), findsOneWidget);
    await tapOn(find.byKey(const Key('profile-photo')));
    await tapOn(find.byKey(const Key('pro-certificate')));
    await tapOn(find.byKey(const Key('pro-cin')));
    expect(state.provider.photoPath, 'photo.jpg');
    expect(state.provider.certificatePath, 'diploma.jpg');
    expect(state.provider.cinPhoto, 'cin.jpg');
    await tapOn(find.byKey(const Key('step-next')));

    // Step 2 · my area: governorate and city are required.
    expect(find.text('Étape 2 sur 3'), findsOneWidget);
    await tapOn(find.byKey(const Key('step-next')));
    expect(find.text('Choisissez votre ville.'), findsOneWidget);
    await tapOn(find.byKey(const Key('pro-governorate')));
    await tapOn(find.text('Ben Arous').last);
    await tapOn(find.byKey(const ValueKey('pro-city-Ben Arous')));
    await tapOn(find.text('Radès').last);
    await tapOn(find.byKey(const Key('area-Mégrine')));
    // Without a workshop nothing more is asked; with one, address and pin are.
    expect(find.byKey(const Key('pro-shop-0')), findsNothing);
    await tapOn(find.byKey(const Key('pro-has-shop')));
    await tapOn(find.byKey(const Key('step-next')));
    expect(find.text('Étape 2 sur 3'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('pro-shop-0')), 'Rue 1, Radès');
    await tapOn(find.byKey(const Key('pro-pin-0')));
    expect(find.byKey(const Key('pro-pin-saved-0')), findsOneWidget);
    // A second place can be a Google Maps link; other links are refused.
    await tapOn(find.byKey(const Key('pro-add-shop')));
    await tester.enterText(
      find.byKey(const Key('pro-shop-1')),
      'https://evil.example/x',
    );
    await tapOn(find.byKey(const Key('step-next')));
    expect(find.text('Étape 2 sur 3'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('pro-shop-1')),
      'https://maps.app.goo.gl/xyz',
    );
    await tapOn(find.byKey(const Key('step-next')));

    // Step 3 · my offer.
    expect(find.text('Étape 3 sur 3'), findsOneWidget);
    await tapOn(find.byKey(const Key('day-1')));
    await tapOn(find.byKey(const Key('slot-morning')));
    await tapOn(find.byKey(const Key('pro-emergency')));
    await tester.enterText(find.byKey(const Key('pro-price')), '40');
    await tapOn(find.byKey(const Key('save-profile')));
    expect(state.provider.saved, isFalse);
    expect(find.text('Ce champ est obligatoire.'), findsOneWidget);
    expect(
      find.text('Ajoutez au moins 3 photos de vos travaux.'),
      findsOneWidget,
    );
    await tester.enterText(
      find.byKey(const Key('pro-description')),
      'Plombier depuis 20 ans.',
    );
    await tapOn(find.byKey(const Key('form-add-photo')));
    // The policy is on the last page and must be ticked.
    await tapOn(find.byKey(const Key('save-profile')));
    expect(state.provider.saved, isFalse);
    expect(
      find.text('Vous devez accepter la politique de confidentialité.'),
      findsOneWidget,
    );
    await tapOn(find.byKey(const Key('pro-privacy')));
    await tapOn(find.byKey(const Key('save-profile')));

    expect(state.provider.services, ['leaks']);
    expect(state.provider.city, 'Radès');
    expect(state.provider.areas, ['Mégrine']);
    expect(state.provider.days, [1]);
    expect(state.provider.slots, ['morning']);
    expect(state.provider.emergency, isTrue);
    expect(state.provider.priceFrom, 40);
    expect(state.provider.saved, isTrue);

    expect(state.provider.privacyAccepted, isTrue);
    expect(find.byKey(const Key('identity-status')), findsOneWidget);
    expect(find.text('Bonjour Hédi Mejri'), findsOneWidget);
    expect(find.text('Je suis disponible'), findsOneWidget);
    expect(find.text('7 derniers jours'), findsOneWidget);
    expect(find.text('Mes réalisations'), findsOneWidget);

    // The switch tells the clients at once.
    expect(state.provider.available, isTrue);
    await tester.tap(find.byKey(const Key('availability-switch')));
    await tester.pumpAndSettle();
    expect(state.provider.available, isFalse);
    expect(
      find.text('Les clients voient que vous n\'êtes pas disponible.'),
      findsOneWidget,
    );

    // Adding work photos fills the gauge.
    await tester.tap(find.byKey(const Key('add-photo')));
    await tester.pump();
    expect(state.provider.gallery, 6);

    // Visible to the clients (same phone) only once the admin verified it.
    expect(state.allArtisans.any((a) => a.id.startsWith('p_')), isFalse);
    state.setVerification(VerificationStatus.verified);
    expect(
      state.allArtisans.any(
        (a) => a.name == 'Hédi Mejri' && a.id.startsWith('p_'),
      ),
      isTrue,
    );

    // Their public profile opens Maps on the exact pin, and the navigation.
    await tester.tap(find.byKey(const Key('hello-name')));
    await tester.pumpAndSettle();
    await tapOn(find.byKey(const Key('directions-0')));
    expect(launcher.directionsTo, ['36.8065,10.1815']);
    await tapOn(find.byKey(const Key('open-maps-0')));
    expect(launcher.mapsQueries, ['36.8065,10.1815']);
    await tapOn(find.byKey(const Key('shop-link-1')));
    expect(launcher.links, ['https://maps.app.goo.gl/xyz']);
    Navigator.of(tester.element(find.byKey(const Key('directions-0')))).pop();
    await tester.pumpAndSettle();

    // The dashboard shows the way back to the client app (same number).
    await tester.ensureVisible(find.byKey(const Key('dash-switch-client')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('dash-switch-client')));
    await tester.pumpAndSettle();
    // No client account yet: the message asks for the name first.
    expect(state.role, UserRole.provider);
    await tester.tap(find.byKey(const Key('create-client-account')));
    await tester.pumpAndSettle();
    expect(state.role, UserRole.provider);
    await tester.enterText(find.byKey(const Key('first-name')), 'Nour');
    await tester.enterText(find.byKey(const Key('last-name')), 'Trabelsi');
    await tester.tap(find.byKey(const Key('create-client-account')));
    await tester.pumpAndSettle();
    expect(state.role, UserRole.client);
    expect(state.account!.fullName, 'Nour Trabelsi');
    expect(find.byKey(const Key('nav-profile')), findsOneWidget);
    state.switchMode();
    await tester.pumpAndSettle();
    expect(state.role, UserRole.provider);

    // The Profil tab is a real page: who I am, how complete it is, my public
    // profile, and a way to edit.
    await tester.pump(
      const Duration(seconds: 6),
    ); // the first "saved" message goes away
    await tester.tap(find.byKey(const Key('pro-nav-profile')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('profile-name')), findsOneWidget);
    expect(find.byKey(const Key('identity-status')), findsOneWidget);
    expect(find.textContaining('Profil complet à'), findsOneWidget);
    expect(find.byKey(const Key('view-public')), findsOneWidget);

    // Editing opens the form; saving goes back to the Profil page.
    await tester.tap(find.byKey(const Key('edit-profile')));
    await tester.pumpAndSettle();
    expect(find.text('Mon profil professionnel'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('pro-name')), 'Hédi M.');
    await tester.scrollUntilVisible(
      find.byKey(const Key('save-now')),
      300,
      scrollable: find
          .descendant(
            of: find.byType(ProviderProfileFormScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(find.byKey(const Key('save-now')));
    await tester.pumpAndSettle();
    expect(state.provider.name, 'Hédi M.');
    expect(find.text('Mon profil professionnel'), findsNothing);
    expect(find.byKey(const Key('edit-profile')), findsOneWidget);
    expect(find.text('Hédi M.'), findsWidgets);
  });

  testWidgets('6 · the profile shows the details of the provider', (
    tester,
  ) async {
    await pumpApp(
      tester,
      testState(account: clientAccount(), language: AppLang.fr),
    );
    await tester.tap(find.byKey(const Key('category-plomberie')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('artisan-a01')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('profile-details')), findsOneWidget);
    expect(find.text('Informations'), findsOneWidget);
    expect(find.textContaining('Se déplace à'), findsOneWidget);
    expect(find.textContaining('À partir de'), findsOneWidget);
  });

  testWidgets('signing out brings back the sign up screen', (tester) async {
    final state = testState(account: clientAccount(), language: AppLang.fr);
    await pumpApp(tester, state);

    // The third tab is "Profil"; the gear icon opens the settings.
    await tester.tap(find.byKey(const Key('nav-profile')));
    await tester.pumpAndSettle();
    expect(find.text('Mode client'), findsOneWidget);
    expect(find.text('+216 ** *** 678'), findsOneWidget);
    await tester.tap(find.byKey(const Key('open-settings')));
    await tester.pumpAndSettle();
    expect(find.text('Langue de l\'application'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const Key('sign-out')),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('sign-out')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-sign-out')));
    await tester.pumpAndSettle();

    expect(state.isSignedIn, isFalse);
    expect(find.byKey(const Key('create-account')), findsOneWidget);
  });

  testWidgets('Arabic: texts change and the screen is read right to left', (
    tester,
  ) async {
    final state = testState();
    await pumpApp(tester, state);

    await tester.tap(find.byKey(const Key('language-ar')));
    await tester.pumpAndSettle();
    expect(state.lang, AppLang.ar);
    expect(find.text('إنشاء حساب'), findsWidgets);
    expect(
      Directionality.of(tester.element(find.text('مرحبًا بك في ServiGo'))),
      TextDirection.rtl,
    );

    await signUp(tester);
    expect(find.text('مرحبا، ماذا تحتاج اليوم؟'), findsOneWidget);
    expect(find.text('السباكة'), findsOneWidget);
    expect(find.text('الكهرباء'), findsOneWidget);

    // Names and governorates are in Arabic too.
    await tester.tap(find.byKey(const Key('category-plomberie')));
    await tester.pumpAndSettle();
    expect(find.text('الهادي المجري'), findsOneWidget);
    expect(find.text('بن عروس · 4 مزوّد'), findsOneWidget);

    // The switch of the header goes back to French at any time.
    await tester.tap(find.byKey(const Key('results-back')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('language-toggle')));
    await tester.pumpAndSettle();
    expect(state.lang, AppLang.fr);
    expect(find.text('Bonjour, de quoi avez-vous besoin ?'), findsOneWidget);
  });

  testWidgets('settings: theme, text size, notifications, FAQ and my data', (
    tester,
  ) async {
    final state = testState(account: clientAccount(), language: AppLang.fr);
    await pumpApp(tester, state);

    Future<void> tapOn(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tapOn(find.byKey(const Key('nav-profile')));
    await tapOn(find.byKey(const Key('open-settings')));

    await tapOn(find.text('Sombre'));
    expect(state.themeMode, ThemeMode.dark);
    await tapOn(find.byKey(const Key('large-text')));
    expect(state.largeText, isTrue);
    expect(state.notifications['tips'], isFalse);
    await tapOn(find.byKey(const Key('notif-tips')));
    expect(state.notifications['tips'], isTrue);

    await tapOn(find.byKey(const Key('my-data')));
    expect(find.textContaining('Pour le moment'), findsOneWidget);
    await tapOn(find.text('OK'));

    await tapOn(find.byKey(const Key('share-app')));
    await tapOn(find.byKey(const Key('faq')));
    await tapOn(find.byKey(const Key('faq-2')));
    expect(find.textContaining('Après avoir appelé'), findsOneWidget);
  });

  testWidgets('a client-only number is offered to become a provider', (
    tester,
  ) async {
    final state = testState(account: clientAccount(), language: AppLang.fr);
    await pumpApp(tester, state);

    await tester.tap(find.byKey(const Key('nav-profile')));
    await tester.pumpAndSettle();
    // No worker profile yet: the wording says "become", not "switch".
    expect(find.text('Devenir prestataire'), findsOneWidget);
    expect(find.text('Passer en mode prestataire'), findsNothing);

    // No provider account yet: a message first, nothing is created if refused.
    await tester.tap(find.byKey(const Key('profile-switch-mode')));
    await tester.pumpAndSettle();
    expect(find.text('Pas encore de compte prestataire'), findsOneWidget);
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(state.role, UserRole.client);
    expect(state.hasOtherAccount, isFalse);

    await tester.tap(find.byKey(const Key('profile-switch-mode')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('create-provider-account')));
    await tester.pumpAndSettle();
    expect(find.text('Mon profil professionnel'), findsOneWidget);
    expect(state.hasOtherAccount, isTrue);

    // Before the first save, the way back to the client app is visible.
    await tester.ensureVisible(find.byKey(const Key('back-to-client')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('back-to-client')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('nav-profile')), findsOneWidget);
    expect(state.role, UserRole.client);
  });

  testWidgets(
    'signing in with an unknown number offers to create the account',
    (tester) async {
      await pumpApp(tester, testState(language: AppLang.fr));
      await tester.tap(find.byKey(const Key('sign-in')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('phone-field')), '22345678');
      await tester.pump();
      await tester.tap(find.byKey(const Key('get-code')));
      await tester.pumpAndSettle();
      expect(
        find.text('Aucun compte avec ce numéro. Créez un compte.'),
        findsOneWidget,
      );

      // One tap: the sign up screen opens with the same number.
      await tester.tap(find.byKey(const Key('go-create')));
      await tester.pumpAndSettle();
      expect(find.text('Créer un compte'), findsWidgets);
      final field = tester.widget<TextField>(
        find.byKey(const Key('phone-field')),
      );
      expect(field.controller!.text, '22 345 678');
      await tester.tap(find.byKey(const Key('get-code')));
      await tester.pumpAndSettle();
      expect(find.text('Choisissez un mot de passe'), findsOneWidget);
    },
  );

  testWidgets('a forgotten password: the link opens WhatsApp to the support', (
    tester,
  ) async {
    final launcher = FakeLauncher();
    await pumpApp(
      tester,
      testState(
        language: AppLang.fr,
        launcher: launcher,
        cloud: FakeCloud(phones: {'client_22345678'}),
      ),
    );
    await tester.tap(find.byKey(const Key('sign-in')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('phone-field')), '22345678');
    await tester.pump();
    await tester.tap(find.byKey(const Key('get-code')));
    await tester.pumpAndSettle();
    expect(find.text('Entrez votre mot de passe'), findsOneWidget);
    await tester.tap(find.byKey(const Key('forgot-password')));
    await tester.pump();
    expect(launcher.messages, ['20000000']);
    expect(launcher.texts.single, contains('22345678'));
  });

  testWidgets(
    'the provider form says "Annuler" after sign up, "Retour" from a client',
    (tester) async {
      // Account created from the first page: nothing to go back to, so "Annuler".
      final state = testState(language: AppLang.fr);
      await pumpApp(tester, state);
      await signUp(tester, provider: true);
      expect(find.text('Mon profil professionnel'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('cancel-signup')));
      expect(find.byKey(const Key('back-to-client')), findsNothing);
      await tester.tap(find.byKey(const Key('cancel-signup')));
      await tester.pumpAndSettle();
      expect(state.isSignedIn, isFalse);
      expect(find.byKey(const Key('create-account')), findsOneWidget);
    },
  );

  testWidgets(
    'the refresh button reloads the providers and reports a failure',
    (tester) async {
      final cloud = FakeCloud();
      final state = testState(
        account: clientAccount(),
        language: AppLang.fr,
        cloud: cloud,
      );
      await pumpApp(tester, state);
      expect(cloud.fetched, 0);
      await tester.tap(find.byKey(const Key('refresh-list')));
      await tester.pumpAndSettle();
      expect(cloud.fetched, 1);
      expect(
        find.text("Impossible d'actualiser. Vérifiez votre connexion."),
        findsNothing,
      );

      final offline = FakeCloud(fails: true);
      final state2 = testState(
        account: clientAccount(),
        language: AppLang.fr,
        cloud: offline,
      );
      await tester.pumpWidget(const SizedBox.shrink()); // a fresh app
      await pumpApp(tester, state2);
      await tester.tap(find.byKey(const Key('refresh-list')));
      await tester.pumpAndSettle();
      expect(
        find.text("Impossible d'actualiser. Vérifiez votre connexion."),
        findsOneWidget,
      );
    },
  );

  testWidgets('the provider ticks an hour, the client sees it taken', (
    tester,
  ) async {
    final state = testState(
      account: providerAccount(),
      language: AppLang.fr,
      cloud: FakeCloud(),
    );
    state.saveProvider(
      name: 'Ali',
      categoryId: 'plomberie',
      governorate: 'Ben Arous',
      years: 3,
    );
    state.acceptPrivacy();
    await pumpApp(tester, state);

    await tester.tap(find.byKey(const Key('pro-nav-calendar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('cal-day-2026-01-06')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('hour-14')));
    await tester.pumpAndSettle();
    expect(state.provider.busy, ['2026-01-06_14']);
    expect(find.text('14:00 · pris'), findsOneWidget);
    await tester.tap(find.byKey(const Key('hour-14'))); // a second tap frees it
    await tester.pumpAndSettle();
    expect(state.provider.busy, isEmpty);
  });

  testWidgets('a client sees the taken hours of a provider, read only', (
    tester,
  ) async {
    const pro = Artisan(
      id: 'c_prov1',
      name: 'Nour Trabelsi',
      nameAr: 'Nour Trabelsi',
      categoryId: 'plomberie',
      governorate: 'Ben Arous',
      rating: 0,
      reviews: 0,
      distanceKm: 1,
      experienceYears: 2,
      phone: '98765432',
      busy: ['2026-01-06_14'],
    );
    final state = testState(
      account: clientAccount(),
      language: AppLang.fr,
      cloud: FakeCloud(providers: [pro]),
    );
    await state.refreshCloud();
    await pumpApp(tester, state);
    Navigator.of(tester.element(find.byType(Scaffold).first)).push(
      MaterialPageRoute<void>(
        builder: (_) => const ArtisanProfileScreen(artisanId: 'c_prov1'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('cal-day-2026-01-06')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('cal-day-2026-01-06')));
    await tester.pumpAndSettle();
    expect(find.text('14:00 · pris'), findsOneWidget);
    expect(find.text('15:00'), findsOneWidget);
    // Read only: no way to book, nothing changes.
    await tester.tap(find.byKey(const Key('hour-15')), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('15:00 · pris'), findsNothing);
  });

  testWidgets('opening a profile shows the calendar as it is now', (
    tester,
  ) async {
    Artisan pro(List<String> busy) => Artisan(
      id: 'c_prov1',
      name: 'Nour Trabelsi',
      nameAr: 'Nour Trabelsi',
      categoryId: 'plomberie',
      governorate: 'Ben Arous',
      rating: 0,
      reviews: 0,
      distanceKm: 1,
      experienceYears: 2,
      phone: '98765432',
      busy: busy,
    );
    final cloud = FakeCloud(providers: [pro([])]);
    final state = testState(
      account: clientAccount(),
      language: AppLang.fr,
      cloud: cloud,
    );
    await state.refreshCloud(); // the list was loaded with a free calendar
    cloud.providers[0] = pro(['2026-01-06_14']); // the provider ticks an hour
    await pumpApp(tester, state);
    Navigator.of(tester.element(find.byType(Scaffold).first)).push(
      MaterialPageRoute<void>(
        builder: (_) => const ArtisanProfileScreen(artisanId: 'c_prov1'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('cal-day-2026-01-06')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('cal-day-2026-01-06')));
    await tester.pumpAndSettle();
    expect(find.text('14:00 · pris'), findsOneWidget);
  });
}
