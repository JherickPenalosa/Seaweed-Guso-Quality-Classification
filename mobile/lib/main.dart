import 'package:flutter/material.dart';

import 'app/app.dart';
import 'providers/settings_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final lightMode = await SettingsProvider.loadLightMode();
  runApp(GusoMobileApp(lightMode: lightMode));
}
