import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../app/services.dart';
import '../app/theme.dart';
import '../models/player.dart';
import '../widgets/background.dart';
import '../widgets/common.dart';
import '../widgets/players_ui.dart';
import 'roulette_page.dart';

/// "¡Al brinco!": suena la alarma, todos brincan y ponen un dedo en la
/// pantalla. El último dedo en tocar queda marcado en rojo: ese toma.
class BrincoPage extends StatefulWidget {
  const BrincoPage({super.key, required this.session, required this.holder});
  final RouletteSession session;
  final Player holder;

  @override
  State<BrincoPage> createState() => _BrincoPageState();
}

class _Touch {
  _Touch(this.order, this.pos);
  final int order;
  final Offset pos;
}

class _BrincoPageState extends State<BrincoPage> {
  final Map<int, _Touch> _touches = {};
  int? _lastPointer;

  /// Se piden tantos dedos como jugadores (máx. 10 por la pantalla).
  late final int _needed = widget.session.players.length.clamp(2, 10);

  @override
  void initState() {
    super.initState();
    Sound.play(Sfx.alarm);
    Haptics.heavy();
    Future.delayed(const Duration(milliseconds: 250), Haptics.heavy);
    Future.delayed(const Duration(milliseconds: 500), Haptics.heavy);
  }

  void _down(PointerDownEvent e) {
    if (_lastPointer != null || _touches.containsKey(e.pointer)) return;
    Sound.play(Sfx.tap);
    Haptics.light();
    setState(() {
      _touches[e.pointer] = _Touch(_touches.length + 1, e.localPosition);
      if (_touches.length >= _needed) _finish(e.pointer);
    });
  }

  void _finish(int pointer) {
    _lastPointer = pointer;
    Sound.play(Sfx.buzzer);
    Haptics.heavy();
  }

  Future<void> _pick() async {
    final r = await pickPlayers(
      context,
      players: widget.session.players,
      title: '¿Quién fue el último?',
      subtitle: 'Ese toma 🍻',
    );
    if (r == null || r.isEmpty || !mounted) return;
    widget.session.stats.drink(r.first.name);
    toastDrink(context, '¡${r.first.name} fue el último en brincar y toma!');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final done = _lastPointer != null;
    return Scaffold(
      body: PartyBackground(
        accent: JColors.danger,
        child: Stack(
          children: [
            Positioned.fill(
              child: Listener(
                behavior: HitTestBehavior.opaque,
                onPointerDown: _down,
                child: const SizedBox.expand(),
              ),
            ),
            for (final entry in _touches.entries)
              Positioned(
                left: entry.value.pos.dx - 45,
                top: entry.value.pos.dy - 45,
                child: IgnorePointer(
                  child: _TouchMark(
                    order: entry.value.order,
                    last: entry.key == _lastPointer,
                  ),
                ),
              ),
            SafeArea(
              child: IgnorePointer(
                ignoring: !done,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      IgnorePointer(
                        child: Column(
                          children: [
                            Text('¡AL BRINCO!',
                                    style: JText.title(56,
                                        color:
                                            done ? Colors.white : JColors.lime))
                                .animate(onPlay: (c) => c.repeat(reverse: true))
                                .scaleXY(end: 1.08, duration: 400.ms)
                                .shake(hz: 3, duration: 400.ms),
                            Text(
                              done
                                  ? 'El dedo en rojo fue el último. ¡Ese toma!'
                                  : '${widget.holder.name} soltó su 5. '
                                      'Todos brinquen y pongan un dedo en la '
                                      'pantalla. ${_touches.length}/$_needed',
                              textAlign: TextAlign.center,
                              style: JText.text(16),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      if (done) ...[
                        JButton(
                          label: '¿De quién era el dedo?',
                          gradient: const LinearGradient(
                              colors: [JColors.danger, JColors.fuchsia]),
                          onTap: _pick,
                        ),
                        const SizedBox(height: 10),
                        JButton(
                          label: 'Cerrar',
                          outlined: true,
                          onTap: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            if (!done)
              Positioned(
                left: 0,
                right: 0,
                bottom: 24,
                child: SafeArea(
                  child: Center(
                    child: TextButton(
                      onPressed: () {
                        if (_touches.isNotEmpty) {
                          setState(() => _finish(_touches.entries
                              .reduce((a, b) =>
                                  a.value.order > b.value.order ? a : b)
                              .key));
                        } else {
                          _pick();
                        }
                      },
                      child: Text(
                        _touches.isEmpty
                            ? 'Elegir manualmente'
                            : 'Ya están todos',
                        style: JText.text(15,
                            weight: FontWeight.w700, color: Colors.white70),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TouchMark extends StatelessWidget {
  const _TouchMark({required this.order, required this.last});
  final int order;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final c = last ? JColors.danger : JColors.lime;
    return Container(
      width: 90,
      height: 90,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: c.withValues(alpha: 0.25),
        border: Border.all(color: c, width: 4),
        boxShadow: [BoxShadow(color: c.withValues(alpha: 0.7), blurRadius: 30)],
      ),
      child: Text(last ? '🍻' : '$order', style: JText.title(34)),
    ).animate(key: ValueKey(last)).scale(
        begin: const Offset(0.4, 0.4),
        curve: Curves.elasticOut,
        duration: 600.ms);
  }
}
