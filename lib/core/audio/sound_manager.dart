import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Sound effects available across Tiny Worlds mini-games.
enum SoundEffect {
  countdownBeep,
  launchBlast,
  boostWhoosh,
  spinWhee,
  hornToot,
  starChime,
  parachutePop,
  ufoGiggle,
  landingFanfare,
  warpZoom,
  fireworkPop,
  colorMagic,
  musicJingle,
  trainWhistle,
  trainChug,
  trainBoing,
  stationBell,
  boatHorn,
  waterSplash,
  waterCannon,
  treasureDing,
  planeWhoosh,
  planeLoop,
  planeRing,
  planeDrop,
}

/// Safe cross-platform audio helper that never throws in headless tests or
/// browsers with autoplay restrictions.
class SoundManager {
  SoundManager({this.enabled = true});

  final bool enabled;
  final ValueNotifier<bool> isMuted = ValueNotifier<bool>(false);
  final List<AudioPlayer> _pool = <AudioPlayer>[];
  int _nextPlayerIndex = 0;
  int _starChimeStep = 0;
  bool _disposed = false;

  static const int _poolSize = 5;

  static const List<String> _starChimeFiles = <String>[
    'audio/star_chime_1.wav',
    'audio/star_chime_2.wav',
    'audio/star_chime_3.wav',
  ];

  void toggleMute() {
    isMuted.value = !isMuted.value;
  }

  AudioPlayer? _acquirePlayer() {
    if (!enabled || _disposed) return null;
    try {
      if (_pool.length < _poolSize) {
        final player = AudioPlayer();
        player.setReleaseMode(ReleaseMode.stop);
        _pool.add(player);
        return player;
      }
      final player = _pool[_nextPlayerIndex % _pool.length];
      _nextPlayerIndex++;
      return player;
    } catch (_) {
      return null;
    }
  }

  String _assetPathFor(SoundEffect effect) {
    switch (effect) {
      case SoundEffect.countdownBeep:
        return 'audio/countdown_beep.wav';
      case SoundEffect.launchBlast:
        return 'audio/launch_blast.wav';
      case SoundEffect.boostWhoosh:
        return 'audio/boost_whoosh.wav';
      case SoundEffect.spinWhee:
        return 'audio/spin_whee.wav';
      case SoundEffect.hornToot:
        return 'audio/horn_toot.wav';
      case SoundEffect.starChime:
        final path = _starChimeFiles[_starChimeStep % _starChimeFiles.length];
        _starChimeStep++;
        return path;
      case SoundEffect.parachutePop:
        return 'audio/parachute_pop.wav';
      case SoundEffect.ufoGiggle:
        return 'audio/ufo_giggle.wav';
      case SoundEffect.landingFanfare:
        return 'audio/landing_fanfare.wav';
      case SoundEffect.warpZoom:
        return 'audio/warp_zoom.wav';
      case SoundEffect.fireworkPop:
        return 'audio/firework_pop.wav';
      case SoundEffect.colorMagic:
        return 'audio/color_magic.wav';
      case SoundEffect.musicJingle:
        return 'audio/music_jingle.wav';
      case SoundEffect.trainWhistle:
        return 'audio/train_whistle.wav';
      case SoundEffect.trainChug:
        return 'audio/train_chug.wav';
      case SoundEffect.trainBoing:
        return 'audio/train_boing.wav';
      case SoundEffect.stationBell:
        return 'audio/station_bell.wav';
      case SoundEffect.boatHorn:
        return 'audio/boat_horn.wav';
      case SoundEffect.waterSplash:
        return 'audio/water_splash.wav';
      case SoundEffect.waterCannon:
        return 'audio/water_cannon.wav';
      case SoundEffect.treasureDing:
        return 'audio/treasure_ding.wav';
      case SoundEffect.planeWhoosh:
        return 'audio/plane_whoosh.wav';
      case SoundEffect.planeLoop:
        return 'audio/plane_loop.wav';
      case SoundEffect.planeRing:
        return 'audio/plane_ring.wav';
      case SoundEffect.planeDrop:
        return 'audio/plane_drop.wav';
    }
  }

  double _volumeFor(SoundEffect effect) {
    switch (effect) {
      case SoundEffect.launchBlast:
        return 0.65;
      case SoundEffect.hornToot:
        return 0.72;
      case SoundEffect.starChime:
        return 0.62;
      case SoundEffect.countdownBeep:
        return 0.58;
      case SoundEffect.warpZoom:
        return 0.68;
      case SoundEffect.fireworkPop:
        return 0.68;
      case SoundEffect.colorMagic:
        return 0.64;
      case SoundEffect.musicJingle:
        return 0.72;
      case SoundEffect.trainWhistle:
        return 0.68;
      case SoundEffect.trainChug:
        return 0.38;
      case SoundEffect.trainBoing:
        return 0.66;
      case SoundEffect.stationBell:
        return 0.68;
      case SoundEffect.boatHorn:
        return 0.68;
      case SoundEffect.waterSplash:
        return 0.66;
      case SoundEffect.waterCannon:
        return 0.62;
      case SoundEffect.treasureDing:
        return 0.70;
      case SoundEffect.planeWhoosh:
        return 0.64;
      case SoundEffect.planeLoop:
        return 0.66;
      case SoundEffect.planeRing:
        return 0.68;
      case SoundEffect.planeDrop:
        return 0.64;
      default:
        return 0.7;
    }
  }

  Future<void> play(SoundEffect effect) async {
    if (!enabled || isMuted.value || _disposed) return;
    final player = _acquirePlayer();
    if (player == null) return;
    try {
      await player.stop();
      await player.setVolume(_volumeFor(effect));
      await player.play(AssetSource(_assetPathFor(effect)));
    } catch (_) {
      // Swallow platform audio errors so gameplay never interrupts for a child.
    }
  }

  void dispose() {
    _disposed = true;
    for (final player in _pool) {
      try {
        player.dispose();
      } catch (_) {}
    }
    _pool.clear();
    isMuted.dispose();
  }
}
