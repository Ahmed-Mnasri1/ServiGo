<div align="center">

# 🛠️ ServiGo

### *Find the right professional, easily.*

A mobile marketplace that connects **clients** with trusted local **service providers** in Tunisia 🇹🇳

<br>

![Flutter](https://img.shields.io/badge/Flutter-3.47-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.13-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Material 3](https://img.shields.io/badge/Material_Design-3-757575?style=for-the-badge&logo=materialdesign&logoColor=white)
![Platforms](https://img.shields.io/badge/Platforms-Android%20%7C%20iOS-3DDC84?style=for-the-badge&logo=android&logoColor=white)
![Status](https://img.shields.io/badge/Status-Week_1-orange?style=for-the-badge)

<br>

[Problem](#-the-problem) •
[Users](#-who-is-it-for) •
[How it works](#%EF%B8%8F-how-it-works) •
[Features](#-features) •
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

ServiGo is built for two kinds of users:

<table>
<tr>
<th width="50%">🙋 Clients</th>
<th width="50%">🧑‍🔧 Service providers (prestataires)</th>
</tr>
<tr>
<td valign="top">

- Describe a need and create a request
- Compare nearby professionals
- Rate the service and report a problem

</td>
<td valign="top">

- Create a verified professional profile
- Receive requests and manage availability
- Share photos and videos of their work

</td>
</tr>
</table>

---

## ⚙️ How it works

<div align="center">

### 📝 Request &nbsp;➜&nbsp; 📍 Find &nbsp;➜&nbsp; ⚖️ Compare &nbsp;➜&nbsp; ⭐ Rate

</div>

| Step | What the client does |
| :---: | --- |
| **1. Request** | Describes what they need |
| **2. Find** | Sees verified providers nearby |
| **3. Compare** | Compares offers and profiles |
| **4. Rate** | Rates the service once the job is done |

---

## ✨ Features

<table>
<tr>
<td align="center" width="33%">📍<br><b>Location-based search</b><br><sub>Find professionals near you</sub></td>
<td align="center" width="33%">✅<br><b>Verified providers</b><br><sub>Checked before they offer services</sub></td>
<td align="center" width="33%">⭐<br><b>Ratings and reviews</b><br><sub>Honest feedback from real clients</sub></td>
</tr>
<tr>
<td align="center">🚩<br><b>Problem reporting</b><br><sub>Recourse when a job goes wrong</sub></td>
<td align="center">📸<br><b>Photo and video portfolio</b><br><sub>Providers show their past work</sub></td>
<td align="center">💳<br><b>Provider subscription</b><br><sub>Monthly plan to get listed</sub></td>
</tr>
</table>

---

## 🎯 Objectives

> **Main objective:** build a trusted mobile marketplace that connects clients with reliable local providers in Tunisia, delivered as a working **MVP in 7 weeks**.

- 🤝 **Build trust:** providers are verified before offering their services.
- ⏱️ **Save time:** find nearby professionals through geolocation.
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
| 🔌 | **Integrations:** plugins for Google Maps, Firebase Cloud Messaging and payments |
| 🌍 | **Arabic, French, English:** built-in localization with right-to-left support |
| 📖 | **Open source:** solid documentation, a large community and free tooling |

**Environment:** Flutter 3.47 · Dart 3.13 · VS Code · Git · Claude Code · Android Studio, SDK and emulator *(coming)*

### Project structure

```text
servigo/
├── lib/
│   ├── main.dart              # App entry point
│   ├── app.dart               # Root widget
│   ├── screens/
│   │   └── home_screen.dart
│   ├── widgets/
│   │   └── service_card.dart
│   └── theme/
│       └── app_theme.dart
├── assets/
│   └── images/
│       └── logo.png
└── pubspec.yaml
```

---

## 🚀 Getting started

```bash
# Clone the repository
git clone https://github.com/Ahmed-Mnasri1/ServiGo.git
cd ServiGo

# Install dependencies
flutter pub get

# Run the app
flutter run
```

Before submitting changes:

```bash
flutter analyze
flutter test
```

---

## 🗺️ Roadmap

| Phase | Focus | Status |
| --- | --- | :---: |
| **Strategy** | Problem, users, vision | 🟢 In progress |
| **Planning** | Requirements, MVP scope | ⚪ Next |
| **UI/UX design** | Mockups, prototype | ⚪ Planned |
| **Development** | Frontend, backend, API | ⚪ Planned |
| **Testing** | Functional and usability tests | ⚪ Planned |
| **Deployment** | Build, release, updates | ⚪ Planned |

> 📍 **We are here: week 1.** Next: finalize the requirements, design the user flows and mockups, then build the MVP over the remaining 6 weeks.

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
