import 'package:flutter/material.dart';

import 'app.dart';
import 'core/di/injection.dart';
import 'core/notifications/reminder_scheduler.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();

  final scheduler = getIt<ReminderScheduler>();
  await scheduler.initialize();
  await scheduler.requestPermissions();
  await scheduler.rebuildAll();

  runApp(const AleefApp());
}
