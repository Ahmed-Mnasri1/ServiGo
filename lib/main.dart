import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'firebase_options.dart';
import 'services/cloud_store.dart';
import 'state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // The shared database is optional: without it, everything stays on the phone.
  CloudStore cloud = const CloudStore();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    cloud = const FirebaseCloudStore();
  } catch (e) {
    debugPrint('Firebase unavailable: $e');
  }
  // Profiles, reviews and contacts are saved on the phone.
  final prefs = await SharedPreferences.getInstance();
  final state = AppState(prefs: prefs, cloud: cloud);
  // A signed in user goes straight to the home screen.
  state.resumeCloud();
  runApp(ServiGoApp(state: state));
}
