import 'dart:math';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../app/services.dart';
import '../app/theme.dart';
import '../game/pyramid_game.dart';
import '../game/stats.dart';
import '../models/player.dart';
import '../models/playing_card.dart';
import '../widgets/background.dart';
import '../widgets/common.dart';
import '../widgets/dialogs.dart';
import '../widgets/jpb_card.dart';
import '../widgets/players_ui.dart';
import 'summary_page.dart';

class PyramidPage extends StatefulWidget {
  const PyramidPage({super.key, required this.players});
  final List<Player> players;

  @override
  State<PyramidPage> createState() => _PyramidPageState();
}

class _PyramidPageState extends State<PyramidPage> {
  late final PyramidGame _game =
      PyramidGame(widget.players.map((p) => p.name).toList());
  final GameStats _stats = GameStats();
  late final ConfettiController _confetti =
      ConfettiController(duration: const Duration(milliseconds: 1200));
  bool _busy = false;

  Player _player(String name) =>
      widget.players.firstWhere((p) => p.name == name);

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  Color get _nextColor => _game.nextIsGive ? JColors.cyan : JColors.fuchsia;

  String get _nextRule => _game.nextIsGive ? 'DA DE TOMAR' : 'TOMA';

  Future<void> _tap(int level, int index) async {
    if (_busy) return;
    if (!_game.canReveal(level, index)) {
      final slot = _game.levels[level - 1][index];
      if (!_game.finished && !slot.revealed) {
        Haptics.light();
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(const SnackBar(
            duration: Duration(milliseconds: 1200),
            content: Text('Va en orden: toca la carta que brilla ✨'),
          ));
      }
      return;
    }
    _busy = true;
    final result = _game.reveal(level, index)!;
    Sound.play(Sfx.flip);
    Haptics.medium();
    setState(() {});
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    Sound.play(result.matches.isEmpty ? Sfx.reveal : Sfx.drink);

    await showJpbDialog<void>(
      context,
      builder: (_) => _ResultDialog(
        result: result,
        playerOf: _player,
      ),
    );
    if (!mounted) return;

    for (final e in result.matches.entries) {
      final sips = e.value * result.sipsPerCard;
      if (result.isGive) {
        _stats.give(e.key, sips);
      } else {
        _stats.drink(e.key, sips);
      }
    }

    if (_game.advanceIfComplete()) {
      setState(() {});
      if (_game.finished) {
        _finish();
        return;
      }
      _confetti.play();
      Sound.play(Sfx.levelup);
      Haptics.heavy();
      await showJpbDialog<void>(
        context,
        dismissible: true,
        builder: (_) => _LevelUpDialog(
          level: _game.currentLevel,
          rule: 'Ahora cada carta vale '
              '${PyramidGame.unitLabel(_game.currentLevel)}',
          color: _nextColor,
        ),
      );
    }
    _busy = false;
  }

  void _finish() {
    Navigator.of(context).pushReplacement(fadeRoute(SummaryPage(
      title: 'Pirámide',
      players: widget.players,
      stats: _stats,
      replay: () => PyramidPage(players: widget.players),
    )));
  }

