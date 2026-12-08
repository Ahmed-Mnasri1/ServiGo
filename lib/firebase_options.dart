import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

/// Réglages Firebase de l'app Android (projet servigo-tn).
///
/// Ces valeurs sont publiques par conception : elles identifient l'app, elles
/// ne donnent aucun accès. La sécurité vient des règles Firestore.
/// shortcut: Android seulement ; ajouter iOS (`flutterfire configure`) avant de publier sur l'App Store.
class DefaultFirebaseOptions {
  static const FirebaseOptions currentPlatform = FirebaseOptions(
    apiKey: 'AIzaSyCxomFnbTB4hId-K7pvpsz-_BU-2yXuYg8',
    appId: '1:626775592727:android:4a9e76b05cd208dba27152',
    messagingSenderId: '626775592727',
    projectId: 'servigo-tn',
    storageBucket: 'servigo-tn.firebasestorage.app',
  );
}
