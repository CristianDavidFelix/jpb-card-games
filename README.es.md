[English](README.md)

# JPB · Juegos para Beber

App Flutter (+18) con juegos para beber y reglas ecuatorianas.

## Juegos
- **Pirámide**: 13 cartas (una de cada valor A–K) en forma 1‑2‑3‑4‑3. El resto se reparte. Se revela de abajo hacia arriba; las cartas alternan toma / da de tomar (la cima siempre toma). Nivel N = N shots por cada carta igual en la mano; la cima = un vaso entero.
- **Ruleta**: 52 cartas en círculo alrededor del vaso del centro. Reglas A–K (Venganza, A vos, Yo nunca nunca, Gato/Barquito/Cultura chupística, Brinco, Al que ves, Pum, Tocho, Estatuas, Juez, Izquierda, Derecha, Vaso). Si al sacar tu carta dejas un hueco en el círculo, rompiste la ruleta y tomas 1 extra. La 4.ª K se toma el vaso y termina el juego; luego se cobran las venganzas.

## Estructura
```
lib/
  app/        tema (colores, fuentes) y servicios (preferencias, sonido, vibración)
  models/     carta, jugador
  game/       lógica pura de cada juego (testeable)
  data/       contenido: Yo nunca nunca, categorías
  widgets/    baraja JPB dibujada en código, fondo, botones, diálogos
  pages/      pantallas
assets/
  fonts/      Lilita One + Poppins (licencia OFL, incluidas en la app)
  sounds/     efectos generados para la app
```

## Comandos
```
flutter pub get
flutter analyze
flutter test
flutter run
```
