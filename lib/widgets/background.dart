import 'dart:math';

import 'package:flutter/material.dart';

import '../app/theme.dart';

/// Fondo "mesh gradient" animado: manchas de luz neón que flotan lento.
class PartyBackground extends StatefulWidget {
  const PartyBackground({super.key, required this.child, this.accent});

  final Widget child;

  /// Color extra opcional (p. ej. rojo cuando hay alarma).
  final Color? accent;

  @override
  State<PartyBackground> createState() => _PartyBackgroundState();
}

class _PartyBackgroundState extends State<PartyBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) => CustomPaint(
              painter: _MeshPainter(_c.value, widget.accent),
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _Blob {
  const _Blob(this.color, this.x, this.y, this.r, this.orbit, this.phase);
  final Color color;
  final double x, y, r, orbit, phase;
}

class _MeshPainter extends CustomPainter {
  _MeshPainter(this.t, this.accent);
  final double t;
  final Color? accent;

  static const _blobs = [
    _Blob(JColors.violet, 0.15, 0.15, 0.75, 0.10, 0.0),
    _Blob(JColors.fuchsia, 0.90, 0.30, 0.65, 0.12, 1.7),
    _Blob(JColors.indigo, 0.25, 0.85, 0.70, 0.08, 3.1),
    _Blob(JColors.cyan, 0.85, 0.95, 0.45, 0.10, 4.4),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          colors: [JColors.night, JColors.night2],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(rect),
    );
    final base = size.shortestSide;
    final a = t * 2 * pi;
    final blobs = [
      ..._blobs,
      if (accent != null) _Blob(accent!, 0.5, 0.45, 0.9, 0.05, 0.5),
    ];
    for (final b in blobs) {
      final c = Offset(
        size.width * (b.x + b.orbit * sin(a + b.phase)),
        size.height * (b.y + b.orbit * cos(a * 0.8 + b.phase)),
      );
      final r = base * b.r;
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..shader = RadialGradient(
            colors: [
              b.color.withValues(alpha: 0.42),
              b.color.withValues(alpha: 0.0),
            ],
          ).createShader(Rect.fromCircle(center: c, radius: r)),
      );
    }
  }

  @override
  bool shouldRepaint(_MeshPainter old) => old.t != t || old.accent != accent;
}
