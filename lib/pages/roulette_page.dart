import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../app/services.dart';
import '../app/theme.dart';
import '../data/content.dart';
import '../game/roulette_game.dart';
import '../game/stats.dart';
import '../models/player.dart';
import '../widgets/background.dart';
import '../widgets/center_cup.dart';
import '../widgets/common.dart';
import '../widgets/dialogs.dart';
import '../widgets/jpb_card.dart';
import '../widgets/players_ui.dart';
import 'brinco_page.dart';
import 'home_page.dart';
import 'roulette_rule_page.dart';
import 'summary_page.dart';

/// Todo lo que necesita una regla de la Ruleta para ejecutarse.
class RouletteSession {
  RouletteSession(this.players)
      : game = RouletteGame(players.map((p) => p.name).toList()) {
    final rng = game.rng;
    yoNunca = ShuffleBag(Content.yoNuncaPool(Storage.intensity), rng);
    cultura = ShuffleBag(Content.culturaPool(Storage.intensity), rng);
  }

  final List<Player> players;
  final RouletteGame game;
  final GameStats stats = GameStats();
  late final ShuffleBag<String> yoNunca;
  late final ShuffleBag<String> cultura;

  Player player(String name) => players.firstWhere((p) => p.name == name);
  Player get current => player(game.currentPlayer);
}

class RoulettePage extends StatefulWidget {
  const RoulettePage({super.key, required this.players});
  final List<Player> players;

  @override
  State<RoulettePage> createState() => _RoulettePageState();
}

