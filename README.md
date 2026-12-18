<div align="center">

# 🛠️ ServiGo

### *Find the right professional, easily.*

A mobile marketplace that connects **clients** with trusted local **service providers** in Tunisia 🇹🇳

<br>

![Flutter](https://img.shields.io/badge/Flutter-3.47-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.13-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-Auth%20%7C%20Firestore%20%7C%20Hosting-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)
![Material 3](https://img.shields.io/badge/Material_Design-3-757575?style=for-the-badge&logo=materialdesign&logoColor=white)
![Platforms](https://img.shields.io/badge/Platforms-Android%20%7C%20iOS-3DDC84?style=for-the-badge&logo=android&logoColor=white)
![Status](https://img.shields.io/badge/Status-Working_MVP-brightgreen?style=for-the-badge)

<br>

[Problem](#-the-problem) •
[Users](#-who-is-it-for) •
[How it works](#%EF%B8%8F-how-it-works) •
[Features](#-features) •
[Architecture](#%EF%B8%8F-architecture) •
[Tech stack](#-tech-stack) •
[Getting started](#-getting-started) •
[Roadmap](#%EF%B8%8F-roadmap) •
[Team](#-team)

</div>

---

## 🚨 The problem

Finding a reliable plumber, electrician or mechanic in Tunisia still means asking around.

| | Problem | What happens today |
| :---: | --- | --- |
| 🔍 | **Hard to find** | Clients rely on word of mouth to find a professional. |
| 🌫️ | **No transparency** | Prices, availability and past work are unclear, with no reliable reviews. |
| 🛡️ | **Trust and safety** | Identity and skills are rarely verified, and there is no recourse after a bad job. |
| 👻 | **Invisible providers** | Skilled workers have no digital presence to show their work and find clients. |

---

## 👥 Who is it for?

ServiGo is built for two kinds of users. One app, two modes: a user can switch between them with a button.

<table>
<tr>
<th width="50%">🙋 Clients</th>
<th width="50%">🧑‍🔧 Service providers (prestataires)</th>
</tr>
<tr>
<td valign="top">

- Search by trade and governorate, filter by rating, distance or "free today"
- Open a profile: photos, reviews, hourly calendar
- Call or WhatsApp the provider from the app
- Rate the service after a contact, report a problem
- Keep favorites

</td>
<td valign="top">

- Create a professional profile (3 steps) and send an ID card (CIN) for verification
- Manage availability with an hourly calendar
- Share photos of their work
- See their contacts of the week and their reviews
- Find everything again on a new phone

</td>
</tr>
</table>

---

## ⚙️ How it works

<div align="center">

### 📝 Sign up &nbsp;➜&nbsp; 📍 Find &nbsp;➜&nbsp; 📞 Contact &nbsp;➜&nbsp; ⭐ Rate

</div>

| Step | What happens |
| :---: | --- |
| **1. Sign up** | Phone number (8 digits, +216) and a password. The client accepts the privacy policy at sign up; the provider accepts it on the last page of the profile form. |
| **2. Find** | The client sees **verified** providers only, near their governorate, with their next free hours. |
| **3. Contact** | Call or WhatsApp from the app. The contact is recorded. |
| **4. Rate** | A review is possible **only after a contact** from the app, so every review is tied to a real exchange. |

A provider appears to clients only after the **admin** has checked their ID card and approved the profile.

---

## ✨ Features

<table>
<tr>
<td align="center" width="33%">📍<br><b>Search and filters</b><br><sub>Trade, governorate, distance, rating, free today</sub></td>
<td align="center" width="33%">✅<br><b>Verified providers</b><br><sub>ID card checked by an admin before they are listed</sub></td>
<td align="center" width="33%">⭐<br><b>Real reviews</b><br><sub>Written by real clients, only after a contact</sub></td>
</tr>
<tr>
<td align="center">🚩<br><b>Problem reporting</b><br><sub>Five reasons, sent to the admin</sub></td>
<td align="center">📸<br><b>Photo portfolio</b><br><sub>Profile picture and up to 12 work photos</sub></td>
<td align="center">🗓️<br><b>Hourly calendar</b><br><sub>Busy hours from 8:00 to 19:00, "Free today" badge</sub></td>
</tr>
<tr>
<td align="center">🔑<br><b>Number + password</b><br><sub>No SMS needed, works on a new phone</sub></td>
<td align="center">🌍<br><b>Arabic and French</b><br><sub>Full right-to-left support</sub></td>
<td align="center">🧑‍💼<br><b>Admin website</b><br><sub>Approve, reject, suspend, hide reviews, gallery</sub></td>
</tr>
</table>

> 💳 **Provider subscription** (monthly plan to get listed) is part of the business model but **not built yet**.

---

## 🏗️ Architecture

### Overview


```mermaid
flowchart LR
    subgraph Phone["📱 Flutter app (Android / iOS)"]
        UI["Screens + widgets"]
        STATE["AppState<br/>shared state"]
        AUTH["AuthService<br/>accounts on the phone"]
        CLOUD["CloudStore<br/>database access"]
        LOCAL[("SharedPreferences<br/>+ app files")]
        UI --> STATE
        STATE --> AUTH
        STATE --> CLOUD
        STATE --> LOCAL
    end

    subgraph Firebase["☁️ Firebase project servigo-tn"]
        FAUTH["Authentication<br/>Email / Password"]
        FS[("Cloud Firestore")]
        RULES{{"Security rules"}}
        HOST["Hosting<br/>admin website"]
        RULES --- FS
    end

    ADMIN["🧑‍💼 Admin website<br/>firebase/admin"]

    CLOUD --> FAUTH
    CLOUD --> FS
    ADMIN --> FAUTH
    ADMIN --> FS
    HOST --- ADMIN
```

- The **app works on the phone first**: the profile, calendar and favorites are saved locally. The database is a bonus: if it fails, the app keeps working.
- **Authentication:** the phone number is turned into a hidden e-mail `12345678@phone.servigo.app`, used with the password in Firebase Email/Password. Users never see or use an e-mail. Passwords are never stored by the app or in Firestore (Firebase keeps a hash).
- **Security** comes from the Firestore rules (`firebase/firestore.rules`), not from the Firebase keys in the code (those are public identifiers).
- **Admin website:** plain HTML + JavaScript (no framework) in `firebase/admin`, served by Firebase Hosting. Only one admin account can write the sensitive fields.

### Data model (Firestore)

```mermaid
erDiagram
    CLIENTS ||--o{ FAVORITES : has
    CLIENTS ||--o{ CONTACTS : makes
    PROVIDERS ||--o{ CONTACTS : receives
    PROVIDERS ||--o{ REVIEWS : gets
    CLIENTS ||--o{ REVIEWS : writes
    PROVIDERS ||--o{ PHOTOS : shows
    PROVIDERS ||--o{ PRIVATE : "keeps (CIN, diploma)"
    PHONES }o--|| CLIENTS : reserves
    PHONES }o--|| PROVIDERS : reserves

    CLIENTS { string uid string phone string firstName string lastName }
    PROVIDERS { string uid string name string categoryId string governorate string verification bool suspended number ratingAvg number ratingCount list busy }
    PHONES { string id "client_12345678 or provider_12345678" string uid }
    CONTACTS { string id "clientUid_providerUid" string kind timestamp at }
    REVIEWS { string id "providerUid_clientUid" int stars string text bool hidden }
```

Other collections: `reports` (problems reported by clients) and `audit` (log of admin actions, such as opening an ID card; it can never be edited).

| Collection | Content | Who can read it |
|---|---|---|
| `providers/{uid}` | Profile, calendar (`busy`), verification status, rating | Everyone, only when verified and not suspended |
| `providers/{uid}/photos` | Profile and work photos (compressed, base64) | Owner and admin |
| `providers/{uid}/private` | **CIN and diploma** | Owner and admin only |
| `clients/{uid}` | Name, phone, `favorites` | The client and admin |
| `phones/{role}_{number}` | Reserves a number: **one account per role** | Checked at sign up |
| `contacts`, `reviews` | A review needs an existing contact | Public reviews (not hidden) |

### Rules that protect the data

- A provider **cannot** verify, suspend or rate themselves: only the admin can change `verification` and the rating fields.
- A review requires an existing contact between the two accounts.
- Photos, ID cards and diplomas are **closed to clients**.
- The audit log is append-only.

### Project structure

```text
servigo/
├── lib/
│   ├── main.dart, app.dart         Start-up, theme, language, first screen
│   ├── firebase_options.dart       Which Firebase project the app talks to
│   ├── l10n/strings.dart           All texts in French and Arabic
│   ├── models/                     Artisan, account, review, category...
│   ├── data/                       Trades, options, sample data (tests only)
│   ├── services/
│   │   ├── auth_service.dart       Accounts saved on the phone
│   │   ├── cloud_store.dart        All Firebase calls (and a no-op base class for tests)
│   │   ├── artisan_api.dart        Search, filters and sort
│   │   ├── contact_launcher.dart   Opens the phone dialer or WhatsApp
│   │   └── location_service.dart, photo_picker.dart, suggestions.dart
│   ├── state/app_state.dart        Shared state, sign in, restore on a new phone, sync
│   ├── utils/                      Phone check, calendar, opening hours, support contacts
│   ├── screens/                    Language, sign up, password, client and provider shells, profile form...
│   └── widgets/                    Cards, calendar, hours grid, report sheet...
├── firebase/
│   ├── admin/                      Admin website (index.html, app.js)
│   ├── firestore.rules             Security rules
│   ├── firebase.json, .firebaserc  Hosting and project settings
│   └── functions/                  Automatic rating (needs the paid plan, not deployed)
├── test/                           83 tests: logic and complete user flows
├── assets/                         Logo and images
├── android/ ios/ web/ ...          Platform folders
└── pubspec.yaml
```

### Key flows

- **Sign up / sign in:** `SignupScreen` → `PasswordScreen` → `AppState.signIn` → `CloudStore.authenticate`. If the number is already known in the database, the password must match.
- **New phone:** after sign in, `restoreMine()` brings back the provider profile, photos, ID card and diploma. `restoreClient()` brings back the name, favorites and contacts.
- **Visibility:** the client list shows providers with `saved == true`, `suspended == false` and `verification == 'verified'`.
- **Reviews:** a client's review is sent to `reviews/{providerUid}_{clientUid}`. The admin button "Recalculer les notes" updates `ratingAvg` and `ratingCount` (the automatic version needs the paid Firebase plan).

---

## 🎯 Objectives

> **Main objective:** build a trusted mobile marketplace that connects clients with reliable local providers in Tunisia, delivered as a working **MVP in 7 weeks**.

- 🤝 **Build trust:** providers are verified before offering their services.
- ⏱️ **Save time:** find nearby professionals through filters and geolocation.
- 📈 **Improve quality:** ratings and reports keep the standard high.
- 🌱 **Be sustainable:** monthly provider subscriptions are the main source of revenue.

---

## 💎 Value and business model

| For clients | For providers |
| --- | --- |
| Fast search, comparable offers, verified professionals and safer exchanges | A digital identity, a portfolio of their work and a steady flow of requests |

> **Business model:** providers pay a **monthly subscription** to be listed and receive requests. This is the main source of revenue.
> A possible extra is paid premium services for clients.

---

## 🧰 Tech stack

We compared **Flutter**, **React Native**, native **Kotlin** and native **Swift**, and chose Flutter 💙

| | Why Flutter |
| :---: | --- |
| 📱 | **One codebase:** a single Dart project for Android and iOS |
| ⚡ | **Fast iteration:** hot reload speeds up design and testing over 7 weeks |
| 🎨 | **Modern UI:** Material Design 3 for a clean, professional interface |
| 🔌 | **Integrations:** plugins for Firebase, geolocation, phone and WhatsApp |
| 🌍 | **Arabic, French, English:** built-in localization with right-to-left support |
| 📖 | **Open source:** solid documentation, a large community and free tooling |

| Layer | Technology |
|---|---|
| App | Flutter, Dart, Material 3 |
| Local storage | `shared_preferences`, app files (`path_provider`) |
| Authentication | Firebase Authentication (Email/Password, hidden e-mail built from the phone number) |
| Database | Cloud Firestore (photos and documents stored as compressed base64) |
| Admin website | HTML + JavaScript, Firebase Hosting |
| Plan | Firebase **Spark** (free). Storage, SMS codes and Cloud Functions need the paid **Blaze** plan |

**Environment:** Flutter 3.47 · Dart 3.13 · VS Code · Git · Claude Code · Android Studio, SDK and emulator

---

## 🚀 Getting started

```bash
# Clone the repository
git clone https://github.com/Ahmed-Mnasri1/ServiGo.git
cd ServiGo
git checkout app          # the branch with the application

# Install dependencies
flutter pub get

# Run the app (an Android emulator or phone must be connected)
flutter run
```

Before submitting changes:

```bash
flutter analyze
flutter test      # 83 tests expected
```

Build an installable Android file:

```bash
flutter build apk --release     # build/app/outputs/flutter-apk/app-release.apk
```

### Firebase

The app talks to the Firebase project written in `lib/firebase_options.dart` (and `firebase/admin/app.js` for the website). To use **your own** project: register an Android app in the Firebase console, replace the values in these two files, enable **Email/Password** sign-in, then from the `firebase/` folder:

```bash
firebase deploy --only firestore:rules --project <your-project-id>
firebase deploy --only hosting --project <your-project-id>
```

---

## 🗺️ Roadmap

| Phase | Focus | Status |
| --- | --- | :---: |
| **Strategy** | Problem, users, vision | 🟢 Done |
| **Planning** | Requirements, MVP scope | 🟢 Done |
| **UI/UX design** | Mockups, prototype | 🟢 Done |
| **Development** | App, Firebase database, admin website | 🟢 Working MVP |
| **Testing** | 83 automated tests; real-phone tests in progress | 🟡 In progress |
| **Deployment** | Store release, paid plan (SMS codes, photo storage) | ⚪ Next |

**Next steps:** run the app on real phones, real SMS or WhatsApp codes for "forgot password", photo storage (Firebase Storage), automatic rating, provider subscription, iOS and notifications.

---

## 👨‍💻 Team

<div align="center">

| Bankaji Ghassen | Manai Nour El Imen | Mnasri Ahmed |
| :---: | :---: | :---: |
| **Rkik Yassine** | **Segni Hela** | **Trabelsi Nour** |

*Mobile Application Development course · Academic year 2026/2027*
*Instructor: Dr. Maroua Nouioua*

<br>

**Made with 💙 and Flutter in Tunisia 🇹🇳**

</div>
