import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'src/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  String? initializationError;
  final FirebaseOptions options = DefaultFirebaseOptions.currentPlatform;
  try {
    if (_isPlaceholderFirebaseConfig(options)) {
      throw StateError(
        'Firebase is not configured. Run `flutterfire configure` and update firebase_options.dart.',
      );
    }
    await Firebase.initializeApp(options: options);
  } catch (error) {
    initializationError = error.toString();
  }

  runApp(FreshTrackApp(initializationError: initializationError));
}

bool _isPlaceholderFirebaseConfig(FirebaseOptions options) {
  final List<String?> values = <String?>[
    options.apiKey,
    options.appId,
    options.messagingSenderId,
    options.projectId,
    options.storageBucket,
    if (kIsWeb) options.authDomain,
  ];

  return values.any(
    (String? value) =>
        value == null || value.isEmpty || value.contains('REPLACE_ME'),
  );
}
