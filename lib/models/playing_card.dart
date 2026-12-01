import 'dart:math';

/// Palos de la baraja. Los "rojos" (corazones/diamantes) se pintan en la
/// familia fucsia‑coral y los "negros" (tréboles/picas) en cian‑violeta.
enum Suit {
  hearts('Corazones', true),
  diamonds('Diamantes', true),
  clubs('Tréboles', false),
  spades('Picas', false);

  const Suit(this.label, this.isRed);
  final String label;
  final bool isRed;
}

enum Rank {
  ace('A', 1),
  two('2', 2),
  three('3', 3),
  four('4', 4),
  five('5', 5),
  six('6', 6),
  seven('7', 7),
  eight('8', 8),
  nine('9', 9),
  ten('10', 10),
  jack('J', 11),
  queen('Q', 12),
  king('K', 13);

  const Rank(this.label, this.value);
  final String label;
  final int value;

  bool get isFace => this == jack || this == queen || this == king;
}

class PlayingCard {
  const PlayingCard(this.rank, this.suit);

  final Rank rank;
  final Suit suit;

  String get label => '${rank.label} de ${suit.label}';

  @override
  bool operator ==(Object other) =>
      other is PlayingCard && other.rank == rank && other.suit == suit;

  @override
  int get hashCode => Object.hash(rank, suit);

  @override
  String toString() => label;

  /// Baraja completa de 52 cartas (sin comodines).
  static List<PlayingCard> fullDeck() => [
        for (final s in Suit.values)
          for (final r in Rank.values) PlayingCard(r, s),
      ];

  static List<PlayingCard> shuffledDeck([Random? rng]) =>
      fullDeck()..shuffle(rng ?? Random());
}
