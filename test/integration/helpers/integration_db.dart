import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:template/core/database/app_database.dart';
import 'package:template/core/database/database_opener.dart';

Future<AppDatabase> openMemoryDb() async {
  final db = AppDatabase.open(MemoryDatabaseOpener());
  await db.customSelect('SELECT 1').get();
  return db;
}

/// Opens (or creates) a file-backed DB for reopen/persistence tests.
Future<AppDatabase> openFileDb(File file) async {
  final db = AppDatabase(NativeDatabase(file));
  await db.customSelect('SELECT 1').get();
  return db;
}

Future<File> tempDbFile() async {
  final dir = await Directory.systemTemp.createTemp('aleef_it_');
  addTearDown(() async {
    if (await dir.exists()) await dir.delete(recursive: true);
  });
  return File(p.join(dir.path, 'clinic.sqlite'));
}
