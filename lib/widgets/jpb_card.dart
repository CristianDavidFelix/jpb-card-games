import 'dart:math';

import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../models/playing_card.dart';

/// Baraja exclusiva JPB: cartas oscuras con acentos neón.
/// Rojos = fucsia→coral, negros = cian→índigo. Todo vectorial.

const double kCardRatio = 1.4; // alto = ancho * 1.4

List<Color> suitColors(Suit s) => s.isRed ? JColors.redSuit : JColors.blackSuit;

LinearGradient suitGradient(Suit s) => LinearGradient(
      colors: suitColors(s),
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

// ---------------------------------------------------------------------------
// Formas de los palos (en un cuadro de w x h)
// ---------------------------------------------------------------------------
Path suitPath(Suit suit, Size size) {
  final w = size.width, h = size.height;
  final p = Path();
  switch (suit) {
    case Suit.hearts:
      p
        ..moveTo(0.5 * w, 0.92 * h)
        ..cubicTo(0.15 * w, 0.66 * h, 0, 0.47 * h, 0, 0.30 * h)
        ..cubicTo(0, 0.12 * h, 0.14 * w, 0.03 * h, 0.28 * w, 0.03 * h)
        ..cubicTo(0.39 * w, 0.03 * h, 0.47 * w, 0.10 * h, 0.5 * w, 0.19 * h)
        ..cubicTo(0.53 * w, 0.10 * h, 0.61 * w, 0.03 * h, 0.72 * w, 0.03 * h)
        ..cubicTo(0.86 * w, 0.03 * h, w, 0.12 * h, w, 0.30 * h)
        ..cubicTo(w, 0.47 * h, 0.85 * w, 0.66 * h, 0.5 * w, 0.92 * h)
        ..close();
    case Suit.diamonds:
      p
        ..moveTo(0.5 * w, 0)
        ..quadraticBezierTo(0.68 * w, 0.30 * h, 0.9 * w, 0.5 * h)
        ..quadraticBezierTo(0.68 * w, 0.70 * h, 0.5 * w, h)
        ..quadraticBezierTo(0.32 * w, 0.70 * h, 0.1 * w, 0.5 * h)
        ..quadraticBezierTo(0.32 * w, 0.30 * h, 0.5 * w, 0)
        ..close();
    case Suit.spades:
      p
        ..moveTo(0.5 * w, 0.02 * h)
        ..cubicTo(0.85 * w, 0.30 * h, w, 0.45 * h, w, 0.60 * h)
        ..cubicTo(w, 0.76 * h, 0.87 * w, 0.84 * h, 0.73 * w, 0.84 * h)
        ..cubicTo(0.63 * w, 0.84 * h, 0.56 * w, 0.79 * h, 0.53 * w, 0.72 * h)
        ..quadraticBezierTo(0.56 * w, 0.90 * h, 0.68 * w, 0.98 * h)
        ..lineTo(0.32 * w, 0.98 * h)
        ..quadraticBezierTo(0.44 * w, 0.90 * h, 0.47 * w, 0.72 * h)
        ..cubicTo(0.44 * w, 0.79 * h, 0.37 * w, 0.84 * h, 0.27 * w, 0.84 * h)
        ..cubicTo(0.13 * w, 0.84 * h, 0, 0.76 * h, 0, 0.60 * h)
        ..cubicTo(0, 0.45 * h, 0.15 * w, 0.30 * h, 0.5 * w, 0.02 * h)
        ..close();
    case Suit.clubs:
      final r = 0.215 * w;
      p
        ..addOval(Rect.fromCircle(center: Offset(0.5 * w, 0.26 * h), radius: r))
        ..addOval(
            Rect.fromCircle(center: Offset(0.25 * w, 0.57 * h), radius: r))
        ..addOval(
            Rect.fromCircle(center: Offset(0.75 * w, 0.57 * h), radius: r))
        ..addOval(Rect.fromCircle(
            center: Offset(0.5 * w, 0.52 * h), radius: 0.14 * w))
        ..moveTo(0.46 * w, 0.58 * h)
        ..quadraticBezierTo(0.44 * w, 0.88 * h, 0.32 * w, 0.98 * h)
        ..lineTo(0.68 * w, 0.98 * h)
        ..quadraticBezierTo(0.56 * w, 0.88 * h, 0.54 * w, 0.58 * h)
        ..close();
  }
  return p;
}

class SuitIcon extends StatelessWidget {
  const SuitIcon(this.suit, {super.key, required this.size, this.glow = false});
  final Suit suit;
  final double size;
  final bool glow;

  @override
  Widget build(BuildContext context) => CustomPaint(
        size: Size.square(size),
        painter: _SuitPainter(suit, glow),
      );
}

class _SuitPainter extends CustomPainter {
  _SuitPainter(this.suit, this.glow);
  final Suit suit;
  final bool glow;

  @override
  void paint(Canvas canvas, Size size) {
    final path = suitPath(suit, size);
    final rect = Offset.zero & size;
    if (glow) {
      canvas.drawPath(
        path,
        Paint()
          ..color = suitColors(suit).first.withValues(alpha: 0.7)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, size.width * 0.12),
      );
    }
    canvas.drawPath(
        path, Paint()..shader = suitGradient(suit).createShader(rect));
  }

  @override
  bool shouldRepaint(_SuitPainter old) => old.suit != suit || old.glow != glow;
}

