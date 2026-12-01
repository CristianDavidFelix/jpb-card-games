import 'dart:convert';

class Player {
  Player(this.name, this.colorIndex);

  final String name;
  final int colorIndex;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2 && parts[1].isNotEmpty) {
      return (parts[0][0] + parts[1][0]).toUpperCase();
    }
    return name.isEmpty ? '?' : name.substring(0, 1).toUpperCase();
  }

  Map<String, dynamic> toJson() => {'n': name, 'c': colorIndex};

  static Player fromJson(Map<String, dynamic> j) =>
      Player(j['n'] as String, (j['c'] as num?)?.toInt() ?? 0);

  static String encodeList(List<Player> players) =>
      jsonEncode(players.map((p) => p.toJson()).toList());

  static List<Player> decodeList(String? raw) {
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => Player.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }
}
