import 'dart:math';

import '../models/playing_card.dart';

/// Ruleta ecuatoriana: las 52 cartas boca abajo en círculo alrededor de un
/// vaso. Cada jugador, en orden, saca una carta y se cumple su regla.
/// La 4.ª K se toma el vaso del centro y termina el juego; ahí se cobran
/// las venganzas (Ases guardados).
class RingCard {
  RingCard(this.card, this.angle);
  final PlayingCard card;
  final double angle;
  bool taken = false;
}

enum FourMode { gato, barquito, cultura }

class RouletteGame {
  RouletteGame(this.players, {Random? rng}) : rng = rng ?? Random() {
    final deck = PlayingCard.shuffledDeck(this.rng);
    ring = [
      for (var i = 0; i < deck.length; i++)
        RingCard(deck[i], (i / deck.length) * 2 * pi - pi / 2),
    ];
    for (final p in players) {
      aces[p] = 0;
      brincos[p] = 0;
      judgeCount[p] = 0;
    }
  }

  final List<String> players;
  final Random rng;
  late final List<RingCard> ring;

  int turn = 0;
  int kingsDrawn = 0;
  final Map<String, int> aces = {};
  final Map<String, int> brincos = {};
  final Map<String, int> judgeCount = {};

  String get currentPlayer => players[turn % players.length];

  int get cardsLeft => ring.where((c) => !c.taken).length;

  bool get isOver => kingsDrawn >= 4;

  /// true si la última carta sacada rompió la ruleta.
  bool lastDrawBroke = false;

  /// Las cartas están montadas una sobre otra: si falta una sola, el círculo
  /// sigue unido. Si sacas una carta junto a un espacio vacío, se abre un
  /// hueco y rompes la ruleta (tomas).
  bool wouldBreak(int i) {
    final n = ring.length;
    return ring[(i - 1 + n) % n].taken || ring[(i + 1) % n].taken;
  }

  PlayingCard? draw(int ringIndex) {
    final rc = ring[ringIndex];
    if (rc.taken || isOver) return null;
    lastDrawBroke = wouldBreak(ringIndex);
    rc.taken = true;
    if (rc.card.rank == Rank.king) kingsDrawn++;
    return rc.card;
  }

  void nextTurn() => turn = (turn + 1) % players.length;

  /// Los jugadores se ingresan en el orden en que están sentados, hacia la
  /// derecha. Por eso el anterior está a la izquierda y el siguiente a la
  /// derecha.
  String leftOf(String p) {
    final i = players.indexOf(p);
    return players[(i - 1 + players.length) % players.length];
  }

  String rightOf(String p) {
    final i = players.indexOf(p);
    return players[(i + 1) % players.length];
  }

  /// Juez al azar, priorizando a quien menos veces le ha tocado.
  String pickJudge() {
    final minCount = judgeCount.values.reduce(min);
    final pool = players.where((p) => judgeCount[p] == minCount).toList();
    final chosen = pool[rng.nextInt(pool.length)];
    judgeCount[chosen] = judgeCount[chosen]! + 1;
    return chosen;
  }

  FourMode pickFourMode() =>
      FourMode.values[rng.nextInt(FourMode.values.length)];

  static bool isPum(int n) => n % 7 == 0 || n.toString().contains('7');
}