// ---------------------------------------------------------------------------
// Íconos de figuras: J = estrella, Q = tiara, K = corona
// ---------------------------------------------------------------------------
class _FaceGlyphPainter extends CustomPainter {
  _FaceGlyphPainter(this.rank, this.suit);
  final Rank rank;
  final Suit suit;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final p = Path();
    if (rank == Rank.king) {
      p
        ..moveTo(0.1 * w, 0.74 * h)
        ..lineTo(0.08 * w, 0.34 * h)
        ..lineTo(0.31 * w, 0.54 * h)
        ..lineTo(0.5 * w, 0.20 * h)
        ..lineTo(0.69 * w, 0.54 * h)
        ..lineTo(0.92 * w, 0.34 * h)
        ..lineTo(0.9 * w, 0.74 * h)
        ..close()
        ..addRRect(RRect.fromRectAndRadius(
            Rect.fromLTWH(0.1 * w, 0.79 * h, 0.8 * w, 0.09 * h),
            Radius.circular(0.03 * w)))
        ..addOval(Rect.fromCircle(
            center: Offset(0.08 * w, 0.30 * h), radius: 0.06 * w))
        ..addOval(Rect.fromCircle(
            center: Offset(0.5 * w, 0.15 * h), radius: 0.07 * w))
        ..addOval(Rect.fromCircle(
            center: Offset(0.92 * w, 0.30 * h), radius: 0.06 * w));
    } else if (rank == Rank.queen) {
      p
        ..moveTo(0.08 * w, 0.74 * h)
        ..quadraticBezierTo(0.5 * w, 0.56 * h, 0.92 * w, 0.74 * h)
        ..lineTo(0.92 * w, 0.86 * h)
        ..quadraticBezierTo(0.5 * w, 0.68 * h, 0.08 * w, 0.86 * h)
        ..close();
      const gems = [
        [0.16, 0.58, 0.06],
        [0.32, 0.45, 0.08],
        [0.5, 0.31, 0.11],
        [0.68, 0.45, 0.08],
        [0.84, 0.58, 0.06],
      ];
      for (final g in gems) {
        p.addOval(Rect.fromCircle(
            center: Offset(g[0] * w, g[1] * h), radius: g[2] * w));
      }
    } else {
      // Estrella de 5 puntas
      final c = Offset(0.5 * w, 0.54 * h);
      final outer = 0.46 * w, inner = 0.2 * w;
      for (var i = 0; i < 10; i++) {
        final r = i.isEven ? outer : inner;
        final a = -pi / 2 + i * pi / 5;
        final pt = c + Offset(cos(a) * r, sin(a) * r);
        if (i == 0) {
          p.moveTo(pt.dx, pt.dy);
        } else {
          p.lineTo(pt.dx, pt.dy);
        }
      }
      p.close();
    }
    final rect = Offset.zero & size;
    canvas.drawPath(
      p,
      Paint()
        ..color = suitColors(suit).first.withValues(alpha: 0.6)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * 0.08),
    );
    canvas.drawPath(p, Paint()..shader = suitGradient(suit).createShader(rect));
  }

  @override
  bool shouldRepaint(_FaceGlyphPainter old) =>
      old.rank != rank || old.suit != suit;
}

