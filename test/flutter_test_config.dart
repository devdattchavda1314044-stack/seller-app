import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Loads the real fonts from the Flutter SDK. The default test font is about
/// twice as wide, so rows that fit on a phone would overflow here.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final Directory fonts = Directory(
    '${Platform.environment['FLUTTER_ROOT']}'
    '/bin/cache/artifacts/material_fonts',
  );
  Future<void> load(String family, List<String> files) {
    final FontLoader loader = FontLoader(family);
    for (final String file in files) {
      loader.addFont(
        File('${fonts.path}/$file').readAsBytes().then(ByteData.sublistView),
      );
    }
    return loader.load();
  }

  const List<String> roboto = [
    'Roboto-Regular.ttf',
    'Roboto-Medium.ttf',
    'Roboto-Bold.ttf',
  ];
  // Poppins is not bundled with the app, which falls back to Roboto.
  await Future.wait([
    load('Roboto', roboto),
    load('Poppins', roboto),
    load('MaterialIcons', ['MaterialIcons-Regular.otf']),
  ]);
  await testMain();
}
