import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:juegosparabeber/game/pyramid_game.dart';
import 'package:juegosparabeber/game/roulette_game.dart';
import 'package:juegosparabeber/models/playing_card.dart';

void main() {
  test('La baraja tiene 52 cartas únicas', () {
    final deck = PlayingCard.fullDeck();
    expect(deck.length, 52);
    expect(deck.toSet().length, 52);
  });

  group('Pirámide', () {
    test('13 cartas, una de cada valor, y el resto repartido', () {
      final g = PyramidGame(['Ana', 'Beto', 'Caro'], rng: Random(1));
      final cards = g.levels.expand((l) => l).map((s) => s.card).toList();
      expect(cards.length, 13);
      expect(cards.map((c) => c.rank).toSet().length, 13);
      final dealt = g.hands.values.fold<int>(0, (a, h) => a + h.length);
      expect(dealt, 39);
    });

    test('Solo se revela el nivel actual, de abajo hacia arriba', () {
      final g = PyramidGame(['Ana', 'Beto'], rng: Random(2));
      expect(g.canReveal(2, 0), isFalse);
      expect(g.canReveal(1, 1), isFalse); // no se puede saltar la 1.ª carta
      for (var i = 0; i < 3; i++) {
        expect(g.reveal(1, i), isNotNull);
      }
      expect(g.advanceIfComplete(), isTrue);
      expect(g.currentLevel, 2);
      expect(g.canReveal(2, 0), isTrue);
    });

    test('Alterna toma / da de tomar y la cima siempre toma', () {
      final g = PyramidGame(['Ana'], rng: Random(3));
      final results = <PyramidResult>[];
      for (var level = 1; level <= 5; level++) {
        for (var i = 0; i < PyramidGame.levelSizes[level - 1]; i++) {
          results.add(g.reveal(level, i)!);
        }
        g.advanceIfComplete();
      }
      expect(results.length, 13);
      for (var k = 0; k < 13; k++) {
        expect(results[k].isGive, k.isOdd);
      }
      expect(results.last.level, 5);
      expect(results.last.isGive, isFalse);
      // Con un solo jugador, siempre tiene 3 cartas de cada valor.
      expect(results.first.matches['Ana'], 3);
      expect(g.finished, isTrue);
    });

    test('Shots por nivel y vaso entero en la cima', () {
      expect(PyramidGame.amountLabel(1, 3), '3 shots');
      expect(PyramidGame.amountLabel(2, 2), '4 shots');
      expect(PyramidGame.amountLabel(1, 1), '1 shot');
      expect(PyramidGame.amountLabel(5, 1), '1 vaso entero');
    });
  });

  group('Ruleta', () {
    test('La 4.ª K termina el juego', () {
      final g = RouletteGame(['Ana', 'Beto'], rng: Random(4));
      var kings = 0;
      for (var i = 0; i < g.ring.length && !g.isOver; i++) {
        final c = g.draw(i)!;
        if (c.rank == Rank.king) kings++;
      }
      expect(kings, 4);
      expect(g.isOver, isTrue);
    });

    test('Sacar junto a un hueco rompe la ruleta', () {
      final g = RouletteGame(['Ana', 'Beto'], rng: Random(6));
      g.draw(10);
      expect(g.lastDrawBroke, isFalse); // primera carta: nunca rompe
      g.draw(20);
      expect(g.lastDrawBroke, isFalse); // lejos de otro hueco
      g.draw(11);
      expect(g.lastDrawBroke, isTrue); // al lado del hueco de la 10
    });

    test('Izquierda y derecha según el orden de los asientos', () {
      final g = RouletteGame(['Ana', 'Beto', 'Caro']);
      expect(g.leftOf('Ana'), 'Caro');
      expect(g.rightOf('Ana'), 'Beto');
    });

    test('El juez se reparte entre todos antes de repetir', () {
      final g = RouletteGame(['Ana', 'Beto', 'Caro'], rng: Random(5));
      final picks = {g.pickJudge(), g.pickJudge(), g.pickJudge()};
      expect(picks.length, 3);
    });

    test('Pum: 7, múltiplos de 7 y números con 7', () {
      expect(RouletteGame.isPum(7), isTrue);
      expect(RouletteGame.isPum(14), isTrue);
      expect(RouletteGame.isPum(17), isTrue);
      expect(RouletteGame.isPum(27), isTrue);
      expect(RouletteGame.isPum(8), isFalse);
      expect(RouletteGame.isPum(20), isFalse);
    });
  });
}
