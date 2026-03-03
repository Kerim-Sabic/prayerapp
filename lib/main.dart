import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/app_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final controller = AppController();

  runApp(
    ChangeNotifierProvider<AppController>.value(
      value: controller,
      child: const PrayerApp(),
    ),
  );

  unawaited(controller.bootstrap());
}
