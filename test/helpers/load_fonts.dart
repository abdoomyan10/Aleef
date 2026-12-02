import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> loadCairoFonts() async {
  final loader = FontLoader('Cairo')
    ..addFont(_fileByteData('assets/fonts/Cairo-Regular.ttf'))
    ..addFont(_fileByteData('assets/fonts/Cairo-SemiBold.ttf'))
    ..addFont(_fileByteData('assets/fonts/Cairo-Bold.ttf'));
  await loader.load();
}

Future<ByteData> _fileByteData(String path) async {
  final bytes = await File(path).readAsBytes();
  return ByteData.sublistView(bytes);
}