class _RoulettePageState extends State<RoulettePage>
    with SingleTickerProviderStateMixin {
  late final RouletteSession _s = RouletteSession(widget.players);
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 140),
  )..repeat();
  bool _busy = false;

  RouletteGame get _game => _s.game;

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  Future<void> _draw(int index) async {
    if (_busy || _game.ring[index].taken) return;
    _busy = true;
    final player = _s.current;
    final card = _game.draw(index)!;
    Sound.play(Sfx.whoosh);
    Haptics.medium();
    setState(() {});

    await Navigator.of(context).push(fadeRoute<void>(
      RulePage(session: _s, card: card, player: player),
      opaque: false,
    ));
    if (!mounted) return;

    if (_game.isOver) {
      await _endGame();
      return;
    }
    setState(_game.nextTurn);
    _busy = false;
  }

  Future<void> _brinco() async {
    final holders =
        widget.players.where((p) => (_game.brincos[p.name] ?? 0) > 0).toList();
    if (holders.isEmpty) return;
    final chosen = holders.length == 1
        ? holders
        : await pickPlayers(context,
            players: holders, title: '¿Quién usa su brinco?');
    if (chosen == null || chosen.isEmpty || !mounted) return;
    final holder = chosen.first;
    setState(
        () => _game.brincos[holder.name] = _game.brincos[holder.name]! - 1);
    await Navigator.of(context).push(fadeRoute<void>(
      BrincoPage(session: _s, holder: holder),
    ));
    if (mounted) setState(() {});
  }

  Future<void> _endGame() async {
    final avengers =
        widget.players.where((p) => (_game.aces[p.name] ?? 0) > 0).toList();
    if (avengers.isNotEmpty) {
      Sound.play(Sfx.alarm);
      Haptics.heavy();
      await showJpbDialog<void>(
        context,
        builder: (ctx) => DialogPanel(
          accent: JColors.danger,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('⚔️', style: TextStyle(fontSize: 56))
                  .animate()
                  .shake(duration: 700.ms),
              Text('¡Hora de la venganza!',
                  textAlign: TextAlign.center,
                  style: JText.title(32, color: JColors.danger)),
              const SizedBox(height: 10),
              for (final p in avengers)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      PlayerAvatar(p, size: 30),
                      const SizedBox(width: 8),
                      Text(
                          '${p.name}: ${_game.aces[p.name]} '
                          '${_game.aces[p.name] == 1 ? 'venganza' : 'venganzas'}',
                          style: JText.text(16, weight: FontWeight.w600)),
                    ],
                  ),
                ),
              const SizedBox(height: 14),
              JButton(
                label: 'Cobrar venganzas',
                gradient: const LinearGradient(
                    colors: [JColors.danger, JColors.fuchsia]),
                onTap: () => Navigator.pop(ctx),
              ),
            ],
          ),
        ),
      );
      for (final holder in avengers) {
        for (var k = 0; k < _game.aces[holder.name]!; k++) {
          if (!mounted) return;
          final victims = await pickPlayers(
            context,
            players: widget.players,
            title: '${holder.name}: venganza ${k + 1}',
            subtitle: '¿Quién toma?',
          );
          if (victims != null && victims.isNotEmpty && mounted) {
            _s.stats.drink(victims.first.name);
            _s.stats.vengeance(holder.name);
            toastDrink(context, '¡${victims.first.name} toma por venganza!');
          }
        }
      }
    }
    if (!mounted) return;
    Navigator.of(context).pushReplacement(fadeRoute(SummaryPage(
      title: 'Ruleta',
      players: widget.players,
      stats: _s.stats,
      replay: () => RoulettePage(players: widget.players),
    )));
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
    final current = _s.current;
    final anyBrinco = _game.brincos.values.any((v) => v > 0);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final nav = Navigator.of(context);
        if (await _confirmExit()) nav.pop();
      },
      child: Scaffold(
        body: PartyBackground(
          child: SafeArea(
            child: Column(
              children: [
                TopBar(
                  title: 'Ruleta',
                  onBack: () async {
                    final nav = Navigator.of(context);
                    if (await _confirmExit()) nav.pop();
                  },
                  trailing: RoundIconButton(
                    icon: Icons.menu_book_rounded,
                    tooltip: 'Reglas',
                    onTap: () => showRules(context, GameType.roulette),
                  ),
                ),
                _TurnBanner(player: current, game: _game),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, c) => _ring(c),
                  ),
                ),
                if (anyBrinco)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Pulse(
                      active: true,
                      amount: 0.06,
                      child: JButton(
                        label: '¡AL BRINCO!',
                        icon: Icons.bolt_rounded,
                        expand: false,
                        height: 50,
                        textColor: JColors.night,
                        gradient: const LinearGradient(
                            colors: [JColors.lime, JColors.cyan]),
                        onTap: _brinco,
                      ),
                    ),
                  ),
                _PlayersStrip(
                  players: widget.players,
                  current: current,
                  game: _game,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _ring(BoxConstraints c) {
    final side = min(c.maxWidth, c.maxHeight) - 8;
    // Cartas anchas para que se monten: con un hueco de 1 carta el círculo
    // se ve unido; con 2 o más se ve roto.
    final cardW = side * 0.11;
    final radius = side / 2 - cardW * kCardRatio / 2 - 4;
    final center = Offset(side / 2, side / 2);

    return Center(
      child: SizedBox(
        width: side,
        height: side,
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CenterCup(kings: _game.kingsDrawn, size: side * 0.24),
                  const SizedBox(height: 6),
                  Text('K ${_game.kingsDrawn}/4',
                      style: JText.title(18, color: JColors.amber)),
                  Text('${_game.cardsLeft} cartas',
                      style: JText.text(11, color: JColors.textMuted)),
                ],
              ),
            ),
            RotationTransition(
              turns: _spin,
              child: Stack(
                children: [
                  for (var i = 0; i < _game.ring.length; i++)
                    _ringCard(i, center, radius, cardW),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _ringCard(int i, Offset center, double radius, double w) {
    final rc = _game.ring[i];
    final h = w * kCardRatio;
    final pos = center + Offset(cos(rc.angle), sin(rc.angle)) * radius;
    return Positioned(
      left: pos.dx - w / 2,
      top: pos.dy - h / 2,
      child: IgnorePointer(
        ignoring: rc.taken,
        child: AnimatedScale(
          scale: rc.taken ? 0 : 1,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeInBack,
          child: Transform.rotate(
            angle: rc.angle + pi / 2,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _draw(i),
              child: CardBack(width: w),
            ),
          ),
        )
            .animate()
            .fadeIn(delay: (i * 18).ms, duration: 200.ms)
            .scale(begin: const Offset(0.2, 0.2), curve: Curves.easeOutBack),
      ),
    );
  }
}

class _TurnBanner extends StatelessWidget {
  const _TurnBanner({required this.player, required this.game});
  final Player player;
  final RouletteGame game;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      transitionBuilder: (child, a) => FadeTransition(
        opacity: a,
        child: ScaleTransition(scale: a, child: child),
      ),
      child: Padding(
        key: ValueKey(player.name),
        padding: const EdgeInsets.fromLTRB(20, 2, 20, 0),
        child: Glass(
          padding: const EdgeInsets.fromLTRB(8, 8, 18, 8),
          radius: 40,
          borderColor: JColors.player(player.colorIndex).withValues(alpha: 0.7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              PlayerAvatar(player, size: 42, active: true),
              const SizedBox(width: 12),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Turno de ${player.name}',
                        overflow: TextOverflow.ellipsis,
                        style: JText.title(22)),
                    Text('Saca una carta de la ruleta',
                        style: JText.text(12, color: JColors.textMuted)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlayersStrip extends StatelessWidget {
  const _PlayersStrip({
    required this.players,
    required this.current,
    required this.game,
  });

  final List<Player> players;
  final Player current;
  final RouletteGame game;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 86,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        itemCount: players.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final p = players[i];
          final aces = game.aces[p.name] ?? 0;
          final brincos = game.brincos[p.name] ?? 0;
          final active = p == current;
          return SizedBox(
            width: 58,
            child: Column(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    PlayerAvatar(p, size: active ? 48 : 42, active: active),
                    if (aces > 0)
                      Positioned(
                          right: -8,
                          top: -4,
                          child: _Badge('A$aces', JColors.danger)),
                    if (brincos > 0)
                      Positioned(
                          left: -8,
                          top: -4,
                          child: _Badge('5×$brincos', JColors.lime)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(p.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: JText.text(11,
                        weight: active ? FontWeight.w800 : FontWeight.w500,
                        color: active ? Colors.white : JColors.textMuted)),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.text, this.color);
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: JColors.night, width: 1.5),
        ),
        child: Text(text,
            style:
                JText.text(10, weight: FontWeight.w800, color: JColors.night)),
      );
}
