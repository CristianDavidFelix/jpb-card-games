import 'dart:math';

import 'package:flutter/material.dart';

import '../models/playing_card.dart';
import '../widgets/jpb_card.dart';
import 'theme.dart';

/// The app icon, drawn in code with the same deck as the game: three fanned
/// JPB cards (two backs and a heart) glowing over the night background.
///
/// `tool/generate_app_icon_test.dart` renders it to the PNGs that
/// flutter_launcher_icons turns into the Android and iOS launcher icons.
class AppIconPainter extends CustomPainter {
  const AppIconPainter({this.withBackground = true, this.scale = 1});

  /// false: cards only, on transparent, for the Android adaptive foreground.
  final bool withBackground;

  /// Size of the card fan relative to the canvas (adaptive icons need room).
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    if (withBackground) _background(canvas, s);

    canvas.save();
    canvas.translate(s / 2, s / 2);
    canvas.scale(scale);
    canvas.translate(-s / 2, -s / 2);

    // soft neon glow behind the fan
    canvas.drawCircle(
      Offset(s * 0.5, s * 0.52),
      s * 0.30,
      Paint()
        ..color = JColors.fuchsia.withValues(alpha: 0.55)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.11),
    );

    final cardW = s * 0.36;
    final cardH = cardW * kCardRatio;
    final pivot = Offset(s * 0.5, s * 0.80);
    _card(canvas, pivot, cardW, cardH, -0.36, s * -0.035, _CardKind.backCool);
    _card(canvas, pivot, cardW, cardH, 0.36, s * 0.035, _CardKind.backWarm);
    _card(canvas, pivot, cardW, cardH, 0, 0, _CardKind.heart);

    _sparkle(canvas, Offset(s * 0.80, s * 0.20), s * 0.055, JColors.amber);
    _sparkle(canvas, Offset(s * 0.19, s * 0.27), s * 0.035, JColors.cyan);
    _sparkle(canvas, Offset(s * 0.86, s * 0.62), s * 0.025, Colors.white);
    canvas.restore();
  }

  void _background(Canvas canvas, double s) {
    final rect = Rect.fromLTWH(0, 0, s, s);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(0, -0.25),
          radius: 0.95,
          colors: [JColors.violet, JColors.night2, JColors.night],
          stops: [0, 0.55, 1],
        ).createShader(rect),
    );
    // the card-back lattice, barely there
    final line = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..strokeWidth = s * 0.004;
    for (double x = -s; x < 2 * s; x += s / 9) {
      canvas.drawLine(Offset(x, 0), Offset(x + s, s), line);
      canvas.drawLine(Offset(x, s), Offset(x + s, 0), line);
    }
  }

  void _card(Canvas canvas, Offset pivot, double w, double h, double angle,
      double dx, _CardKind kind) {
    canvas.save();
    canvas.translate(pivot.dx + dx, pivot.dy);
    canvas.rotate(angle);
    final rect = Rect.fromLTWH(-w / 2, -h, w, h);
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(w * 0.11));

    canvas.drawRRect(
      rrect.shift(Offset(0, w * 0.04)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.45)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * 0.06),
    );

    switch (kind) {
      case _CardKind.backCool:
      case _CardKind.backWarm:
        final colors =
            kind == _CardKind.backCool ? JColors.blackSuit : JColors.redSuit;
        canvas.drawRRect(
          rrect,
          Paint()
            ..shader = LinearGradient(
              colors: colors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ).createShader(rect),
        );
        canvas.save();
        canvas.clipRRect(rrect);
        final line = Paint()
          ..color = Colors.white.withValues(alpha: 0.18)
          ..strokeWidth = w * 0.014;
        for (double x = -h; x < w + h; x += w / 5) {
          canvas.drawLine(Offset(rect.left + x, rect.top),
              Offset(rect.left + x + h, rect.bottom), line);
          canvas.drawLine(Offset(rect.left + x, rect.bottom),
              Offset(rect.left + x + h, rect.top), line);
        }
        canvas.restore();
        canvas.drawRRect(
          rrect.deflate(w * 0.07),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = w * 0.02
            ..color = Colors.white.withValues(alpha: 0.45),
        );
      case _CardKind.heart:
        canvas.drawRRect(rrect, Paint()..color = JColors.surface);
        canvas.drawRRect(
          rrect.deflate(w * 0.012),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = w * 0.024
            ..shader = JColors.primaryGradient.createShader(rect),
        );
        final heartSize = Size(w * 0.62, w * 0.62);
        final heartRect = Rect.fromCenter(
          center: rect.center.translate(0, h * 0.02),
          width: heartSize.width,
          height: heartSize.height,
        );
        final heart = suitPath(Suit.hearts, heartSize).shift(heartRect.topLeft);
        canvas.drawPath(
          heart,
          Paint()
            ..color = JColors.fuchsia.withValues(alpha: 0.7)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * 0.06),
        );
        canvas.drawPath(
          heart,
          Paint()..shader = suitGradient(Suit.hearts).createShader(heartRect),
        );
        // corner pips
        for (final corner in [
          Offset(rect.left + w * 0.17, rect.top + w * 0.17),
          Offset(rect.right - w * 0.17, rect.bottom - w * 0.17),
        ]) {
          final pip = Size(w * 0.16, w * 0.16);
          canvas.drawPath(
            suitPath(Suit.diamonds, pip)
                .shift(corner - Offset(pip.width / 2, pip.height / 2)),
            Paint()..shader = JColors.goldGradient.createShader(rect),
          );
        }
    }
    canvas.restore();
  }

  /// Four-point star.
  void _sparkle(Canvas canvas, Offset c, double r, Color color) {
    final p = Path();
    for (var i = 0; i < 8; i++) {
      final a = i * pi / 4 - pi / 2;
      final rr = i.isEven ? r : r * 0.28;
      final pt = c + Offset(cos(a) * rr, sin(a) * rr);
      i == 0 ? p.moveTo(pt.dx, pt.dy) : p.lineTo(pt.dx, pt.dy);
    }
    p.close();
    canvas.drawPath(
      p,
      Paint()
        ..color = color.withValues(alpha: 0.6)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.35),
    );
    canvas.drawPath(p, Paint()..color = color);
  }

  @override
  bool shouldRepaint(AppIconPainter oldDelegate) =>
      oldDelegate.withBackground != withBackground ||
      oldDelegate.scale != scale;
}

enum _CardKind { backCool, backWarm, heart }
