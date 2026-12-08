# ServiGo — Fichier de reprise (à lire en premier)

Dernière mise à jour : 2026-12-08 (soir). Remplace l'ancien fichier de reprise. Le README.md décrit l'app d'origine ; ce fichier décrit **l'état actuel et la suite**.

## 1. Où on en est, en une phrase
App Flutter (mode client + mode prestataire) branchée sur Firebase (`servigo-tn`, forfait gratuit Spark) : connexion **numéro + mot de passe**, profils, photos, calendrier par heure, contacts, favoris et avis réels dans Firestore, et un site admin en ligne. La base contient 40 prestataires et 80 clients **de test** ; il reste à les approuver dans l'admin (§9).

## 2. Décisions prises (ne pas rouvrir sans raison)
- **Backend : Firebase** (Firestore + Auth + Hosting). Pas de MongoDB/Node : trop de travail pour peu de gain (avis donné à l'utilisateur le 2026-12-08).
- **Forfait Spark** (pas d'argent pour l'instant). **Blaze** est nécessaire pour : Storage (voir les photos comme de vraies images dans la console), SMS/WhatsApp réels, Cloud Functions (note moyenne automatique).
- **Connexion = numéro + mot de passe**, sans e-mail réel. L'app fabrique l'identifiant `numéro@phone.servigo.app` (méthode Firebase E-mail/Mot de passe, **activée**). Un numéro = une identité Firebase ; ses deux comptes (client, prestataire) la partagent. Aucun mot de passe n'est stocké par nous (Firebase garde une empreinte).
- **Pas de réinitialisation automatique** : mot de passe oublié = Support (WhatsApp, e-mail) puis procédure manuelle (§10).
- **Politique de confidentialité** : cochée **à l'inscription** pour un client, et **sur la dernière page du formulaire** pour un prestataire (obligatoire). Un client qui devient prestataire la coche à la fin du formulaire.
- **Photos, CIN, diplômes** : en base64 dans Firestore (`providers/{uid}/photos/{profile|w0..w11}` et `providers/{uid}/private/{cin|diploma}`), pas dans Storage. Lisibles seulement par le propriétaire et l'admin. Les clients ne les voient pas encore dans l'app.
- **Un seul admin** : son identifiant utilisateur est écrit dans `firebase/firestore.rules` et `firebase/storage.rules` (`isAdmin()`). Aucune clé de service, aucun mot de passe admin dans le projet.
- **Package : `tn.servigo.app`**. Région Firestore : Milan (`europe-west8`), à vérifier dans la console.

## 3. Identifiants du projet (aucun secret ici)
- Projet Firebase : `servigo-tn`. Console : https://console.firebase.google.com/project/servigo-tn
- Site admin : https://servigo-tn.web.app (Ctrl+F5 après un déploiement).
- Les clés dans `lib/firebase_options.dart` et `firebase/admin/app.js` sont **publiques par conception**. La sécurité vient des règles Firestore.
- **Ne jamais** mettre dans le projet ou dans un chat : clé de compte de service, mot de passe admin.
- Coordonnées du support (`lib/utils/support.dart`) : **fictives** (`20000000`, `support@servigo.example`). À remplacer.

## 4. Outils sur cette machine (Windows)
- Firebase CLI : `%APPDATA%\npm\firebase.cmd` (pas dans le PATH de bash : appeler par le chemin complet). Connexion Google déjà faite.
- Dossier Firebase : `firebase\` (`.firebaserc` pointe sur `servigo-tn`). Commandes, depuis ce dossier :
  - Règles : `firebase deploy --only firestore:rules --project servigo-tn`
  - Site admin : `firebase deploy --only hosting --project servigo-tn`
  - Sans `--project`, ne rien déployer.
- Émulateur Android : `emulator-5554` (à démarrer à la main). Installer : `flutter run -d emulator-5554 --no-resident`. Effacer les données de l'app : `adb -s emulator-5554 shell pm clear tn.servigo.app` (adb est dans `%LOCALAPPDATA%\Android\Sdk\platform-tools`).
- **Vider la base** (accord du propriétaire à chaque fois) : depuis `firebase\`, avec `MSYS_NO_PATHCONV=1`, `firebase firestore:delete /<collection> --recursive --force --project servigo-tn` pour `clients`, `providers`, `phones`, `contacts`, `reviews`, `reports`. **Garder `audit`** et le compte e-mail de l'admin. Vérifier en relançant avec `--debug` : aucune ligne `batchWrite`/`commit` = vide. Les utilisateurs Authentication ne sont pas supprimés par cette commande.

## 5. Architecture (app ↔ Firestore)
- **Tables** : `clients/{uid}` (téléphone, prénom, nom) + sous-collection `favorites` ; `providers/{uid}` (profil, `busy`, `saved`, `suspended`, `verification`, `ratingAvg`, `ratingCount`) + `photos`, `private` ; `phones/{client|provider}_{8 chiffres}` (réservation du numéro `{uid}`) ; `contacts/{clientUid}_{providerUid}` ; `reviews/{providerUid}_{clientUid}` ; `reports` ; `audit`.
- `lib/services/auth_service.dart` : comptes locaux (SharedPreferences). `lib/services/cloud_store.dart` : `CloudStore` (neutre, tests) et `FirebaseCloudStore` (`authenticate`, `signIn`, `restoreMine`, `restoreClient`, `pushProvider`, `syncPhotos`, `pushDocument`, `pushContact`, `pushFavorite`, `fetchReviews`, `pushReview`, `fetchProviders`, `fetchProvider`, `fetchMine`, `deleteMine`).
- `lib/state/app_state.dart` : `signIn` (vérifie le mot de passe, restaure le profil d'un prestataire ou le nom/favoris/contacts d'un client sur un **nouveau téléphone** ; si la lecture échoue, déconnecte pour qu'une sauvegarde vide n'efface pas les photos), `resumeCloud` (ferme la session locale si Firebase a perdu l'identité), `refreshArtisan` (relit un prestataire et ses avis à l'ouverture de son profil), `_refreshMine` (statut de vérification + contacts des 7 derniers jours), `toggleBusy`, `addReview` (envoie l'avis avec un nom court « Sami B. »).
- **Visibilité chez les clients** : `saved == true && suspended == false && verification == 'verified'`. Son propre profil n'est pas dans la liste cloud (la copie locale s'affiche en mode client).
- **Calendrier** : `busy` = `"yyyy-MM-dd_H"` (heure non complétée par un zéro), heures 8 à 19 ; `lib/utils/calendar.dart` (`isFreeToday`, badge « Libre aujourd'hui », filtre « Libres aujourd'hui »).
- **Avis** : pour un prestataire de la base, l'app lit les vrais avis (`hidden == false`) et calcule note et nombre à l'ouverture du profil. La note sur les cartes de la liste vient de `ratingAvg`, écrit par l'admin (voir §7).
- Tests : `FakeCloud` dans `test/test_helpers.dart` (mot de passe `secret1`). **82 tests attendus.**

## 6. Règles Firestore (`firebase/firestore.rules`)
Déployées. Jamais testées avec l'émulateur de règles (Java trop vieux). Points clés : un prestataire ne peut pas se vérifier, se suspendre ni se noter ; un avis exige un contact préalable ; le journal ne se modifie pas ; l'admin peut supprimer les comptes clients et prestataires (bouton « Libérer ce numéro »). Les photos et la CIN sont fermées aux clients. Requêtes de l'app : `providers` filtrés `saved`/`suspended`/`verification`, `reviews` filtrés `hidden == false`.

## 7. Site admin (`firebase/admin/`, version `20261220`)
Onglets : Clients, Prestataires (vérifiés), À vérifier, Prestataires refusés, Prestataires suspendus, **Photos** (galerie de vignettes, chargées à l'écran), Contacts, Avis, Signalements, Journal. Images en petit, un clic les agrandit. CIN/diplôme : un clic, **journalisé**.
Boutons ajoutés :
- **« Approuver les profils de test »** (À vérifier) : approuve seulement les profils avec `seed: true`.
- **« Recalculer les notes »** (Avis) : écrit `ratingAvg`/`ratingCount` sur chaque prestataire (remplace la fonction Cloud non déployée). À relancer après de nouveaux avis.
- **« Libérer ce numéro »** (détail d'un client ou prestataire) : supprime les réservations, comptes, photos et pièces du numéro. L'utilisateur Firebase Authentication reste à supprimer **à la main** dans la console. Favoris, contacts et avis restent.

## 8. Données de test dans la base de production
- 40 prestataires (6 métiers, toutes les régions), 80 clients, 234 avis réels (notes de 2,0 à 5,0), contacts, calendriers aléatoires sur 3 semaines, photos de profil et de réalisations, CIN et diplômes (**images de démonstration**, marquées comme telles).
- Numéros dans le bloc `299xxxxx` (inventés : ils peuvent être de vraies personnes, les boutons Appeler/WhatsApp les appelleraient). Tous les profils de test ont `seed: true` et un seul mot de passe commun (dans les scripts, **pas dans le projet**).
- Scripts de peuplement et de nettoyage (`seed.mjs`, `teardown.mjs`, `photos.mjs`, `docs.mjs`, `review_names.mjs`, `manifest.json`) : dans le dossier temporaire de session, qui **peut disparaître**. Sans eux, supprimer les utilisateurs dans la console Authentication (rechercher `299`). Un utilisateur orphelin d'un premier essai raté peut s'y trouver aussi.
- **À supprimer avant tout lancement public.**

## 9. À faire ensuite (par priorité)
1. **Dans l'admin** : « Approuver les profils de test », puis « Recalculer les notes ». Tant que ce n'est pas fait, les clients voient 0 prestataire de la base.
2. **Démarrer l'émulateur et installer la dernière version** (celle qui lit les vrais avis n'est pas encore installée), puis tester : inscription client, liste, profil avec avis, appel, nouvel avis, calendrier, connexion sur un 2e « téléphone » (effacer les données de l'app et se reconnecter).
3. Vérifier dans un navigateur : galerie Photos, CIN en petit, boutons admin (jamais ouverts par moi).
4. Remplacer les coordonnées du support par les vraies.
5. **Avant de pousser sur git** : ajouter `firebase/.firebase/` au `.gitignore`, retirer le chemin utilisateur Windows s'il en reste, **révoquer l'ancienne clé de compte de service** (Google Cloud > IAM > Comptes de service > Clés), restreindre les clés API (Google Cloud > Identifiants).
6. Avec de l'argent (Blaze) : Storage (photos visibles dans la console et pour les clients), fonction de note automatique (`firebase/functions/index.js`, déjà écrite), code WhatsApp/SMS pour le mot de passe oublié, preuve du numéro.
7. Plus tard : afficher les photos des prestataires aux clients, iOS, notifications, fonctions jamais faites (tarifs, comparer, recherche en darija…).

## 10. Mot de passe oublié (procédure manuelle actuelle)
Le lien « Mot de passe oublié ? » (écran de connexion) ouvre WhatsApp vers le support. Ensuite : vérifier l'identité (CIN pour un prestataire) ; admin > « Libérer ce numéro » ; console Firebase > Authentication > supprimer `numéro@phone.servigo.app` ; la personne se réinscrit. Son ancien contenu est supprimé par le bouton.

## 11. Limites connues
- Le numéro n'est pas prouvé : on peut s'inscrire avec un numéro qui n'est pas le sien (limité pour un prestataire par la vérification de la CIN).
- Un nouveau téléphone retrouve le profil, les photos, la CIN et le diplôme d'un prestataire, et le nom, les favoris et les contacts d'un client (pour les prestataires de la base seulement). Pas encore testé sur le vrai Firebase avec deux appareils.
- La suspension d'un prestataire n'est pas lue dans son app. L'acceptation de la politique d'un client n'est pas datée dans la base.
- Les lignes « Anonyme » d'Authentication : l'app s'en sert un instant pour vérifier un numéro, puis la supprime à la validation du mot de passe. Les anciennes sont à supprimer à la main.
- **Avis juridique** à obtenir avant le lancement (CIN conservées, hébergement hors de Tunisie, texte de confidentialité).

## 12. Pièges techniques (gagnent du temps)
- Bash : `MSYS_NO_PATHCONV=1` pour `firestore:delete` et pour adb (`/sdcard`). Pour les modifications multi-fichiers, écrire un script Python ; le formateur `dart format` change le texte du code, donc refaire les remplacements à partir du texte actuel.
- Le harnais refuse les déploiements non demandés : ne déployer qu'après un accord explicite, séparément de la modification des fichiers.
- Ne pas lire le fichier de jeton de la CLI Firebase ; ne pas créer d'utilisateurs ou lire la base à l'insu du propriétaire.
- Émulateur : éviter la touche Retour dans les automatisations (elle perd le brouillon du formulaire).

## 13. Vérifier que tout va bien (5 minutes)
```
cd C:\dev\servigo
flutter analyze
flutter test                 # 82 tests attendus
```
Puis ouvrir https://servigo-tn.web.app, se connecter, regarder *Prestataires* et *Photos*.
