import 'package:flutter/material.dart';

import 'app.dart';
import 'di/service_locator.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final locator = await ServiceLocator.create();
  runApp(FormlyApp(locator: locator));
}
