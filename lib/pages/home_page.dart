import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../app/services.dart';
import '../app/theme.dart';
import '../data/content.dart';
import '../models/playing_card.dart';
import '../widgets/background.dart';
import '../widgets/common.dart';
import '../widgets/jpb_card.dart';
import 'players_page.dart';

enum GameType {
  pyramid(
    title: 'Pirámide',
    tagline: 'Arma la pirámide, reza por no tener la carta.',
    players: '1+ jugadores',
    tags: ['Clásico', 'Cartas'],
    colors: [JColors.fuchsia, JColors.violet],
    rules: [
      'Se arma una pirámide de 13 cartas (una de cada valor, de la A a la K). '
          'El resto de la baraja se reparte entre los jugadores.',
      'Se revela en orden, una por una: de abajo hacia arriba y de izquierda a derecha.',
      'Si tienes en tu mano cartas del mismo valor que la revelada, te toca. '
          'Las cartas alternan: toma, da de tomar, toma, da de tomar… '
          'La de la cima siempre toma.',
      'Cada nivel vale más por cada carta igual que tengas: nivel 1 = 1 shot, '
          'nivel 2 = 2 shots, nivel 3 = 3, nivel 4 = 4 y la cima = un vaso entero.',
      'Puedes revisar tus cartas en secreto con el botón "Mis cartas".',
    ],
  ),
  roulette(
    title: 'Ruleta',
    tagline: 'La ruleta ecuatoriana de cartas. Saca, cumple y toma.',
    players: '2+ jugadores',
    tags: ['Ecuatoriano', 'Retos'],
    colors: [JColors.cyan, JColors.indigo],
    rules: [
      'Las 52 cartas boca abajo en círculo alrededor del vaso del centro. '
          'Por turnos, cada jugador saca una carta.',
      'Las cartas se tocan entre sí. Si al sacar tu carta dejas un hueco en el '
          'círculo, rompiste la ruleta: tomas 1 trago extra.',
      'A Venganza: se guarda para el final y haces tomar a quien quieras.',
      '2 A vos: tomas tú.   3 Yo nunca nunca.',
      '4 Al más gato, Mi barquito o Cultura chupística (la app elige).',
      '5 Al brinco: guárdala y úsala cuando quieras. El último en brincar toma.',
      '6 Al que ves.   7 Pum: cuenten sin decir 7, sus múltiplos ni números con 7.',
      '8 Al más tocho: rojas por edad (el menor), negras por estatura (el más bajito).',
      '9 Al que se mueve: 1, 2, 3… ¡estatuas!   10 Juez: la app elige quién toma.',
      'J toma el de la izquierda, Q el de la derecha.',
      'K: echa trago al vaso del centro. La 4.ª K se lo toma todo y termina el juego.',
    ],
  );

  const GameType({
    required this.title,
    required this.tagline,
    required this.players,
    required this.tags,
    required this.colors,
    required this.rules,
  });

  final String title;
  final String tagline;
  final String players;
  final List<String> tags;
  final List<Color> colors;
  final List<String> rules;

