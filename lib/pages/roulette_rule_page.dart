import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../app/services.dart';
import '../app/theme.dart';
import '../data/content.dart';
import '../game/roulette_game.dart';
import '../models/player.dart';
import '../models/playing_card.dart';
import '../widgets/center_cup.dart';
import '../widgets/common.dart';
import '../widgets/jpb_card.dart';
import '../widgets/players_ui.dart';
import 'roulette_page.dart';

/// Pantalla que aparece al sacar una carta en la Ruleta: voltea la carta,
/// muestra la regla y guía la acción.
class RulePage extends StatefulWidget {
  const RulePage({
    super.key,
    required this.session,
    required this.card,
    required this.player,
  });

  final RouletteSession session;
  final PlayingCard card;
  final Player player;

  @override
  State<RulePage> createState() => _RulePageState();
}

class _RulePageState extends State<RulePage> {
  bool _revealed = false;
  late final RouletteGame _game = widget.session.game;
  late final FourMode _four = _game.pickFourMode();
  late final String _letter = Content.randomLetter(_game.rng);
  late final String _category = widget.session.cultura.next();
  late String _phrase = widget.session.yoNunca.next();
  String? _judge;

  Player get _p => widget.player;

  /// As, 5 y K cambian el estado del juego: no se pueden saltar.
  bool get _mustAct =>
      _rank == Rank.ace || _rank == Rank.five || _rank == Rank.king;
  Rank get _rank => widget.card.rank;
  List<Player> get _all => widget.session.players;

  /// Si al sacar la carta dejó un hueco en el círculo, toma 1 extra.
  late final bool _broke = _game.lastDrawBroke;

  @override
  void initState() {
    super.initState();
    if (_rank == Rank.ten) _judge = _game.pickJudge();
    if (_broke) {
      widget.session.stats.drink(_p.name);
      Sound.play(Sfx.buzzer);
      Haptics.heavy();
    }
  }

  void _onFlipped() {
    Sound.play(Sfx.flip);
    Future.delayed(const Duration(milliseconds: 550), () {
      if (!mounted) return;
      setState(() => _revealed = true);
      if (_rank == Rank.king) {
        Sound.play(_game.kingsDrawn >= 4 ? Sfx.win : Sfx.glug);
        Haptics.heavy();
      } else {
        Sound.play(Sfx.reveal);
        Haptics.medium();
      }
    });
  }

  // --- acciones -----------------------------------------------------------

  void _close() => Navigator.of(context).pop();

  void _drink(List<String> names, {int sips = 1, String? message}) {
    for (final n in names) {
      widget.session.stats.drink(n, sips);
    }
    toastDrink(
      context,
      message ??
          (names.length == 1
              ? '¡${names.first} toma!'
              : '¡Toman ${names.join(', ')}!'),
    );
    _close();
  }

  Future<void> _pickDrinkers(String title,
      {bool multi = false, String? subtitle}) async {
    final r = await pickPlayers(
      context,
      players: _all,
      title: title,
      subtitle: subtitle,
      multi: multi,
    );
    if (r == null || r.isEmpty || !mounted) return;
    _drink(r.map((p) => p.name).toList());
  }

  // --- definición de cada regla ------------------------------------------