// ---------------------------------------------------------------------------
// Texto con degradado
// ---------------------------------------------------------------------------
class GradientText extends StatelessWidget {
  const GradientText(this.text,
      {super.key, required this.gradient, required this.style});
  final String text;
  final Gradient gradient;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => ShaderMask(
        blendMode: BlendMode.srcIn,
        shaderCallback: (b) => gradient.createShader(Offset.zero & b.size),
        child: Text(text, style: style),
      );
}

// ---------------------------------------------------------------------------
// Cara de la carta
// ---------------------------------------------------------------------------
class CardFace extends StatelessWidget {
  const CardFace(this.card, {super.key, required this.width});
  final PlayingCard card;
  final double width;

  static const _faceNames = {
    Rank.jack: 'JOTA',
    Rank.queen: 'REINA',
    Rank.king: 'REY',
  };

  @override
  Widget build(BuildContext context) {
    final w = width, h = width * kCardRatio;
    final colors = suitColors(card.suit);
    final grad = suitGradient(card.suit);
    final small = w < 56;

    Widget corner() => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GradientText(card.rank.label,
                gradient: grad, style: JText.title(w * (small ? 0.30 : 0.2))),
            SizedBox(height: w * 0.01),
            SuitIcon(card.suit, size: w * (small ? 0.2 : 0.13)),
          ],
        );

    Widget center;
    if (card.rank == Rank.ace) {
      center = Container(
        width: w * 0.62,
        height: w * 0.62,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
              color: colors.first.withValues(alpha: 0.5), width: w * 0.012),
        ),
        child: SuitIcon(card.suit, size: w * 0.36, glow: true),
      );
    } else if (card.rank.isFace) {
      center = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomPaint(
            size: Size.square(w * 0.46),
            painter: _FaceGlyphPainter(card.rank, card.suit),
          ),
          SizedBox(height: w * 0.03),
          Text(
            _faceNames[card.rank]!,
            style: JText.text(w * 0.085,
                    weight: FontWeight.w800,
                    color: Colors.white.withValues(alpha: 0.75))
                .copyWith(letterSpacing: w * 0.03),
          ),
        ],
      );
    } else {
      center = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GradientText(card.rank.label,
              gradient: grad,
              style: JText.title(w * 0.42).copyWith(shadows: [
                Shadow(
                    color: colors.first.withValues(alpha: 0.6),
                    blurRadius: w * 0.12),
              ])),
          SuitIcon(card.suit, size: w * 0.18, glow: true),
        ],
      );
    }

    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(w * 0.1),
        gradient: const LinearGradient(
          colors: [Color(0xFF241B4A), Color(0xFF120C28)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
            color: colors.first.withValues(alpha: 0.55),
            width: max(1.0, w * 0.018)),
        boxShadow: [
          BoxShadow(
            color: colors.first.withValues(alpha: 0.22),
            blurRadius: w * 0.22,
            offset: Offset(0, w * 0.05),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(w * 0.1),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(painter: _FacePatternPainter(colors.first)),
            ),
            if (!small) ...[
              Positioned(left: w * 0.07, top: w * 0.06, child: corner()),
              Positioned(
                right: w * 0.07,
                bottom: w * 0.06,
                child: Transform.rotate(angle: pi, child: corner()),
              ),
              Center(child: center),
            ] else
              Center(child: corner()),
          ],
        ),
      ),
    );
  }
}

