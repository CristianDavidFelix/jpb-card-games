import 'dart:math';

import 'package:flutter/material.dart';

import '../app/theme.dart';

/// Vaso del centro de la Ruleta. Se llena una capa por cada K (0..4).
class CenterCup extends StatefulWidget {
  const CenterCup({super.key, required this.kings, this.size = 110});
  final int kings;
  final double size;

  @override
  State<CenterCup> createState() => _CenterCupState();
}

class _CenterCupState extends State<CenterCup>
    with SingleTickerProviderStateMixin {
  late final AnimationController _wave = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  )..repeat();

  @override
  void dispose() {
    _wave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: (widget.kings.clamp(0, 4)) / 4),
      duration: const Duration(milliseconds: 1400),
      curve: Curves.easeOutBack,
      builder: (context, fill, _) => AnimatedBuilder(
        animation: _wave,
        builder: (context, _) => CustomPaint(
          size: Size(widget.size, widget.size * 1.15),
          painter: _CupPainter(fill.clamp(0.0, 1.05), _wave.value),
        ),
      ),
    );
  }
}

class _CupPainter extends CustomPainter {
  _CupPainter(this.fill, this.t);
  final double fill;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final top = h * 0.08, bottom = h * 0.95;
    final glass = Path()
      ..moveTo(w * 0.12, top)
      ..lineTo(w * 0.88, top)
      ..lineTo(w * 0.76, bottom)
      ..quadraticBezierTo(w * 0.5, bottom + h * 0.04, w * 0.24, bottom)
      ..close();

    // halo
    canvas.drawPath(
      glass,
      Paint()
        ..color = JColors.amber.withValues(alpha: 0.10 + 0.25 * fill)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );
    // vidrio
    canvas.drawPath(
        glass, Paint()..color = Colors.white.withValues(alpha: 0.07));

    // líquido
    if (fill > 0.001) {
      canvas.save();
      canvas.clipPath(glass);
      final level = bottom - (bottom - top) * min(fill, 1.0) * 0.92;
      final liquid = Path()..moveTo(0, level);
      for (double x = 0; x <= w; x += 2) {
        liquid.lineTo(
            x, level + sin((x / w) * 2 * pi * 1.5 + t * 2 * pi) * h * 0.02);
      }
      liquid
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close();
      final rect = Rect.fromLTRB(0, level, w, h);
      canvas.drawPath(
        liquid,
        Paint()
          ..shader = const LinearGradient(
            colors: [JColors.amber, Color(0xFFFF8A00)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ).createShader(rect),
      );
      // espuma
      canvas.drawRect(
        Rect.fromLTWH(0, level - h * 0.035, w, h * 0.05),
        Paint()..color = Colors.white.withValues(alpha: 0.85),
      );
      // burbujas
      final bubble = Paint()..color = Colors.white.withValues(alpha: 0.5);
      for (var i = 0; i < 6; i++) {
        final bx = w * (0.3 + 0.08 * i);
        final span = bottom - level;
        final by = bottom - ((t + i * 0.17) % 1.0) * span;
        if (by > level) canvas.drawCircle(Offset(bx, by), w * 0.018, bubble);
      }
      canvas.restore();
    }

    // borde del vaso
    canvas.drawPath(
      glass,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = Colors.white.withValues(alpha: 0.7),
    );
    // reflejo
    canvas.drawLine(
      Offset(w * 0.22, top + h * 0.08),
      Offset(w * 0.3, bottom - h * 0.12),
      Paint()
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: 0.35),
    );
  }

  @override
  bool shouldRepaint(_CupPainter old) => old.fill != fill || old.t != t;
}