  _Rule _rule() {
    final name = _p.name;
    switch (_rank) {
      case Rank.ace:
        return _Rule(
          title: 'Venganza',
          emoji: '⚔️',
          color: JColors.danger,
          text: '$name guarda este As. Al final del juego hará tomar '
              'a quien quiera.',
          actions: [
            JButton(
              label: 'Guardar venganza',
              icon: Icons.lock_rounded,
              gradient: const LinearGradient(
                  colors: [JColors.danger, JColors.fuchsia]),
              onTap: () {
                _game.aces[name] = (_game.aces[name] ?? 0) + 1;
                _close();
              },
            ),
          ],
        );
      case Rank.two:
        return _Rule(
          title: 'A vos',
          emoji: '🫵',
          color: JColors.fuchsia,
          text: '¡$name toma!',
          actions: [
            JButton(
              label: 'Salud 🍻',
              onTap: () => _drink([name]),
            ),
          ],
        );
      case Rank.three:
        return _Rule(
          title: 'Yo nunca nunca',
          emoji: '🙊',
          color: JColors.violet,
          text: 'Todos con la mano arriba. Lean la frase: quien lo haya '
              'hecho baja un dedo y toma. Sigan hasta que alguien baje.',
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            transitionBuilder: (c, a) => FadeTransition(
              opacity: a,
              child: SlideTransition(
                position: Tween(begin: const Offset(0.15, 0), end: Offset.zero)
                    .animate(a),
                child: c,
              ),
            ),
            child: Glass(
              key: ValueKey(_phrase),
              borderColor: JColors.violet,
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text('Yo nunca nunca…',
                      style: JText.text(14,
                          weight: FontWeight.w700, color: JColors.violet)),
                  const SizedBox(height: 6),
                  Text(_phrase,
                      textAlign: TextAlign.center, style: JText.title(26)),
                ],
              ),
            ),
          ),
          actions: [
            JButton(
              label: '¡Alguien bajó el dedo!',
              onTap: () => _pickDrinkers('¿Quién bajó el dedo?',
                  multi: true, subtitle: 'Elige a todos los que lo han hecho'),
            ),
            const SizedBox(height: 10),
            JButton(
              label: 'Otra frase',
              icon: Icons.refresh_rounded,
              outlined: true,
              onTap: () =>
                  setState(() => _phrase = widget.session.yoNunca.next()),
            ),
          ],
        );
      case Rank.four:
        switch (_four) {
          case FourMode.gato:
            return _Rule(
              title: 'Al más gato',
              emoji: '😼',
              color: JColors.amber,
              text: 'Toma el que tenga los ojos más claros de la mesa.',
              actions: [
                JButton(
                  label: '¿Quién es el más gato?',
                  gradient: JColors.goldGradient,
                  onTap: () =>
                      _pickDrinkers('¿Quién es el más gato?', multi: true),
                ),
              ],
            );
          case FourMode.barquito:
            return _Rule(
              title: 'Mi barquito viene cargado de…',
              emoji: '⛵',
              color: JColors.cyan,
              text: 'Empieza $name y sigue la ronda a la derecha. '
                  'Quien se demore, se trabe o repita, toma.',
              body: Column(
                children: [
                  Text('cosas con la letra',
                      style: JText.text(15, color: JColors.textMuted)),
                  GradientText(_letter,
                      gradient: const LinearGradient(
                          colors: [JColors.cyan, JColors.indigo]),
                      style: JText.title(96)),
                  const RoundTimer(seconds: 5),
                ],
              ),
              actions: [
                JButton(
                  label: '¿Quién perdió?',
                  onTap: () => _pickDrinkers('¿Quién perdió?'),
                ),
              ],
            );
          case FourMode.cultura:
            return _Rule(
              title: 'Cultura chupística',
              emoji: '🧠',
              color: JColors.lime,
              text: 'Empieza $name y sigue la ronda a la derecha: cada uno '
                  'dice algo de la categoría. Quien se demore o repita, toma.',
              body: Column(
                children: [
                  Glass(
                    borderColor: JColors.lime,
                    padding: const EdgeInsets.all(18),
                    child: Text(_category,
                        textAlign: TextAlign.center, style: JText.title(28)),
                  ),
                  const SizedBox(height: 14),
                  const RoundTimer(seconds: 5),
                ],
              ),
              actions: [
                JButton(
                  label: '¿Quién perdió?',
                  onTap: () => _pickDrinkers('¿Quién perdió?'),
                ),
              ],
            );
        }
      case Rank.five:
        return _Rule(
          title: 'Al brinco',
          emoji: '🦘',
          color: JColors.lime,
          text: '$name se guarda esta carta. Cuando quiera, toca '
              '"¡AL BRINCO!" y todos brincan. El último en brincar toma.',
          actions: [
            JButton(
              label: 'Guardar brinco',
              icon: Icons.bolt_rounded,
              textColor: JColors.night,
              gradient:
                  const LinearGradient(colors: [JColors.lime, JColors.cyan]),
              onTap: () {
                _game.brincos[name] = (_game.brincos[name] ?? 0) + 1;
                _close();
              },
            ),
          ],
        );
      case Rank.six:
        return _Rule(
          title: 'Al que ves',
          emoji: '👀',
          color: JColors.coral,
          text: '$name mira a alguien a los ojos. Ese toma.',
          actions: [
            JButton(
              label: '¿A quién miró?',
              onTap: () => _pickDrinkers('¿A quién miró $name?'),
            ),
          ],
        );
      case Rank.seven:
        return _Rule(
          title: 'Pum',
          emoji: '💥',
          color: JColors.danger,
          text: 'Cuenten desde el 1, uno por uno, empezando por $name. '
              'En vez de 7, sus múltiplos o números con 7, digan "¡PUM!". '
              'El que se equivoque toma.',
          body: Wrap(
            alignment: WrapAlignment.center,
            spacing: 6,
            runSpacing: 6,
            children: [
              for (var n = 1; n <= 30; n++)
                if (RouletteGame.isPum(n))
                  Pill('$n = PUM', color: JColors.danger),
            ],
          ),
          actions: [
            JButton(
              label: '¿Quién se equivocó?',
              gradient: const LinearGradient(
                  colors: [JColors.danger, JColors.fuchsia]),
              onTap: () async {
                Sound.play(Sfx.buzzer);
                await _pickDrinkers('¿Quién se equivocó?');
              },
            ),
          ],
        );
      case Rank.eight:
        final byAge = widget.card.suit.isRed;
        return _Rule(
          title: 'Al más tocho',
          emoji: byAge ? '🍼' : '📏',
          color: JColors.amber,
          text: byAge
              ? 'Carta roja: por EDAD. Toma el más joven de la mesa.'
              : 'Carta negra: por ESTATURA. Toma el más bajito de la mesa.',
          actions: [
            JButton(
              label: byAge ? '¿Quién es el menor?' : '¿Quién es el más bajito?',
              gradient: JColors.goldGradient,
              onTap: () => _pickDrinkers(
                  byAge ? '¿Quién es el menor?' : '¿Quién es el más bajito?'),
            ),
          ],
        );
      case Rank.nine:
        return _Rule(
          title: 'Al que se mueve',
          emoji: '🗿',
          color: JColors.cyan,
          text: 'Cuando la app diga "¡ESTATUAS!", nadie se mueve. '
              'El primero que se mueva toma.',
          body: const StatueCounter(),
          actions: [
            JButton(
              label: '¿Quién se movió?',
              onTap: () => _pickDrinkers('¿Quién se movió?', multi: true),
            ),
          ],
        );
      case Rank.ten:
        return _Rule(
          title: 'Al juez',
          emoji: '⚖️',
          color: JColors.violet,
          text: 'La app elige al azar quién es el juez… y el juez toma.',
          body: JudgeSlot(
            players: _all,
            chosen: widget.session.player(_judge!),
          ),
          actions: [
            JButton(
              label: 'Salud, juez 🍻',
              onTap: () => _drink([_judge!], message: '¡El juez $_judge toma!'),
            ),
          ],
        );
      case Rank.jack:
      case Rank.queen:
        final left = _rank == Rank.jack;
        final target = widget.session
            .player(left ? _game.leftOf(name) : _game.rightOf(name));
        return _Rule(
          title: left ? 'Izquierda' : 'Derecha',
          emoji: left ? '👈' : '👉',
          color: left ? JColors.fuchsia : JColors.cyan,
          text: 'Toma el de la ${left ? 'izquierda' : 'derecha'} de $name:',
          body: Column(
            children: [
              PlayerAvatar(target, size: 84, active: true).animate().slideX(
                  begin: left ? -1.5 : 1.5,
                  curve: Curves.easeOutBack,
                  duration: 600.ms),
              const SizedBox(height: 8),
              Text(target.name, style: JText.title(30)),
            ],
          ),
          actions: [
            JButton(
              label: 'Salud 🍻',
              onTap: () => _drink([target.name]),
            ),
          ],
        );
      case Rank.king:
        final k = _game.kingsDrawn;
        final last = k >= 4;
        return _Rule(
          title: last ? '¡La cuarta K!' : 'Vaso del centro',
          emoji: last ? '👑' : '🍺',
          color: JColors.amber,
          text: last
              ? '¡$name se toma TODO el vaso del centro! Fin del juego.'
              : '$name echa un poco de su trago al vaso del centro. '
                  'Van $k de 4 K.',
          body: CenterCup(kings: k, size: 120),
          actions: [
            JButton(
              label: last ? '¡FONDO! 🍻' : 'Listo',
              gradient: JColors.goldGradient,
              textColor: JColors.night,
              onTap: last
                  ? () => _drink([name],
                      sips: 5, message: '¡$name se tomó el vaso del centro!')
                  : _close,
            ),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final rule = _rule();
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: JColors.night.withValues(alpha: 0.94),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Column(
              children: [
                Row(
                  children: [
                    const SizedBox(width: 40),
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          PlayerAvatar(_p, size: 30),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text('Carta de ${_p.name}',
                                overflow: TextOverflow.ellipsis,
                                style: JText.text(15, weight: FontWeight.w700)),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 40,
                      child: _revealed && !_mustAct
                          ? IconButton(
                              tooltip: 'Saltar',
                              onPressed: _close,
                              icon: const Icon(Icons.close_rounded,
                                  color: Colors.white54),
                            )
                          : null,
                    ),
                  ],
                ),
                if (_broke)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Glass(
                      blur: false,
                      tint: JColors.danger,
                      borderColor: JColors.danger,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('💥', style: TextStyle(fontSize: 22)),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              '¡${_p.name} rompió la ruleta! Toma 1 trago.',
                              style: JText.text(15, weight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ).animate().shake(duration: 600.ms).fadeIn(),
                  ),
                const SizedBox(height: 12),
                AutoFlipCard(
                  card: widget.card,
                  width: 124,
                  onFlipped: _onFlipped,
                )
                    .animate()
                    .scale(
                        begin: const Offset(0.3, 0.3),
                        curve: Curves.easeOutBack,
                        duration: 450.ms)
                    .rotate(begin: -0.08, end: 0, duration: 450.ms),
                const SizedBox(height: 14),
                Expanded(
                  child: !_revealed
                      ? const SizedBox()
                      : SingleChildScrollView(
                          child: Column(
                            children: [
                              Text(rule.emoji,
                                      style: const TextStyle(fontSize: 40))
                                  .animate()
                                  .scale(
                                      curve: Curves.elasticOut,
                                      duration: 800.ms),
                              GradientText(
                                rule.title,
                                gradient: LinearGradient(
                                    colors: [rule.color, Colors.white]),
                                style: JText.title(40),
                              )
                                  .animate()
                                  .fadeIn(duration: 250.ms)
                                  .scale(
                                      begin: const Offset(1.5, 1.5),
                                      curve: Curves.easeOutBack,
                                      duration: 450.ms)
                                  .then()
                                  .shimmer(
                                      duration: 900.ms, color: Colors.white),
                              const SizedBox(height: 8),
                              Text(rule.text,
                                      textAlign: TextAlign.center,
                                      style: JText.text(16,
                                          color: Colors.white
                                              .withValues(alpha: 0.85)))
                                  .animate()
                                  .fadeIn(delay: 200.ms),
                              if (rule.body != null) ...[
                                const SizedBox(height: 18),
                                rule.body!
                                    .animate()
                                    .fadeIn(delay: 300.ms)
                                    .slideY(begin: 0.15),
                              ],
                            ],
                          ),
                        ),
                ),
                if (_revealed)
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: rule.actions,
                  ).animate().fadeIn(delay: 350.ms).slideY(begin: 0.3),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Rule {
  _Rule({
    required this.title,
    required this.emoji,
    required this.color,
    required this.text,
    required this.actions,
    this.body,
  });

  final String title;
  final String emoji;
  final Color color;
  final String text;
  final Widget? body;
  final List<Widget> actions;
}

// ---------------------------------------------------------------------------
// Temporizador de ronda (Barquito / Cultura chupística)
// ---------------------------------------------------------------------------
class RoundTimer extends StatefulWidget {
  const RoundTimer({super.key, this.seconds = 5});
  final int seconds;

  @override
  State<RoundTimer> createState() => _RoundTimerState();
}

class _RoundTimerState extends State<RoundTimer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: Duration(seconds: widget.seconds),
  );
  Timer? _tick;
  bool _timeUp = false;

  @override
  void initState() {
    super.initState();
    _c.addStatusListener((s) {
      if (s == AnimationStatus.completed) {
        _tick?.cancel();
        Sound.play(Sfx.buzzer);
        Haptics.heavy();
        setState(() => _timeUp = true);
      }
    });
  }

  void _start() {
    _tick?.cancel();
    setState(() => _timeUp = false);
    _c.forward(from: 0);
    Sound.play(Sfx.tick);
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_c.isAnimating) {
        Sound.play(Sfx.tick);
        Haptics.light();
      }
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: _start,
      feedback: false,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final left = (widget.seconds * (1 - _c.value)).ceil();
          final running = _c.isAnimating;
          return SizedBox(
            width: 96,
            height: 96,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: running ? 1 - _c.value : 1,
                    strokeWidth: 7,
                    backgroundColor: Colors.white12,
                    color: _timeUp
                        ? JColors.danger
                        : (left <= 2 && running ? JColors.amber : JColors.cyan),
                  ),
                ),
                if (running)
                  Text('$left', style: JText.title(40))
                else
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                          _timeUp ? Icons.replay_rounded : Icons.timer_outlined,
                          color: Colors.white),
                      Text(_timeUp ? '¡Tiempo!' : '${widget.seconds} s',
                          style: JText.text(12, weight: FontWeight.w700)),
                    ],
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Al que se mueve: 1, 2, 3… ¡ESTATUAS!
// ---------------------------------------------------------------------------
class StatueCounter extends StatefulWidget {
  const StatueCounter({super.key});

