/// Lleva la cuenta de la noche: tragos tomados y regalados por jugador.
class GameStats {
  final Map<String, int> taken = {};
  final Map<String, int> given = {};
  final Map<String, int> vengeances = {};

  void drink(String player, [int amount = 1]) =>
      taken[player] = (taken[player] ?? 0) + amount;

  void give(String player, [int amount = 1]) =>
      given[player] = (given[player] ?? 0) + amount;

  void vengeance(String player) =>
      vengeances[player] = (vengeances[player] ?? 0) + 1;

  int takenBy(String p) => taken[p] ?? 0;
  int givenBy(String p) => given[p] ?? 0;
  int totalTaken() => taken.values.fold(0, (a, b) => a + b);
}
