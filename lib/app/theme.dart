import 'package:flutter/material.dart';

/// Paleta "Party Gaming Premium": noche profunda + neón fucsia/violeta/cian.
class JColors {
  JColors._();

  static const night = Color(0xFF0D0820);
  static const night2 = Color(0xFF1A1036);
  static const surface = Color(0xFF221845);

  static const fuchsia = Color(0xFFFF2E93);
  static const coral = Color(0xFFFF7A59);
  static const violet = Color(0xFF7B2FF7);
  static const indigo = Color(0xFF5B5BFF);
  static const cyan = Color(0xFF00E5FF);
  static const amber = Color(0xFFFFC83D);
  static const lime = Color(0xFF39FF88);
  static const danger = Color(0xFFFF4D5E);

  static const textMuted = Color(0xB3FFFFFF);

  static const primaryGradient = LinearGradient(
    colors: [fuchsia, violet],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const goldGradient = LinearGradient(
    colors: [amber, coral],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Colores de los palos (rojos y negros de la baraja JPB).
  static const redSuit = [fuchsia, coral];
  static const blackSuit = [cyan, indigo];

  /// Colores para los avatares de jugadores.
  static const players = [
    Color(0xFFFF2E93),
    Color(0xFF00E5FF),
    Color(0xFFFFC83D),
    Color(0xFF39FF88),
    Color(0xFFB26BFF),
    Color(0xFFFF7A59),
    Color(0xFF4DA3FF),
    Color(0xFFFF6BD6),
  ];

  static Color player(int i) => players[i % players.length];
}

class JText {
  JText._();
  static const display = 'Lilita';
  static const body = 'Poppins';

  static TextStyle title(double size, {Color color = Colors.white}) =>
      TextStyle(
        fontFamily: display,
        fontSize: size,
        color: color,
        height: 1.05,
        letterSpacing: 0.5,
      );

  static TextStyle text(double size,
          {FontWeight weight = FontWeight.w500, Color color = Colors.white}) =>
      TextStyle(
        fontFamily: body,
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: 1.3,
      );
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: JColors.fuchsia,
    brightness: Brightness.dark,
  ).copyWith(
    primary: JColors.fuchsia,
    secondary: JColors.cyan,
    tertiary: JColors.amber,
    surface: JColors.night2,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: JColors.night,
    fontFamily: JText.body,
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: JColors.surface,
      contentTextStyle: JText.text(14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
    ),
  );
}
