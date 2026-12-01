// Renders AppIconPainter to the PNGs used by flutter_launcher_icons.
//
//   flutter test tool/generate_app_icon_test.dart
//   dart run flutter_launcher_icons
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:juegosparabeber/app/app_icon_painter.dart';

Future<void> _render(AppIconPainter painter, String path,
    {double size = 1024}) async {
  final recorder = ui.PictureRecorder();
  painter.paint(Canvas(recorder), Size(size, size));
  final image =
      await recorder.endRecording().toImage(size.toInt(), size.toInt());
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync(bytes!.buffer.asUint8List());
}

void main() {
  testWidgets('generate app icon', (tester) async {
    await tester.runAsync(() async {
      await _render(const AppIconPainter(), 'assets/icon/app_icon.png');
      // Android adaptive icons crop to the middle ~66%, so the fan shrinks
      await _render(
        const AppIconPainter(withBackground: false, scale: 0.72),
        'assets/icon/app_icon_foreground.png',
      );
    });
  });
}
