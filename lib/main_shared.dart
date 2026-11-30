import 'package:flutter/widgets.dart';

import 'app/app.dart';
import 'src/core/di/app_initializer.dart';

Future<void> startApp() async {
  final bootstrap = await AppInitializer.init();
  runApp(
    KokFitApp(
      startLocale: bootstrap.startLocale,
      themeMode: bootstrap.themeMode,
    ),
  );
}
