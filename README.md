# ServiGo — MVP (Semaine 3 : maquettes → application)

**ServiGo** est une application mobile qui aide les particuliers à trouver
rapidement un artisan de confiance près de chez eux (plomberie, électricité,
climatisation, électroménager, menuiserie, peinture), en Tunisie.

L'application **suit le prototype cliquable de la semaine 3** : mêmes écrans,
même ordre, mêmes textes, en **français et en arabe** (écriture de droite à gauche).

> Slogan : *Trouvez. Contactez. Réparez !*

## 1. Choix du framework : Flutter

- **Un seul code** pour Android et iOS.
- **Material Design 3** : composants prêts à l'emploi (barre de navigation, cartes, formulaires).
- **Rechargement à chaud** (*hot reload*) et tests faciles avec `flutter test`.

## 2. Les écrans (numérotation du prototype de la semaine 3)

| N° | Écran | Ce que l'utilisateur peut faire |
|---|---|---|
| 1 | **Langue** | Choisir l'arabe ou le français dès le premier écran (changeable à tout moment). |
| 2 | **Inscription** | Entrer son numéro (+216, 8 chiffres, vérifié pendant la saisie) et choisir son rôle : client ou prestataire. |
| 3 | **Code SMS** | Entrer le code à 6 chiffres, renvoi possible après un compte à rebours, 3 essais maximum. Le SMS est **simulé** : le code s'affiche dans une carte « SMS (simulation) » à toucher pour le remplir. |
| 4 | **Accueil client** | Gouvernorat (Ben Arous par défaut), bascule de langue, recherche avec suggestions, 6 métiers, « Bien notés près de vous ». Barre du bas : Accueil, Recherche, Langue. |
| 5 | **Résultats** | Filtres gouvernorat, distance/note, « Disponibles ». Un artisan indisponible reste visible, grisé, en bas. Si le gouvernorat est vide : « Élargir la zone ». |
| 6 | **Profil du prestataire** | Badges (numéro vérifié, profil complet, disponible), note, avis, distance, réalisations, avis « contact vérifié », boutons **Appeler** et **WhatsApp** fixés en bas. |
| 7 | **Avis** | Après un appel ou un message depuis l'application : étoiles, étiquettes, commentaire. L'avis est marqué « contact vérifié ». |
| 8 | **Signalement** | Cinq motifs et une description facultative ; l'identité n'est pas communiquée. |
| 9 | **Confirmation** | Chaque envoi se termine par un « Merci » et « Retour à l'accueil ». |
| 10 | **Profil professionnel** | Prestataire, en 3 étapes : **mon métier** (photo, nom, métier, services, expérience, diplôme), **ma zone** (gouvernorat, ville, zones couvertes, atelier) et **mon offre** (jours, horaires, urgences, prix de départ, présentation, WhatsApp, photos). Obligatoire : nom, métier, un service, gouvernorat et ville. Ces informations sont visibles sur le profil. |
| 11 | **Tableau de bord** | Prestataire : interrupteur « Je suis disponible », chiffres de la semaine, réalisations (ajout de photos), dernier avis. Barre du bas : Accueil, Photos, Avis, Profil. |
| 4b | **Accueil en arabe** | Tout le parcours passe en arabe, en miroir (flèches comprises). |

Cas d'utilisation couverts : changer la langue, s'authentifier par téléphone,
rechercher / filtrer / trier, consulter un profil, contacter, noter, signaler,
créer son profil, gérer sa disponibilité et son portfolio, consulter ses avis.

Règles de confiance (pas d'administrateur) : numéro vérifié par SMS, avis
possibles **seulement après un contact** lancé depuis l'application, signalement
anonyme pour le prestataire.

Tout est **sauvegardé sur le téléphone** (langue, gouvernorat, compte, profil
prestataire, contacts, avis, signalements). Un prestataire enregistré sur ce
téléphone apparaît ensuite dans les résultats des clients.

À chaque ouverture, l'application revient au premier écran (choix de la langue) et
il faut se reconnecter. Les données enregistrées sont conservées.

## 3. Données : API simulée

- `lib/data/mock_artisans.dart` : 26 artisans **d'exemple** (noms et numéros
  inventés : les numéros ne sonnent chez personne), dont les 4 plombiers de Ben Arous du prototype.
- `lib/services/artisan_api.dart` : répond après un petit délai ; filtre par
  métier, gouvernorat, disponibilité, texte ; tri par distance ou par note.
- `lib/services/auth_service.dart` : connexion par numéro + code SMS **simulés**
  (avec Firebase Auth, seule cette classe change).
- `lib/services/contact_launcher.dart` : ouvre le téléphone (`tel:`) ou WhatsApp.

Limites de cette version :

- Pas de vrai serveur ni de vrai SMS : les comptes existent seulement sur ce téléphone.
- Les distances, notes et chiffres de la semaine (vues, contacts) sont des valeurs d'exemple ;
  les avis d'exemple s'ajoutent aux avis écrits sur ce téléphone.
- Les « photos » de réalisations sont des vignettes dessinées (pas d'appareil photo).

## 4. Organisation du code

```
lib/
├── main.dart, app.dart       Démarrage, thème, langue et choix du premier écran
├── l10n/strings.dart         Tous les textes en français et en arabe
├── models/                   Artisan, métier, compte, profil prestataire, avis, signalement
├── data/                     Données d'exemple
├── services/                 API simulée, connexion SMS, suggestions, contact (appel/WhatsApp)
├── state/app_state.dart      État partagé et sauvegarde
├── utils/                    Vérification du numéro, gouvernorats, texte
├── screens/                  Les écrans 1 à 11
└── widgets/                  Composants (carte artisan, portrait, pastilles, recherche…)
test/                         42 tests : logique (numéro, SMS, filtres, avis) et parcours complets
```

**Gestion d'état** : `ChangeNotifier` (`AppState`) partagé avec un
`InheritedNotifier` (`AppScope`). Paquets externes : `shared_preferences`
(sauvegarde), `url_launcher` (appel / WhatsApp), `flutter_localizations` (arabe).

## 5. Lancer le projet

Prérequis : Flutter installé (`flutter doctor` sans erreur), un émulateur Android ou Chrome.

```bash
cd servigo
flutter pub get
flutter run -d emulator-5554     # sur l'émulateur Android
```

Vérifications :

```bash
flutter analyze     # analyse du code
flutter test        # 42 tests automatiques
```

Parcours de test (celui du prototype) : « Votre chauffe-eau fuit. Trouvez un
plombier disponible à Ben Arous, appelez-le, puis laissez-lui un avis. »
Chemin : 1 → 2 → 3 → 4 → 5 → 6 → 7 → 9.

## 6. Équipe

Benkeji Ghassen · Manai Nour El Imen · Mnasri Ahmed · Rkik Yassine ·
Segni Hela · Trabelsi Nour
