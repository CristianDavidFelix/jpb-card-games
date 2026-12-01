import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/content.dart';
import '../models/player.dart';

/// Preferencias guardadas en el teléfono.
class Storage {
  Storage._();
  static late SharedPreferences _p;

  static Future<void> init() async {
    _p = await SharedPreferences.getInstance();
  }

  static bool get ageConfirmed => _p.getBool('age_ok') ?? false;
  static set ageConfirmed(bool v) => _p.setBool('age_ok', v);

  static bool get soundOn => _p.getBool('sound_on') ?? true;
  static set soundOn(bool v) => _p.setBool('sound_on', v);

  static bool get vibrationOn => _p.getBool('vibration_on') ?? true;
  static set vibrationOn(bool v) => _p.setBool('vibration_on', v);

  static Intensity get intensity {
    final i = _p.getInt('intensity') ?? Intensity.picante.index;
    return Intensity.values[i.clamp(0, Intensity.values.length - 1)];
  }

  static set intensity(Intensity v) => _p.setInt('intensity', v.index);

  static List<Player> get lastPlayers =>
      Player.decodeList(_p.getString('players'));
  static set lastPlayers(List<Player> v) =>
      _p.setString('players', Player.encodeList(v));
}

enum Sfx {
  tap,
  flip,
  deal,
  reveal,
  drink,
  levelup,
  win,
  alarm,
  tick,
  go,
  glug,
  buzzer,
  whoosh,
}

/// Efectos de sonido. Se mezclan con la música del teléfono (no la pausan).
class Sound {
  Sound._();
  static final Map<Sfx, AudioPlayer> _players = {};

  static Future<void> init() async {
    try {
      await AudioPlayer.global.setAudioContext(AudioContext(
        android: const AudioContextAndroid(
          audioFocus: AndroidAudioFocus.none,
          usageType: AndroidUsageType.game,
          contentType: AndroidContentType.sonification,
        ),
        iOS: AudioContextIOS(category: AVAudioSessionCategory.ambient),
      ));
    } catch (e) {
      debugPrint('AudioContext: $e');
    }
    try {
      for (final s in Sfx.values) {
        final p = AudioPlayer();
        await p.setReleaseMode(ReleaseMode.stop);
        _players[s] = p;
      }
    } catch (e) {
      debugPrint('Audio no disponible: $e');
    }
  }

  static void play(Sfx s) {
    if (!Storage.soundOn) return;
    final p = _players[s];
    if (p == null) return;
    p
        .play(AssetSource('sounds/${s.name}.wav'), mode: PlayerMode.lowLatency)
        .catchError((Object e) => debugPrint('sfx $s: $e'));
  }

  static void stop(Sfx s) {
    _players[s]?.stop().catchError((Object _) {});
  }
}

/// Vibración corta según la intensidad del momento.
class Haptics {
  Haptics._();
  static void light() {
    if (Storage.vibrationOn) HapticFeedback.lightImpact();
  }

  static void medium() {
    if (Storage.vibrationOn) HapticFeedback.mediumImpact();
  }

  static void heavy() {
    if (Storage.vibrationOn) HapticFeedback.heavyImpact();
  }

  static void select() {
    if (Storage.vibrationOn) HapticFeedback.selectionClick();
  }
}

/// Toque estándar de la app: sonido + vibración suave.
void tapFeedback() {
  Sound.play(Sfx.tap);
  Haptics.select();
}