  @override
  State<StatueCounter> createState() => _StatueCounterState();
}

class _StatueCounterState extends State<StatueCounter> {
  String? _shown;
  int _freeze = 0;
  bool _running = false;

  Future<void> _run() async {
    if (_running) return;
    _running = true;
    for (final n in ['1', '2', '3']) {
      if (!mounted) return;
      setState(() => _shown = n);
      Sound.play(Sfx.tick);
      Haptics.medium();
      await Future<void>.delayed(const Duration(milliseconds: 750));
    }
    if (!mounted) return;
    setState(() => _shown = '¡ESTATUAS!');
    Sound.play(Sfx.go);
    Haptics.heavy();
    for (var s = 8; s >= 0; s--) {
      if (!mounted) return;
      setState(() => _freeze = s);
      await Future<void>.delayed(const Duration(seconds: 1));
    }
    if (!mounted) return;
    Sound.play(Sfx.reveal);
    setState(() {
      _shown = '¡Libres!';
      _running = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_shown == null) {
      return JButton(
        label: 'Contar 1, 2, 3',
        icon: Icons.play_arrow_rounded,
        expand: false,
        gradient: const LinearGradient(colors: [JColors.cyan, JColors.indigo]),
        onTap: _run,
      );
    }
    final statues = _shown == '¡ESTATUAS!';
    return Column(
      children: [
        Text(_shown!,
                key: ValueKey(_shown),
                style: JText.title(statues ? 52 : 90,
                    color: statues ? JColors.cyan : Colors.white))
            .animate(key: ValueKey(_shown))
            .scale(
                begin: const Offset(2, 2),
                curve: Curves.easeOutBack,
                duration: 350.ms)
            .fadeIn(duration: 150.ms),
        if (statues)
          Text('Nadie se mueve… $_freeze',
              style: JText.text(16, color: JColors.textMuted)),
        if (_shown == '¡Libres!')
          TextButton(
            onPressed: _run,
            child: Text('Repetir',
                style: JText.text(14,
                    weight: FontWeight.w700, color: JColors.cyan)),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Al juez: tragamonedas de nombres
// ---------------------------------------------------------------------------
class JudgeSlot extends StatefulWidget {
  const JudgeSlot({super.key, required this.players, required this.chosen});
  final List<Player> players;
  final Player chosen;

  @override
  State<JudgeSlot> createState() => _JudgeSlotState();
}

class _JudgeSlotState extends State<JudgeSlot> {
  late Player _shown = widget.players.first;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _spin();
  }

  Future<void> _spin() async {
    final list = widget.players;
    var idx = 0;
    const steps = 18;
    for (var i = 0; i < steps; i++) {
      await Future<void>.delayed(Duration(milliseconds: 60 + i * i * 2));
      if (!mounted) return;
      idx = (idx + 1) % list.length;
      setState(() => _shown = list[idx]);
      Sound.play(Sfx.tick);
      Haptics.select();
    }
    await Future<void>.delayed(const Duration(milliseconds: 220));
    if (!mounted) return;
    setState(() {
      _shown = widget.chosen;
      _done = true;
    });
    Sound.play(Sfx.drink);
    Haptics.heavy();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        PlayerAvatar(_shown, size: _done ? 90 : 70, active: _done),
        const SizedBox(height: 8),
        Text(_shown.name,
            style: JText.title(_done ? 32 : 26,
                color: _done ? JColors.amber : Colors.white)),
        if (_done)
          Text('es el juez ⚖️', style: JText.text(15, color: JColors.textMuted))
              .animate()
              .fadeIn(),
      ],
    );
  }
}
