import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('generate launcher icons', () async {
    final sizes = {
      'assets/images/isked_logo.png': 512,
      'android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png': 192,
      'android/app/src/main/res/mipmap-xxxhdpi/ic_launcher_round.png': 192,
      'android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png': 144,
      'android/app/src/main/res/mipmap-xxhdpi/ic_launcher_round.png': 144,
      'android/app/src/main/res/mipmap-xhdpi/ic_launcher.png': 96,
      'android/app/src/main/res/mipmap-xhdpi/ic_launcher_round.png': 96,
      'android/app/src/main/res/mipmap-hdpi/ic_launcher.png': 72,
      'android/app/src/main/res/mipmap-hdpi/ic_launcher_round.png': 72,
      'android/app/src/main/res/mipmap-mdpi/ic_launcher.png': 48,
      'android/app/src/main/res/mipmap-mdpi/ic_launcher_round.png': 48,
    };

    for (final entry in sizes.entries) {
      final size = entry.value.toDouble();
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, size, size));

      _drawLogo(canvas, size);

      final picture = recorder.endRecording();
      final image = await picture.toImage(size.toInt(), size.toInt());
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      final bytes = byteData!.buffer.asUint8List();

      final file = File(entry.key);
      await file.parent.create(recursive: true);
      await file.writeAsBytes(bytes);
    }
  });
}

void _drawLogo(Canvas canvas, double size) {
  const warmCream = Color(0xFFFAF6EE);
  const coralOrange = Color(0xFFFF5A36);
  const brightYellow = Color(0xFFFFC800);
  const tealMint = Color(0xFF00C9A7);
  const softBlue = Color(0xFF5C88DA);
  const pinkRose = Color(0xFFF46090);
  const lavenderPurple = Color(0xFFA855F7);
  const darkOutline = Color(0xFF1E293B);

  // 100% Transparent Background - scale coordinate space for centered calendar mark
  final scale = (size * 0.88) / 100.0;
  final offsetX = (size - 100.0 * scale) / 2;
  final offsetY = (size - 100.0 * scale) / 2;

  canvas.save();
  canvas.translate(offsetX, offsetY);

  final strokeWidth = 3.2 * scale;
  final outlinePaint = Paint()
    ..color = darkOutline
    ..style = PaintingStyle.stroke
    ..strokeWidth = strokeWidth;

  // Calendar Main Body Page (Warm Cream)
  final pageRect = Rect.fromLTWH(14 * scale, 18 * scale, 68 * scale, 68 * scale);
  final pageRRect = RRect.fromRectAndRadius(pageRect, Radius.circular(16 * scale));
  final pagePaint = Paint()..color = warmCream;
  canvas.drawRRect(pageRRect, pagePaint);

  // Top Calendar Header Banner (Coral Orange)
  final bannerPath = Path();
  bannerPath.addRRect(
    RRect.fromRectAndCorners(
      Rect.fromLTWH(14 * scale, 18 * scale, 68 * scale, 24 * scale),
      topLeft: Radius.circular(16 * scale),
      topRight: Radius.circular(16 * scale),
    ),
  );
  final bannerPaint = Paint()..color = coralOrange;
  canvas.drawPath(bannerPath, bannerPaint);

  // Banner dividing stroke
  canvas.drawLine(
    Offset(14 * scale, 42 * scale),
    Offset(82 * scale, 42 * scale),
    outlinePaint,
  );

  // Page Outer Border
  canvas.drawRRect(pageRRect, outlinePaint);

  // 3. Top Binder Spiral Rings (Left & Right Yellow Pins)
  final ringPaint = Paint()..color = brightYellow;
  final ringStrokePaint = Paint()
    ..color = darkOutline
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.6 * scale;

  // Left Ring
  final leftRing = RRect.fromRectAndRadius(
    Rect.fromLTWH(26 * scale, 8 * scale, 12 * scale, 20 * scale),
    Radius.circular(6 * scale),
  );
  canvas.drawRRect(leftRing, ringPaint);
  canvas.drawRRect(leftRing, ringStrokePaint);

  // Right Ring
  final rightRing = RRect.fromRectAndRadius(
    Rect.fromLTWH(58 * scale, 8 * scale, 12 * scale, 20 * scale),
    Radius.circular(6 * scale),
  );
  canvas.drawRRect(rightRing, ringPaint);
  canvas.drawRRect(rightRing, ringStrokePaint);

  // 4. 6-Tile Schedule Grid Blocks inside Calendar
  final blockOutline = Paint()
    ..color = darkOutline
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.6 * scale;

  void drawTile(double x, double y, Color color) {
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(x * scale, y * scale, 16 * scale, 13 * scale),
      Radius.circular(4 * scale),
    );
    canvas.drawRRect(rrect, Paint()..color = color);
    canvas.drawRRect(rrect, blockOutline);
  }

  // Row 1
  drawTile(20, 50, coralOrange);
  drawTile(40, 50, tealMint);
  drawTile(60, 50, brightYellow);

  // Row 2
  drawTile(20, 67, softBlue);
  drawTile(40, 67, pinkRose);
  drawTile(60, 67, lavenderPurple);

  canvas.restore();
}
