import 'dart:io';
import 'dart:ui' as ui;

import 'package:app_ui/app_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> loadGalleryFonts() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final (family, asset) in [
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold'])
      (AppText.sansFamily, 'Onest/Onest-$weight.ttf'),
    (AppText.serifFamily, 'Literata/Literata-Variable.ttf'),
    (AppText.serifFamily, 'Literata/Literata-Italic-Variable.ttf'),
  ]) {
    final path = 'packages/app_ui/assets/fonts/$asset';
    final bytes = !kIsWeb && Platform.isWindows
        ? File(path).readAsBytesSync()
        : Uint8List.sublistView(await rootBundle.load(path));
    await ui.loadFontFromList(
      bytes,
      fontFamily: family,
    );
  }
}
