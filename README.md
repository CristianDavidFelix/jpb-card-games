<p align="center">
  <img src="docs/screenshots/icon.png" alt="JPB app icon: three fanned neon cards" width="96">
</p>

# JPB · Card games mobile app

**Party card games for adults (18+), built with Flutter.** Two classic games with Ecuadorian house rules, a custom neon card deck drawn entirely in code, and game logic kept apart from the UI so it can be unit-tested.

![Flutter](https://img.shields.io/badge/Flutter-3.27-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.6-0175C2?logo=dart&logoColor=white)
![Platforms](https://img.shields.io/badge/platforms-Android%20·%20iOS%20·%20Web-555)
![License: MIT](https://img.shields.io/badge/License-MIT-green)

<p align="center">
  <img src="docs/screenshots/home.png" alt="Home screen with the two games" width="200">
  <img src="docs/screenshots/pyramid.png" alt="Pyramid game board" width="200">
  <img src="docs/screenshots/card-reveal.png" alt="A revealed card and who takes the turn" width="200">
  <img src="docs/screenshots/roulette.png" alt="Roulette: 52 cards in a circle around the cup" width="200">
</p>

The interface is in Spanish because the app was made for Ecuador. JPB stands for *Juegos para Beber*. [Leer en español](README.es.md)

## Games

- **Pyramid (Pirámide).** 13 cards, one of each rank, are laid out 1‑2‑3‑4‑3 and the rest of the deck is dealt to the players. Cards are revealed bottom to top, alternating between "you take" and "you give". Each level is worth more, and the top card is worth the most.
- **Roulette (Ruleta).** All 52 cards sit in a circle around a cup. Every rank from A to K has its own rule. Drawing a card next to a gap "breaks the roulette" and costs a penalty, and the fourth King ends the game.

The app also has an age gate, a player list you drag into seating order (the "left/right" rules depend on it), sound effects, haptics, an end-of-game summary, and settings that persist between sessions.

## How it's built

```
lib/
  game/       pure game logic: rules, turns, scoring (no Flutter imports, unit-tested)
  models/     playing card, player
  data/       game content (prompts, categories)
  app/        theme, persisted settings, sound and haptics, the app icon painter
  widgets/    the JPB deck (suits, faces, backs, 3D flip), dialogs, shared UI
  pages/      screens
test/         game logic tests
tool/         renders the app icon from code
```

- **Game logic is plain Dart.** `PyramidGame` and `RouletteGame` take the players and an injectable `Random`, so the tests are deterministic. They cover:
  - deck integrity and reveal order;
  - alternating take/give and the shots per level;
  - the roulette's gap rule and seat-order left/right;
  - how the "judge" rotates;
  - the "Pum" counting rule (7, multiples of 7 and numbers containing a 7).
- **The whole deck is vector.** Suits, court-card glyphs and card backs are `CustomPainter`s with gradients, so they stay sharp at any size and the app ships no card images.
- **The app icon is drawn in code too.** `AppIconPainter` reuses the deck's suit shapes. `tool/generate_app_icon_test.dart` renders it to PNG, and `flutter_launcher_icons` turns that into the Android (adaptive) and iOS icons.
- **Fonts and sounds are bundled:** Lilita One and Poppins (SIL Open Font License, licenses included in `assets/fonts/`) and sound effects made for the app.

The project is about 5,800 lines of Dart (`lib/` plus `test/`).

## Run it

Requires Flutter 3.27 or newer.

```bash
flutter pub get
flutter run            # pick an Android or iOS device, or Chrome
flutter test           # game logic tests
flutter analyze
```

To regenerate the launcher icons after changing `lib/app/app_icon_painter.dart`:

```bash
flutter test tool/generate_app_icon_test.dart
dart run flutter_launcher_icons
```

## Notes

- This is a hobby project for adults (18+). The app asks for age confirmation and reminds players to drink responsibly and never drive after drinking.
- It isn't published on any app store.

## License

[MIT](LICENSE) © 2026 Cristian Félix