  Future<void> _showHand() async {
    final picked = widget.players.length == 1
        ? widget.players
        : await pickPlayers(
            context,
            players: widget.players,
            title: '¿De quién son las cartas?',
            subtitle: 'Solo mira el dueño 🤫',
          );
    if (picked == null || picked.isEmpty || !mounted) return;
    final p = picked.first;
    final revealed = <Rank>{
      for (final lvl in _game.levels)
        for (final s in lvl)
          if (s.revealed) s.card.rank,
    };
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _HandSheet(
        player: p,
        cards: _game.hands[p.name]!,
        revealedRanks: revealed,
      ),
    );
  }

  Future<bool> _confirmExit() async {
    final r = await showJpbDialog<bool>(
      context,
      dismissible: true,
      builder: (ctx) => DialogPanel(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('¿Salir del juego?', style: JText.title(28)),
            const SizedBox(height: 8),
            Text('Se pierde la partida actual.',
                style: JText.text(15, color: JColors.textMuted)),
            const SizedBox(height: 20),
            JButton(
                label: 'Seguir jugando',
                onTap: () => Navigator.pop(ctx, false)),
            const SizedBox(height: 10),
            JButton(
                label: 'Salir',
                outlined: true,
                onTap: () => Navigator.pop(ctx, true)),
          ],
        ),
      ),
    );
    return r ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final level = min(_game.currentLevel, PyramidGame.levelSizes.length);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final nav = Navigator.of(context);
        if (await _confirmExit()) nav.pop();
      },
      child: Scaffold(
        body: PartyBackground(
          child: Stack(
            children: [
              SafeArea(
                child: Column(
                  children: [
                    TopBar(
                      title: 'Pirámide',
                      onBack: () async {
                        final nav = Navigator.of(context);
                        if (await _confirmExit()) nav.pop();
                      },
                      trailing: Pressable(
                        onTap: _showHand,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(30),
                            gradient: JColors.goldGradient,
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.style_rounded,
                                  size: 18, color: JColors.night),
                              const SizedBox(width: 6),
                              Text('Mis cartas',
                                  style: JText.text(13,
                                      weight: FontWeight.w800,
                                      color: JColors.night)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    _LevelBanner(
                      level: level,
                      rule: _nextRule,
                      unit: PyramidGame.unitLabel(level),
                      color: _nextColor,
                    ),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, c) => _buildPyramid(c),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                      child: Text(
                        'Toca la carta que brilla: van en orden, de izquierda a derecha',
                        textAlign: TextAlign.center,
                        style: JText.text(14, color: JColors.textMuted),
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
                  numberOfParticles: 25,
                  gravity: 0.2,
                  colors: const [
                    JColors.fuchsia,
                    JColors.cyan,
                    JColors.amber,
                    JColors.violet,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPyramid(BoxConstraints c) {
    const gap = 10.0;
    const labelW = 44.0;
    final byWidth = (c.maxWidth - 32 - labelW - 3 * gap) / 4;
    final byHeight = (c.maxHeight - 5 * gap - 16) / 5 / kCardRatio;
    final cardW = max(24.0, min(84.0, min(byWidth, byHeight)));

    // Se dibuja de la cima (nivel 5) a la base (nivel 1).
    final rows = <Widget>[];
    for (var level = PyramidGame.levelSizes.length; level >= 1; level--) {
      final slots = _game.levels[level - 1];
      final isCurrent = level == _game.currentLevel;
      final isPast = level < _game.currentLevel;
      rows.add(Padding(
        padding: const EdgeInsets.only(bottom: gap),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: labelW,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 300),
                opacity: isCurrent ? 1 : 0.45,
                child: Column(
                  children: [
                    Text(level == PyramidGame.topLevel ? '🍺' : '×$level',
                        style: JText.title(20, color: JColors.amber)),
                    Text(
                        level == PyramidGame.topLevel
                            ? 'vaso'
                            : (level == 1 ? 'shot' : 'shots'),
                        style: JText.text(10,
                            weight: FontWeight.w700, color: JColors.amber)),
                  ],
                ),
              ),
            ),
            for (var i = 0; i < slots.length; i++)
              Padding(
                padding: EdgeInsets.only(left: i == 0 ? 0 : gap),
                child: _PyramidCard(
                  card: slots[i].card,
                  width: cardW,
                  faceUp: slots[i].revealed,
                  active: isCurrent && i == _game.nextIndex,
                  dim: !isCurrent && !isPast,
                  onTap: () => _tap(level, i),
                )
                    .animate()
                    .fadeIn(
                        delay: ((5 - level) * 90 + i * 60).ms, duration: 300.ms)
                    .slideY(begin: -0.4, curve: Curves.easeOutBack),
              ),
            const SizedBox(width: labelW),
          ],
        ),
      ));
    }
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: rows),
    );
  }
}

class _PyramidCard extends StatelessWidget {
  const _PyramidCard({
    required this.card,
    required this.width,
    required this.faceUp,
    required this.active,
    required this.dim,
    required this.onTap,
  });

  final PlayingCard card;
  final double width;
  final bool faceUp;
  final bool active;
  final bool dim;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final child = Pulse(
      active: active,
      child: FlipCard(
        card: card,
        width: width,
        faceUp: faceUp,
        highlight: active,
      ),
    );
    return Pressable(
      feedback: false,
      onTap: onTap,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 300),
        opacity: dim ? 0.5 : 1,
        child: child,
      ),
    );
  }
}

class _LevelBanner extends StatelessWidget {
  const _LevelBanner({
    required this.level,
    required this.rule,
    required this.unit,
    required this.color,
  });
  final int level;
  final String rule;
  final String unit;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      transitionBuilder: (child, a) => ScaleTransition(scale: a, child: child),
      child: Container(
        key: ValueKey('$level$rule'),
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          color: color.withValues(alpha: 0.18),
          border: Border.all(color: color),
          boxShadow: [
            BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 18),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Nivel $level  ·  Esta carta: $rule', style: JText.title(19)),
            Text('$unit por cada carta igual',
                style: JText.text(12,
                    weight: FontWeight.w600,
                    color: Colors.white.withValues(alpha: 0.8))),
          ],
        ),
      ),
    );
  }
}

