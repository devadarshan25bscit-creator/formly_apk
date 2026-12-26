import 'package:flutter/material.dart';

import 'app.dart';
import 'core/config/firebase_bootstrap.dart';
import 'di/service_locator.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initializes in offline-first mode until `flutterfire configure` generates
  // `lib/firebase_options.dart`. See FIREBASE_SETUP.md to enable live sync.
  await FirebaseBootstrap.initialize();

  final locator = await ServiceLocator.create();
  runApp(FormlyApp(locator: locator));
}
