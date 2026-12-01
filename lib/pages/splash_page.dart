import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../app/services.dart';
import '../app/theme.dart';
import '../models/playing_card.dart';
import '../widgets/background.dart';
import '../widgets/common.dart';
import '../widgets/jpb_card.dart';
import 'age_gate_page.dart';
import 'home_page.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  bool _left = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(300.ms, () => Sound.play(Sfx.whoosh));
    Future.delayed(1900.ms, _go);
  }

  void _go() {
    if (_left || !mounted) return;
    _left = true;
    Navigator.of(context).pushReplacement(fadeRoute(
      Storage.ageConfirmed ? const HomePage() : const AgeGatePage(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    const cards = [
      PlayingCard(Rank.ace, Suit.spades),
      PlayingCard(Rank.king, Suit.hearts),
      PlayingCard(Rank.queen, Suit.diamonds),
    ];
    return Scaffold(
      body: GestureDetector(
        onTap: _go,
        child: PartyBackground(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 150,
                  width: 220,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      for (var i = 0; i < 3; i++)
                        CardFace(cards[i], width: 86)
                            .animate()
                            .fadeIn(delay: (120 * i).ms, duration: 250.ms)
                            .slideY(begin: 1.2, curve: Curves.easeOutBack)
                            .then(delay: 100.ms)
                            .rotate(
                              end: (i - 1) * 0.045,
                              duration: 450.ms,
                              curve: Curves.easeOutBack,
                            )
                            .moveX(end: (i - 1) * 46.0),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                GradientText(
                  'JPB',
                  gradient: JColors.primaryGradient,
                  style: JText.title(84),
                )
                    .animate()
                    .fadeIn(delay: 500.ms)
                    .scale(
                        begin: const Offset(0.6, 0.6),
                        curve: Curves.elasticOut,
                        duration: 900.ms)
                    .then()
                    .shimmer(duration: 900.ms, color: Colors.white),
                Text('JUEGOS PARA BEBER',
                        style: JText.text(14,
                                weight: FontWeight.w700,
                                color: JColors.textMuted)
                            .copyWith(letterSpacing: 6))
                    .animate()
                    .fadeIn(delay: 800.ms)
                    .slideY(begin: 0.5),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
