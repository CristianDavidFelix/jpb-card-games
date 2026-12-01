import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../app/services.dart';
import '../app/theme.dart';
import '../models/player.dart';
import '../widgets/background.dart';
import '../widgets/common.dart';
import '../widgets/players_ui.dart';
import 'home_page.dart';
import 'pyramid_page.dart';
import 'roulette_page.dart';

class PlayersPage extends StatefulWidget {
  const PlayersPage({super.key, required this.game});
  final GameType game;

  @override
  State<PlayersPage> createState() => _PlayersPageState();
}

class _PlayersPageState extends State<PlayersPage> {
  static const maxPlayers = 16;
  late final List<Player> _players = Storage.lastPlayers;
  final _ctrl = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _msg(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  int _nextColor() {
    final used = _players.map((p) => p.colorIndex).toSet();
    for (var i = 0; i < JColors.players.length; i++) {
      if (!used.contains(i)) return i;
    }
    return _players.length % JColors.players.length;
  }

  void _add() {
    final name = _ctrl.text.trim();
    if (name.isEmpty) return;
    if (_players.length >= maxPlayers) {
      _msg('Máximo $maxPlayers jugadores.');
      return;
    }
    if (_players.any((p) => p.name.toLowerCase() == name.toLowerCase())) {
      _msg('"$name" ya está en la lista.');
      return;
    }
    Sound.play(Sfx.deal);
    Haptics.light();
    setState(() => _players.add(Player(name, _nextColor())));
    _ctrl.clear();
    _focus.requestFocus();
  }

  void _start() {
    if (_players.length < widget.game.minPlayers) {
      _msg('${widget.game.title} necesita al menos '
          '${widget.game.minPlayers} jugadores.');
      return;
    }
    Storage.lastPlayers = _players;
    final players = List<Player>.from(_players);
    final page = widget.game == GameType.pyramid
        ? PyramidPage(players: players)
        : RoulettePage(players: players);
    Navigator.of(context).push(fadeRoute(page));
  }

  @override
  Widget build(BuildContext context) {
    final canStart = _players.length >= widget.game.minPlayers;
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: PartyBackground(
        child: SafeArea(
          child: Column(
            children: [
              TopBar(
                title: '¿Quién juega?',
                trailing: _players.length > 1
                    ? RoundIconButton(
                        icon: Icons.shuffle_rounded,
                        tooltip: 'Mezclar orden',
                        onTap: () => setState(() => _players.shuffle()),
                      )
                    : null,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                child: Glass(
                  padding: const EdgeInsets.fromLTRB(18, 4, 6, 4),
                  radius: 40,
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _ctrl,
                          focusNode: _focus,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.done,
                          maxLength: 18,
                          style: JText.text(17, weight: FontWeight.w600),
                          cursorColor: JColors.fuchsia,
                          decoration: InputDecoration(
                            counterText: '',
                            border: InputBorder.none,
                            hintText: 'Nombre del jugador',
                            hintStyle: JText.text(16, color: JColors.textMuted),
                          ),
                          onSubmitted: (_) => _add(),
                        ),
                      ),
                      Pressable(
                        onTap: _add,
                        feedback: false,
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: JColors.primaryGradient,
                          ),
                          child: const Icon(Icons.add_rounded,
                              color: Colors.white, size: 28),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 6, 28, 6),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded,
                        size: 16, color: JColors.textMuted),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Ingrésenlos en el orden en que están sentados, '
                        'hacia la derecha. Arrastra para reordenar.',
                        style: JText.text(12, color: JColors.textMuted),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _players.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.groups_2_rounded,
                                    size: 72, color: Colors.white24)
                                .animate(onPlay: (c) => c.repeat(reverse: true))
                                .moveY(begin: -4, end: 4, duration: 1500.ms),
                            const SizedBox(height: 12),
                            Text('Agrega a los de la farra',
                                style: JText.title(22,
                                    color:
                                        Colors.white.withValues(alpha: 0.6))),
                          ],
                        ),
                      )
                    : ReorderableListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                        buildDefaultDragHandles: false,
                        itemCount: _players.length,
                        proxyDecorator: (child, _, __) =>
                            Material(color: Colors.transparent, child: child),
                        onReorder: (from, to) {
                          setState(() {
                            if (to > from) to--;
                            _players.insert(to, _players.removeAt(from));
                          });
                          Haptics.select();
                        },
                        itemBuilder: (context, i) {
                          final p = _players[i];
                          return KeyedSubtree(
                            key: ValueKey(p.name),
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _PlayerTile(
                                index: i,
                                player: p,
                                onRemove: () {
                                  Haptics.light();
                                  setState(() => _players.removeAt(i));
                                },
                              ),
                            )
                                .animate()
                                .fadeIn(duration: 250.ms)
                                .slideX(begin: 0.2, curve: Curves.easeOutBack),
                          );
                        },
                      ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                child: JButton(
                  label: canStart
                      ? '¡A jugar! (${_players.length})'
                      : 'Mínimo ${widget.game.minPlayers} '
                          '${widget.game.minPlayers == 1 ? 'jugador' : 'jugadores'}',
                  icon: Icons.play_arrow_rounded,
                  onTap: canStart ? _start : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlayerTile extends StatelessWidget {
  const _PlayerTile({
    required this.index,
    required this.player,
    required this.onRemove,
  });

  final int index;
  final Player player;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Glass(
      blur: false,
      padding: const EdgeInsets.fromLTRB(8, 8, 4, 8),
      radius: 22,
      child: Row(
        children: [
          ReorderableDragStartListener(
            index: index,
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 6),
              child: Icon(Icons.drag_indicator_rounded, color: Colors.white38),
            ),
          ),
          PlayerAvatar(player, size: 42),
          const SizedBox(width: 12),
          Expanded(
            child: Text(player.name,
                overflow: TextOverflow.ellipsis,
                style: JText.text(17, weight: FontWeight.w600)),
          ),
          Text('#${index + 1}',
              style: JText.text(13, color: JColors.textMuted)),
          IconButton(
            onPressed: onRemove,
            tooltip: 'Quitar',
            icon: const Icon(Icons.close_rounded, color: Colors.white54),
          ),
        ],
      ),
    );
  }
}
