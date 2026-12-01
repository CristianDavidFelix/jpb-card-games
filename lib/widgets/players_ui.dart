import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../app/services.dart';
import '../app/theme.dart';
import '../models/player.dart';
import 'common.dart';

class PlayerAvatar extends StatelessWidget {
  const PlayerAvatar(this.player,
      {super.key, this.size = 44, this.active = false});
  final Player player;
  final double size;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final c = JColors.player(player.colorIndex);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [c, Color.lerp(c, JColors.violet, 0.55)!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: active ? Colors.white : Colors.white.withValues(alpha: 0.25),
          width: active ? 3 : 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: c.withValues(alpha: active ? 0.8 : 0.35),
            blurRadius: active ? 20 : 10,
          ),
        ],
      ),
      child: Text(
        player.initials,
        style: JText.title(size * 0.4),
      ),
    );
  }
}

/// Hoja inferior para elegir a uno o varios jugadores.
/// Devuelve la lista elegida, o null si se cancela.
Future<List<Player>?> pickPlayers(
  BuildContext context, {
  required List<Player> players,
  required String title,
  String? subtitle,
  bool multi = false,
  String confirmLabel = '¡A tomar!',
}) {
  return showModalBottomSheet<List<Player>>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _PickerSheet(
      players: players,
      title: title,
      subtitle: subtitle,
      multi: multi,
      confirmLabel: confirmLabel,
    ),
  );
}

class _PickerSheet extends StatefulWidget {
  const _PickerSheet({
    required this.players,
    required this.title,
    required this.subtitle,
    required this.multi,
    required this.confirmLabel,
  });

  final List<Player> players;
  final String title;
  final String? subtitle;
  final bool multi;
  final String confirmLabel;

  @override
  State<_PickerSheet> createState() => _PickerSheetState();
}

class _PickerSheetState extends State<_PickerSheet> {
  final Set<Player> _sel = {};

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.75,
          ),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
          decoration: BoxDecoration(
            color: JColors.surface,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(widget.title,
                  textAlign: TextAlign.center, style: JText.title(26)),
              if (widget.subtitle != null) ...[
                const SizedBox(height: 4),
                Text(widget.subtitle!,
                    textAlign: TextAlign.center,
                    style: JText.text(14, color: JColors.textMuted)),
              ],
              const SizedBox(height: 16),
              Flexible(
                child: SingleChildScrollView(
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final (i, p) in widget.players.indexed)
                        _chip(p)
                            .animate()
                            .fadeIn(delay: (30 * i).ms, duration: 200.ms)
                            .scale(begin: const Offset(0.8, 0.8)),
                    ],
                  ),
                ),
              ),
              if (widget.multi) ...[
                const SizedBox(height: 16),
                JButton(
                  label: _sel.isEmpty
                      ? 'Elige al menos uno'
                      : '${widget.confirmLabel} (${_sel.length})',
                  onTap: _sel.isEmpty
                      ? null
                      : () => Navigator.pop(
                            context,
                            widget.players.where(_sel.contains).toList(),
                          ),
                ),
              ],
              const SizedBox(height: 4),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Cancelar',
                    style: JText.text(15, color: JColors.textMuted)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip(Player p) {
    final selected = _sel.contains(p);
    final c = JColors.player(p.colorIndex);
    return Pressable(
      onTap: () {
        if (!widget.multi) {
          Navigator.pop(context, [p]);
          return;
        }
        setState(() => selected ? _sel.remove(p) : _sel.add(p));
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.fromLTRB(6, 6, 16, 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(40),
          color: selected
              ? c.withValues(alpha: 0.3)
              : Colors.white.withValues(alpha: 0.06),
          border: Border.all(
              color: selected ? c : Colors.white.withValues(alpha: 0.15),
              width: selected ? 2 : 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            PlayerAvatar(p, size: 36, active: selected),
            const SizedBox(width: 8),
            Text(p.name, style: JText.text(16, weight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

/// Anuncio a pantalla completa tipo "¡Fulano toma!".
void toastDrink(BuildContext context, String text) {
  Sound.play(Sfx.drink);
  Haptics.medium();
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      duration: const Duration(milliseconds: 1600),
      content: Row(
        children: [
          const Icon(Icons.sports_bar_rounded, color: JColors.amber),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: JText.text(15))),
        ],
      ),
    ));
}
