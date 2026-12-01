import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../app/services.dart';
import '../app/theme.dart';
import '../game/stats.dart';
import '../models/player.dart';
import '../widgets/background.dart';
import '../widgets/common.dart';
import '../widgets/players_ui.dart';

/// Resumen de la noche: quién tomó más, quién regaló más.
class SummaryPage extends StatefulWidget {
  const SummaryPage({
    super.key,
    required this.title,
    required this.players,
    required this.stats,
    required this.replay,
  });

  final String title;
  final List<Player> players;
  final GameStats stats;
  final Widget Function() replay;

  @override
  State<SummaryPage> createState() => _SummaryPageState();
}

class _SummaryPageState extends State<SummaryPage> {
  late final ConfettiController _confetti =
      ConfettiController(duration: const Duration(seconds: 3));

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      _confetti.play();
      Sound.play(Sfx.win);
      Haptics.heavy();
    });
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.stats;
    final ranking = [...widget.players]
      ..sort((a, b) => s.takenBy(b.name).compareTo(s.takenBy(a.name)));
    final giver = [...widget.players]
      ..sort((a, b) => s.givenBy(b.name).compareTo(s.givenBy(a.name)));
    final top = ranking.first;
    final topGiver = giver.first;

    return Scaffold(
      body: PartyBackground(
        child: Stack(
          children: [
            SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 16),
                  Text('¡Fin del juego!', style: JText.title(40))
                      .animate()
                      .scale(curve: Curves.elasticOut, duration: 900.ms),
                  Text(widget.title,
                      style: JText.text(15, color: JColors.textMuted)),
                  const SizedBox(height: 20),
                  if (s.takenBy(top.name) > 0)
                    _Award(
                      emoji: '🏆',
                      title: 'El más tomador',
                      player: top,
                      value: '${s.takenBy(top.name)} tragos',
                      color: JColors.amber,
                    ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.3),
                  if (s.givenBy(topGiver.name) > 0)
                    _Award(
                      emoji: '😈',
                      title: 'El más generoso',
                      player: topGiver,
                      value: '${s.givenBy(topGiver.name)} regalados',
                      color: JColors.cyan,
                    ).animate().fadeIn(delay: 450.ms).slideY(begin: 0.3),
                  const SizedBox(height: 8),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      children: [
                        for (final (i, p) in ranking.indexed)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Glass(
                              blur: false,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 10),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 28,
                                    child: Text('${i + 1}',
                                        style: JText.title(20,
                                            color: JColors.textMuted)),
                                  ),
                                  PlayerAvatar(p, size: 38),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(p.name,
                                        overflow: TextOverflow.ellipsis,
                                        style: JText.text(16,
                                            weight: FontWeight.w600)),
                                  ),
                                  _stat(Icons.sports_bar_rounded,
                                      s.takenBy(p.name), JColors.amber),
                                  const SizedBox(width: 12),
                                  _stat(Icons.redeem_rounded, s.givenBy(p.name),
                                      JColors.cyan),
                                ],
                              ),
                            ),
                          )
                              .animate()
                              .fadeIn(delay: (500 + 70 * i).ms)
                              .slideX(begin: 0.15),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                    child: JButton(
                      label: 'Jugar otra vez',
                      icon: Icons.replay_rounded,
                      onTap: () => Navigator.of(context)
                          .pushReplacement(fadeRoute(widget.replay())),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                    child: JButton(
                      label: 'Volver al inicio',
                      outlined: true,
                      onTap: () =>
                          Navigator.of(context).popUntil((r) => r.isFirst),
                    ),
                  ),
                ],
              ),
            ),
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confetti,
                blastDirectionality: BlastDirectionality.explosive,
                numberOfParticles: 30,
                gravity: 0.15,
                colors: const [
                  JColors.fuchsia,
                  JColors.cyan,
                  JColors.amber,
                  JColors.lime,
                  JColors.violet,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stat(IconData icon, int v, Color c) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: c),
          const SizedBox(width: 3),
          Text('$v', style: JText.text(15, weight: FontWeight.w700, color: c)),
        ],
      );
}

class _Award extends StatelessWidget {
  const _Award({
    required this.emoji,
    required this.title,
    required this.player,
    required this.value,
    required this.color,
  });

  final String emoji;
  final String title;
  final Player player;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
      child: Glass(
        borderColor: color.withValues(alpha: 0.6),
        tint: color,
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 32)),
            const SizedBox(width: 12),
            PlayerAvatar(player, size: 44, active: true),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: JText.text(12,
                          weight: FontWeight.w700, color: color)),
                  Text(player.name,
                      overflow: TextOverflow.ellipsis, style: JText.title(22)),
                ],
              ),
            ),
            Text(value, style: JText.text(14, weight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}