  int get minPlayers => this == roulette ? 2 : 1;
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PartyBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              Row(
                children: [
                  GradientText('JPB',
                      gradient: JColors.primaryGradient,
                      style: JText.title(44)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text('Juegos\npara beber',
                        style: JText.text(13,
                            weight: FontWeight.w700, color: JColors.textMuted)),
                  ),
                  RoundIconButton(
                    icon: Icons.tune_rounded,
                    tooltip: 'Ajustes',
                    onTap: () => showSettings(context),
                  ),
                ],
              ).animate().fadeIn(duration: 400.ms),
              const SizedBox(height: 26),
              Text('¿A qué jugamos hoy?', style: JText.title(34))
                  .animate()
                  .fadeIn(delay: 100.ms)
                  .slideX(begin: -0.1),
              const SizedBox(height: 6),
              Text('Elige un juego, agrega a la gente y que empiece la farra.',
                      style: JText.text(15, color: JColors.textMuted))
                  .animate()
                  .fadeIn(delay: 200.ms),
              const SizedBox(height: 24),
              for (final (i, g) in GameType.values.indexed) ...[
                _GameCard(game: g)
                    .animate()
                    .fadeIn(delay: (250 + 120 * i).ms, duration: 400.ms)
                    .slideY(begin: 0.15, curve: Curves.easeOutCubic),
                const SizedBox(height: 18),
              ],
              _ComingSoon().animate().fadeIn(delay: 600.ms),
              const SizedBox(height: 24),
              Text(
                '🍻 Bebe con responsabilidad. Si tomas, no manejes.',
                textAlign: TextAlign.center,
                style: JText.text(12, color: JColors.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GameCard extends StatelessWidget {
  const _GameCard({required this.game});
  final GameType game;

  @override
  Widget build(BuildContext context) {
    final preview = game == GameType.pyramid
        ? const [
            PlayingCard(Rank.king, Suit.hearts),
            PlayingCard(Rank.seven, Suit.spades),
          ]
        : const [
            PlayingCard(Rank.ace, Suit.clubs),
            PlayingCard(Rank.three, Suit.diamonds),
          ];
    return Pressable(
      pressedScale: 0.97,
      onTap: () =>
          Navigator.of(context).push(fadeRoute(PlayersPage(game: game))),
      child: Container(
        height: 190,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          gradient: LinearGradient(
            colors: [
              game.colors[0].withValues(alpha: 0.9),
              game.colors[1].withValues(alpha: 0.9),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
          boxShadow: [
            BoxShadow(
              color: game.colors[0].withValues(alpha: 0.4),
              blurRadius: 30,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: Stack(
            children: [
              Positioned(
                right: -10,
                top: 18,
                child: SizedBox(
                  width: 150,
                  height: 160,
                  child: Stack(
                    children: [
                      Positioned(
                        right: 46,
                        top: 10,
                        child: Transform.rotate(
                          angle: -0.25,
                          child: CardFace(preview[0], width: 78),
                        ),
                      ),
                      Positioned(
                        right: 6,
                        top: 22,
                        child: Transform.rotate(
                          angle: 0.18,
                          child: CardFace(preview[1], width: 78),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(spacing: 6, children: [
                      for (final t in game.tags) Pill(t, color: Colors.white),
                    ]),
                    const Spacer(),
                    Text(game.title, style: JText.title(40)),
                    const SizedBox(height: 4),
                    SizedBox(
                      width: 190,
                      child: Text(game.tagline,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: JText.text(13,
                              color: Colors.white.withValues(alpha: 0.85))),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.group_rounded,
                            size: 16, color: Colors.white),
                        const SizedBox(width: 4),
                        Text(game.players,
                            style: JText.text(12, weight: FontWeight.w700)),
                        const SizedBox(width: 14),
                        Pressable(
                          onTap: () => showRules(context, game),
                          child: Row(children: [
                            const Icon(Icons.menu_book_rounded,
                                size: 16, color: Colors.white),
                            const SizedBox(width: 4),
                            Text('Cómo se juega',
                                style: JText.text(12, weight: FontWeight.w700)
                                    .copyWith(
                                        decoration: TextDecoration.underline,
                                        decorationColor: Colors.white)),
                          ]),
                        ),
                      ],
                    ),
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

class _ComingSoon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Glass(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Transform.rotate(
            angle: -pi / 14,
            child: const CardBack(width: 40),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Más juegos en camino', style: JText.title(20)),
                Text('Yo nunca nunca, Verdad o reto y más.',
                    style: JText.text(13, color: JColors.textMuted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

void showRules(BuildContext context, GameType game) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _SheetFrame(
      title: 'Cómo se juega: ${game.title}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final r in game.rules)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 7, right: 10),
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                          color: game.colors[0], shape: BoxShape.circle),
                    ),
                  ),
                  Expanded(child: Text(r, style: JText.text(15))),
                ],
              ),
            ),
        ],
      ),
    ),
  );
}

void showSettings(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => const _SettingsSheet(),
  );
}

class _SheetFrame extends StatelessWidget {
  const _SheetFrame({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Container(
          constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.8),
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 12),
          decoration: BoxDecoration(
            color: JColors.surface,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: JText.title(26)),
              const SizedBox(height: 16),
              Flexible(child: SingleChildScrollView(child: child)),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Listo',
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

class _SettingsSheet extends StatefulWidget {
  const _SettingsSheet();

  @override
  State<_SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends State<_SettingsSheet> {
  @override
  Widget build(BuildContext context) {
    return _SheetFrame(
      title: 'Ajustes',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _switch('Sonidos', Icons.volume_up_rounded, Storage.soundOn,
              (v) => Storage.soundOn = v),
          _switch('Vibración', Icons.vibration_rounded, Storage.vibrationOn,
              (v) => Storage.vibrationOn = v),
          const SizedBox(height: 16),
          Text('Intensidad del contenido', style: JText.title(20)),
          const SizedBox(height: 4),
          Text('Aplica a "Yo nunca nunca" y a las categorías.',
              style: JText.text(13, color: JColors.textMuted)),
          const SizedBox(height: 10),
          for (final i in Intensity.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Pressable(
                onTap: () => setState(() => Storage.intensity = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    color: Storage.intensity == i
                        ? JColors.fuchsia.withValues(alpha: 0.22)
                        : Colors.white.withValues(alpha: 0.05),
                    border: Border.all(
                      color: Storage.intensity == i
                          ? JColors.fuchsia
                          : Colors.white.withValues(alpha: 0.12),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(i.label,
                                style: JText.text(16, weight: FontWeight.w700)),
                            Text(i.description,
                                style:
                                    JText.text(13, color: JColors.textMuted)),
                          ],
                        ),
                      ),
                      if (Storage.intensity == i)
                        const Icon(Icons.check_circle_rounded,
                            color: JColors.fuchsia),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _switch(
      String label, IconData icon, bool value, ValueChanged<bool> onChanged) {
    return Row(
      children: [
        Icon(icon, color: Colors.white),
        const SizedBox(width: 12),
        Expanded(
            child: Text(label, style: JText.text(16, weight: FontWeight.w600))),
        Switch(
          value: value,
          activeColor: JColors.fuchsia,
          onChanged: (v) => setState(() => onChanged(v)),
        ),
      ],
    );
  }
}