class _ResultDialog extends StatelessWidget {
  const _ResultDialog({required this.result, required this.playerOf});
  final PyramidResult result;
  final Player Function(String) playerOf;

  @override
  Widget build(BuildContext context) {
    final color = result.isGive ? JColors.cyan : JColors.fuchsia;
    final nobody = result.matches.isEmpty;
    final title = nobody
        ? '¡Nadie la tiene!'
        : result.isGive
            ? '¡A dar de tomar!'
            : '¡A tomar!';
    return DialogPanel(
      accent: color,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CardFace(result.card, width: 120)
              .animate()
              .scale(
                  begin: const Offset(0.6, 0.6),
                  curve: Curves.elasticOut,
                  duration: 800.ms)
              .rotate(begin: -0.04, end: 0),
          const SizedBox(height: 18),
          Text(title, style: JText.title(36, color: color))
              .animate()
              .fadeIn(delay: 150.ms)
              .scale(begin: const Offset(1.4, 1.4), curve: Curves.easeOutBack),
          const SizedBox(height: 6),
          Text(
            nobody
                ? 'Se salvaron todos… por ahora 😅'
                : 'Nivel ${result.level}: '
                    '${PyramidGame.unitLabel(result.level)} por cada '
                    '${result.card.rank.label} en la mano',
            textAlign: TextAlign.center,
            style: JText.text(14, color: JColors.textMuted),
          ),
          if (!nobody) ...[
            const SizedBox(height: 14),
            for (final (i, e) in result.matches.entries.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Glass(
                  blur: false,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    children: [
                      PlayerAvatar(playerOf(e.key), size: 36),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(e.key,
                            overflow: TextOverflow.ellipsis,
                            style: JText.text(16, weight: FontWeight.w700)),
                      ),
                      Text(
                        '${result.isGive ? 'da' : 'toma'} '
                        '${result.amountFor(e.value)}',
                        style: JText.title(20, color: color),
                      ),
                    ],
                  ),
                ),
              ).animate().fadeIn(delay: (250 + i * 90).ms).slideX(begin: 0.2),
          ],
          const SizedBox(height: 14),
          JButton(
            label: 'Siguiente',
            gradient: LinearGradient(colors: [color, JColors.violet]),
            onTap: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}

class _LevelUpDialog extends StatelessWidget {
  const _LevelUpDialog(
      {required this.level, required this.rule, required this.color});
  final int level;
  final String rule;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DialogPanel(
      accent: color,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('NIVEL',
              style: JText.text(14, weight: FontWeight.w800, color: color)
                  .copyWith(letterSpacing: 6)),
          Text('$level', style: JText.title(110, color: color))
              .animate()
              .scale(
                  begin: const Offset(0.3, 0.3),
                  curve: Curves.elasticOut,
                  duration: 1000.ms)
              .shimmer(delay: 500.ms, duration: 800.ms),
          Text(rule, textAlign: TextAlign.center, style: JText.title(26)),
          const SizedBox(height: 20),
          JButton(
            label: '¡Dale!',
            gradient: LinearGradient(colors: [color, JColors.violet]),
            onTap: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}

class _HandSheet extends StatelessWidget {
  const _HandSheet({
    required this.player,
    required this.cards,
    required this.revealedRanks,
  });

  final Player player;
  final List<PlayingCard> cards;
  final Set<Rank> revealedRanks;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Container(
          constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.8),
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 10),
          decoration: BoxDecoration(
            color: JColors.surface,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  PlayerAvatar(player, size: 40, active: true),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text('Cartas de ${player.name}',
                        overflow: TextOverflow.ellipsis,
                        style: JText.title(22)),
                  ),
                  Pill('${cards.length}', color: JColors.amber),
                ],
              ),
              const SizedBox(height: 6),
              Text('Las opacas ya salieron en la pirámide.',
                  style: JText.text(12, color: JColors.textMuted)),
              const SizedBox(height: 14),
              Flexible(
                child: SingleChildScrollView(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      for (final (i, c) in cards.indexed)
                        Opacity(
                          opacity: revealedRanks.contains(c.rank) ? 0.35 : 1,
                          child: CardFace(c, width: 60),
                        )
                            .animate()
                            .fadeIn(delay: (15 * i).ms)
                            .slideY(begin: 0.3),
                    ],
                  ),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Ocultar',
                    style: JText.text(15,
                        weight: FontWeight.w700, color: JColors.cyan)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