class _FacePatternPainter extends CustomPainter {
  _FacePatternPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.05)
      ..strokeWidth = 1;
    final step = size.width / 7;
    for (double x = -size.height; x < size.width; x += step) {
      canvas.drawLine(
          Offset(x, size.height), Offset(x + size.height, 0), paint);
    }
    // brillo superior
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.6, -0.8),
          radius: 1.0,
          colors: [
            Colors.white.withValues(alpha: 0.07),
            Colors.white.withValues(alpha: 0.0),
          ],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_FacePatternPainter old) => old.color != color;
}

// ---------------------------------------------------------------------------
// Reverso de la carta
// ---------------------------------------------------------------------------
class CardBack extends StatelessWidget {
  const CardBack({super.key, required this.width, this.highlight = false});
  final double width;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final w = width, h = width * kCardRatio;
    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(w * 0.1),
        gradient: const LinearGradient(
          colors: [Color(0xFF8A2BE2), Color(0xFFFF2E93)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color:
              highlight ? JColors.amber : Colors.white.withValues(alpha: 0.35),
          width: highlight ? max(2.0, w * 0.035) : max(1.0, w * 0.015),
        ),
        boxShadow: [
          BoxShadow(
            color: (highlight ? JColors.amber : JColors.fuchsia)
                .withValues(alpha: highlight ? 0.6 : 0.3),
            blurRadius: w * (highlight ? 0.35 : 0.2),
            offset: Offset(0, w * 0.04),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(w * 0.1),
        child: CustomPaint(
          painter: _BackPatternPainter(),
          child: w < 50
              ? const SizedBox.expand()
              : Center(
                  child: Container(
                    width: w * 0.5,
                    height: w * 0.5,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF120C28).withValues(alpha: 0.55),
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.5),
                          width: max(1.0, w * 0.015)),
                    ),
                    child: Text('JPB', style: JText.title(w * 0.15)),
                  ),
                ),
        ),
      ),
    );
  }
}

class _BackPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final line = Paint()
      ..color = Colors.white.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(0.6, w * 0.008);
    final step = w / 5;
    for (double x = -h; x < w + h; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x + h, h), line);
      canvas.drawLine(Offset(x, h), Offset(x + h, 0), line);
    }
    final inset = w * 0.07;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(inset, inset, w - inset * 2, h - inset * 2),
        Radius.circular(w * 0.06),
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..color = Colors.white.withValues(alpha: 0.4)
        ..strokeWidth = max(0.8, w * 0.012),
    );
  }

  @override
  bool shouldRepaint(_BackPatternPainter old) => false;
}

// ---------------------------------------------------------------------------
// Carta con volteo 3D
// ---------------------------------------------------------------------------
class FlipCard extends StatelessWidget {
  const FlipCard({
    super.key,
    required this.card,
    required this.width,
    required this.faceUp,
    this.duration = const Duration(milliseconds: 600),
    this.highlight = false,
  });

  final PlayingCard card;
  final double width;
  final bool faceUp;
  final Duration duration;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: faceUp ? 1 : 0),
      duration: duration,
      curve: Curves.easeInOutCubic,
      builder: (context, v, _) {
        final angle = v * pi;
        final front = angle > pi / 2;
        final lift = 1 + 0.08 * sin(v * pi);
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0015)
            ..rotateY(angle)
            ..scale(lift, lift),
          child: front
              ? Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.rotationY(pi),
                  child: CardFace(card, width: width),
                )
              : CardBack(width: width, highlight: highlight),
        );
      },
    );
  }
}

/// Carta que se voltea sola al aparecer (para los diálogos de revelación).
class AutoFlipCard extends StatefulWidget {
  const AutoFlipCard({
    super.key,
    required this.card,
    required this.width,
    this.delay = const Duration(milliseconds: 250),
    this.onFlipped,
  });

  final PlayingCard card;
  final double width;
  final Duration delay;
  final VoidCallback? onFlipped;

  @override
  State<AutoFlipCard> createState() => _AutoFlipCardState();
}

class _AutoFlipCardState extends State<AutoFlipCard> {
  bool _up = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(widget.delay, () {
      if (!mounted) return;
      setState(() => _up = true);
      widget.onFlipped?.call();
    });
  }

  @override
  Widget build(BuildContext context) =>
      FlipCard(card: widget.card, width: widget.width, faceUp: _up);
}
