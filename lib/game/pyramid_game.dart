import 'dart:math';

import '../models/playing_card.dart';

/// Regla del juego (idea original de JPB):
/// - La pirámide usa 13 cartas, una de cada valor (A a K), para que cada
///   valor salga una sola vez. Por eso la forma es 1‑2‑3‑4‑3.
/// - Las 39 cartas restantes se reparten entre los jugadores.
/// - Se revela de abajo hacia arriba, un nivel a la vez.
/// - Las cartas alternan en el orden en que se revelan: toma, da de tomar,
///   toma, da de tomar… Son 13, así que la última (la cima) siempre TOMA.
/// - Nivel 1 = 1 shot por cada carta igual en la mano, nivel 2 = 2 shots,
///   nivel 3 = 3, nivel 4 = 4 y la cima = un vaso entero por carta.
class PyramidSlot {
  PyramidSlot(this.card);
  final PlayingCard card;
  bool revealed = false;
}

class PyramidResult {
  PyramidResult({
    required this.card,
    required this.level,
    required this.isGive,
    required this.matches,
  });

  final PlayingCard card;
  final int level; // 1..5
  final bool isGive;

  /// jugador -> cantidad de cartas iguales que tiene
  final Map<String, int> matches;

  /// Para las estadísticas, un vaso entero cuenta como 5 shots.
  int get sipsPerCard => level;

  String amountFor(int count) => PyramidGame.amountLabel(level, count);
}

class PyramidGame {
  PyramidGame(this.players, {Random? rng}) : _rng = rng ?? Random() {
    _setup();
  }

  /// Cartas por nivel, de abajo (nivel 1) hacia arriba (nivel 5).
  static const levelSizes = [3, 4, 3, 2, 1];

  final List<String> players;
  final Random _rng;

  /// levels[0] = nivel 1 (abajo) ... levels[4] = nivel 5 (cima).
  late final List<List<PyramidSlot>> levels;
  final Map<String, List<PlayingCard>> hands = {};

  int currentLevel = 1;

  static const topLevel = 5;

  /// Cartas reveladas en total: define si la siguiente toma o da de tomar.
  int revealedCount = 0;

  /// La 1.ª, 3.ª, 5.ª… carta toma; la 2.ª, 4.ª… da de tomar.
  bool get nextIsGive => revealedCount.isOdd;

  /// "1 shot", "4 shots", "1 vaso entero", "2 vasos enteros".
  static String amountLabel(int level, int count) {
    if (level >= topLevel) {
      return count == 1 ? '1 vaso entero' : '$count vasos enteros';
    }
    final n = count * level;
    return n == 1 ? '1 shot' : '$n shots';
  }

  /// Lo que vale cada carta igual en este nivel.
  static String unitLabel(int level) => amountLabel(level, 1);

  bool get finished => currentLevel > levelSizes.length;

  void _setup() {
    final deck = PlayingCard.shuffledDeck(_rng);
    final usedRanks = <Rank>{};
    final pyramidCards = <PlayingCard>[];
    for (final c in deck) {
      if (usedRanks.add(c.rank)) pyramidCards.add(c);
      if (pyramidCards.length == 13) break;
    }
    final rest = deck.where((c) => !pyramidCards.contains(c)).toList();

    var i = 0;
    levels = [
      for (final size in levelSizes)
        [for (var k = 0; k < size; k++) PyramidSlot(pyramidCards[i++])],
    ];

    for (final p in players) {
      hands[p] = [];
    }
    for (var k = 0; k < rest.length; k++) {
      hands[players[k % players.length]]!.add(rest[k]);
    }
    for (final h in hands.values) {
      h.sort((a, b) => a.rank.value != b.rank.value
          ? a.rank.value.compareTo(b.rank.value)
          : a.suit.index.compareTo(b.suit.index));
    }
  }

  /// Índice de la siguiente carta a revelar en el nivel actual
  /// (de izquierda a derecha). null si el juego terminó.
  int? get nextIndex {
    if (finished) return null;
    final i = levels[currentLevel - 1].indexWhere((s) => !s.revealed);
    return i < 0 ? null : i;
  }

  /// Orden estricto: de abajo hacia arriba y de izquierda a derecha.
  bool canReveal(int level, int index) =>
      !finished && level == currentLevel && index == nextIndex;

  /// Revela una carta. Devuelve null si no se puede revelar.
  PyramidResult? reveal(int level, int index) {
    if (!canReveal(level, index)) return null;
    final slot = levels[level - 1][index];
    slot.revealed = true;
    final isGive = nextIsGive;
    revealedCount++;

    final matches = <String, int>{};
    for (final p in players) {
      final n = hands[p]!.where((c) => c.rank == slot.card.rank).length;
      if (n > 0) matches[p] = n;
    }
    return PyramidResult(
      card: slot.card,
      level: level,
      isGive: isGive,
      matches: matches,
    );
  }

  bool get levelComplete =>
      !finished && levels[currentLevel - 1].every((s) => s.revealed);

  /// Avanza al siguiente nivel si el actual está completo.
  bool advanceIfComplete() {
    if (levelComplete) {
      currentLevel++;
      return true;
    }
    return false;
  }
}
