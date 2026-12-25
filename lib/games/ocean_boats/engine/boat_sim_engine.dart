import 'dart:math' as math;

import '../models/boat_design.dart';
import '../models/boat_world.dart';

/// Pure-Dart deterministic simulation engine for Ocean Boats.
///
/// Designed for a 4-year-old: joyful default sailing, gentle steering,
/// arcing water cannons, a guaranteed-win Treasure Scoop, breaching whales,
/// leaping dolphins, surfable big waves, four magical moods, and interactive
/// tap-to-play underwater friends and floating toys.
class BoatSimEngine {
  BoatSimEngine({int? seed, BoatDesign? initialDesign})
      : _rng = math.Random(seed) {
    if (initialDesign != null) {
      state.boatDesign = initialDesign;
    }
    _populateInitialWorld();
  }

  static const double waterlineYFraction = 0.52;
  static const double islandParallax = 0.45;
  static const double scoopAimRadius = 130.0;

  static const double bobbingSpeed = 16.0;
  static const double sailingSpeed = 115.0;
  static const double turboSpeed = 255.0;

  static const double minBoatScreenXFrac = 0.22;
  static const double maxBoatScreenXFrac = 0.78;

  static const double _accelRate = 220.0;
  static const double _decelRate = 175.0;
  static const double _bigWaveDuration = 1.65;
  static const double _scoopDuration = 1.55;
  static const double _whaleDuration = 4.2;
  static const double _dolphinDuration = 1.8;
  static const double _hornDuration = 0.85;
  static const double _cannonDuration = 0.65;
  static const double _moodFlashDuration = 0.55;
  static const int _maxWakeParticles = 120;
  static const int _minActiveTreasures = 5;

  static const List<int> _rainbowColors = <int>[
    0xFFFF6B6B,
    0xFFFFB347,
    0xFFFFE156,
    0xFF6BE585,
    0xFF4ADEDE,
    0xFF56CCF2,
    0xFFB388FF,
    0xFFFF85C0,
  ];

  static const List<int> _cannonColors = <int>[
    0xFFFFFFFF,
    0xFF9DF2FF,
    0xFF42D6FF,
    0xFF64E8D6,
    0xFFFFE46B,
    0xFFFF8AC2,
  ];

  final math.Random _rng;
  final BoatState state = BoatState();

  int _nextEntityId = 1;
  int? _scoopTargetId;
  SillyCatchKind? _scoopSillyTarget;
  bool _bigWaveSplashDone = false;
  double _wakeSpawnAccum = 0.0;

  /// Converts a world X coordinate into screen X so `distance` equals the boat's world X.
  static double worldToScreenX(
    double worldX,
    double distance,
    double viewportWidth,
    double boatScreenXFrac,
  ) {
    return (worldX - distance) + viewportWidth * boatScreenXFrac;
  }

  /// Computes the resting underwater Y position matching `OceanSceneryPainter`.
  static double underwaterYFor(
    double depthFrac,
    double waterlineY,
    double viewportHeight,
  ) {
    final span = math.max(80.0, viewportHeight - waterlineY - 66.0);
    return waterlineY + 26.0 + depthFrac * span;
  }

  /// Same layered wave crest formula as `OceanSceneryPainter.waveOffsetAt`.
  static double _waveOffsetAt(
    double screenX,
    double distance,
    double elapsedTime, {
    double bigWaveBoost = 0.0,
  }) {
    return math.sin((screenX + distance * 0.65) * 0.022 + elapsedTime * 2.6) *
            (6.5 + bigWaveBoost * 10.0) +
        math.sin((screenX * 0.045) - elapsedTime * 1.9) * 3.0;
  }

  double get _bigWaveBoost =>
      state.bigWaveActive ? math.sin(state.bigWaveProgress * math.pi) : 0.0;

  void _populateInitialWorld() {
    state.speedMode = BoatSpeedMode.sailing;
    state.speed = sailingSpeed;

    // 3 distant tropical islands (two with friendly lighthouses).
    state.islands.addAll(<IslandLandmark>[
      IslandLandmark(
        id: _nextEntityId++,
        worldX: -120.0,
        width: 196.0,
        height: 58.0,
        hasLighthouse: true,
        palmCount: 2,
        seed: 11,
      ),
      IslandLandmark(
        id: _nextEntityId++,
        worldX: 360.0,
        width: 224.0,
        height: 68.0,
        hasLighthouse: false,
        palmCount: 3,
        seed: 29,
      ),
      IslandLandmark(
        id: _nextEntityId++,
        worldX: 830.0,
        width: 184.0,
        height: 54.0,
        hasLighthouse: true,
        palmCount: 1,
        seed: 47,
      ),
    ]);

    // 4 cheerful flapping seagulls gliding across the sky.
    state.seagulls.addAll(<Seagull>[
      Seagull(normX: 0.16, normY: 0.20, speed: 0.032, wingPhase: 0.4, bobTimer: 0.2),
      Seagull(normX: 0.40, normY: 0.15, speed: 0.044, wingPhase: 1.9, bobTimer: 1.1),
      Seagull(normX: 0.66, normY: 0.24, speed: 0.028, wingPhase: 3.1, bobTimer: 2.3),
      Seagull(normX: 0.88, normY: 0.30, speed: 0.038, wingPhase: 4.5, bobTimer: 0.8),
    ]);

    // 7 sea creatures covering all 6 SeaCreatureKind values.
    const creatureKinds = <SeaCreatureKind>[
      SeaCreatureKind.clownfish,
      SeaCreatureKind.turtle,
      SeaCreatureKind.octopus,
      SeaCreatureKind.pufferfish,
      SeaCreatureKind.jellyfish,
      SeaCreatureKind.seahorse,
      SeaCreatureKind.clownfish,
    ];
    for (int i = 0; i < creatureKinds.length; i++) {
      state.creatures.add(
        SeaCreature(
          id: _nextEntityId++,
          kind: creatureKinds[i],
          worldX: -240.0 + i * 165.0 + (_rng.nextDouble() - 0.5) * 40.0,
          depthFrac: 0.18 + (i % 4) * 0.19,
          speed: 20.0 + _rng.nextDouble() * 26.0,
          movingRight: i.isEven,
          phase: _rng.nextDouble() * math.pi * 2.0,
          size: 0.90 + (i % 3) * 0.12,
        ),
      );
    }

    // 5 sparkling treasures covering all 5 TreasureKind values.
    const treasureDepths = <double>[0.78, 0.62, 0.72, 0.48, 0.34];
    for (int i = 0; i < TreasureKind.values.length; i++) {
      state.treasures.add(
        UnderwaterTreasure(
          id: _nextEntityId++,
          kind: TreasureKind.values[i],
          worldX: -140.0 + i * 190.0,
          depthFrac: treasureDepths[i],
          bobPhase: i * 1.15,
          shimmerPhase: i * 0.85,
        ),
      );
    }

    // 3 bobbing surface toys covering all 3 SurfaceToyKind values.
    const toyOffsets = <double>[-150.0, 210.0, 490.0];
    for (int i = 0; i < SurfaceToyKind.values.length; i++) {
      state.surfaceToys.add(
        SurfaceToy(
          id: _nextEntityId++,
          kind: SurfaceToyKind.values[i],
          worldX: toyOffsets[i],
          spinPhase: i * 1.4,
        ),
      );
    }

    state.questTargets = _pickQuestTargets();
    state.questFound = <bool>[false, false, false];
    state.questCompleted = false;
    _updateTreasureAlignment();
  }

  /// Returns a copy of pending sound cues and clears the queue.
  List<BoatSoundCue> takeSoundCues() {
    if (state.pendingSoundCues.isEmpty) return const <BoatSoundCue>[];
    final cues = List<BoatSoundCue>.from(state.pendingSoundCues);
    state.pendingSoundCues.clear();
    return cues;
  }

  void _emit(BoatSoundCue cue) {
    state.pendingSoundCues.add(cue);
  }

  /// Sets the horizontal target position for the boat (clamped `0.22..0.78`).
  void setSteerTarget(double normX) {
    final clamped = normX.clamp(minBoatScreenXFrac, maxBoatScreenXFrac);
    if ((clamped - state.boatScreenXFrac).abs() > 0.04) {
      state.facingRight = clamped >= state.boatScreenXFrac;
    }
    state.targetScreenXFrac = clamped;
  }

  /// Cycles speed mode: `sailing -> turbo -> bobbing -> sailing`.
  void triggerSailOrTurbo() {
    switch (state.speedMode) {
      case BoatSpeedMode.sailing:
        state.speedMode = BoatSpeedMode.turbo;
        state.facingRight = true;
        state.bannerText = 'TURBO SPLASH!';
        state.bannerTimer = 2.0;
        _spawnFoamBurst(state.boatScreenXFrac, waterlineYFraction + 0.01, count: 10);
        _emit(BoatSoundCue.splash);
      case BoatSpeedMode.turbo:
        state.speedMode = BoatSpeedMode.bobbing;
        state.bannerText = 'DRIFTING!';
        state.bannerTimer = 2.0;
        _emit(BoatSoundCue.starChime);
      case BoatSpeedMode.bobbing:
        state.speedMode = BoatSpeedMode.sailing;
        state.facingRight = true;
        state.bannerText = 'SAIL AWAY!';
        state.bannerTimer = 2.0;
        _emit(BoatSoundCue.boatHorn);
    }
  }

  /// Fires 14 arcing aqua/rainbow droplets from the boat bow and bounces nearby toys.
  void triggerWaterCannon() {
    final dir = state.facingRight ? 1.0 : -1.0;
    final bowX = state.boatScreenXFrac + dir * 0.065;
    final bowY = waterlineYFraction - 0.055;

    for (int i = 0; i < 14; i++) {
      final spread = i / 13.0;
      final vx = dir * (0.14 + spread * 0.36 + (_rng.nextDouble() - 0.5) * 0.08);
      final vy = -0.34 - (1.0 - (spread - 0.45).abs()) * 0.36 - _rng.nextDouble() * 0.14;
      state.waterDroplets.add(
        WaterDroplet(
          normX: bowX,
          normY: bowY,
          vx: vx,
          vy: vy,
          maxAge: 0.95 + _rng.nextDouble() * 0.45,
          radius: 4.5 + _rng.nextDouble() * 4.5,
          colorArgb: _cannonColors[i % _cannonColors.length],
        ),
      );
    }

    for (final toy in state.surfaceToys) {
      final dx = toy.worldX - state.distance;
      if (dx.abs() < 420.0 && (dx * dir >= -80.0)) {
        toy.bounceVel = math.max(toy.bounceVel, 225.0);
      }
    }

    state.splashesCount++;
    state.cannonTimer = _cannonDuration;
    _emit(BoatSoundCue.waterCannon);
  }

  /// Drops the golden bubble-claw scoop aimed beneath the boat.
  ///
  /// Locks onto the nearest uncollected treasure within [scoopAimRadius], or
  /// playfully reels up a silly sea catch if no treasure is lined up below.
  void triggerTreasureScoop() {
    final scoop = state.scoopLine;
    // Complete an in-flight scoop cleanly so repeated taps never lose progress.
    if (scoop.active && !scoop.hasGrabbed) {
      _completePendingScoopGrab(scoop);
    }

    UnderwaterTreasure? target;
    double bestDist = double.infinity;
    for (final treasure in state.treasures) {
      if (treasure.collected) continue;
      final d = (treasure.worldX - state.distance).abs();
      if (d <= scoopAimRadius && d < bestDist) {
        bestDist = d;
        target = treasure;
      }
    }

    if (target != null) {
      _scoopTargetId = target.id;
      _scoopSillyTarget = null;
      scoop
        ..active = true
        ..progress = 0.0
        ..depthProgress = 0.0
        ..caughtKind = target.kind
        ..caughtSilly = null
        ..targetWorldX = target.worldX
        ..targetDepthFrac = target.depthFrac
        ..hasGrabbed = false;
    } else {
      final silly = SillyCatchKind.values[_rng.nextInt(SillyCatchKind.values.length)];
      _scoopTargetId = null;
      _scoopSillyTarget = silly;
      scoop
        ..active = true
        ..progress = 0.0
        ..depthProgress = 0.0
        ..caughtKind = null
        ..caughtSilly = silly
        ..targetWorldX = state.distance
        ..targetDepthFrac = 0.62
        ..hasGrabbed = false;
    }

    _emit(BoatSoundCue.boing);
  }

  /// Starts a fresh 3-item Treasure Map quest while preserving the boat design.
  void startNewQuest() {
    state.questTargets = _pickQuestTargets(previous: state.questTargets);
    state.questFound = <bool>[false, false, false];
    state.questCompleted = false;

    for (int i = 0; i < 2; i++) {
      final offset = i == 0
          ? 160.0 + _rng.nextDouble() * 140.0
          : 320.0 + _rng.nextDouble() * 160.0;
      state.treasures.add(
        UnderwaterTreasure(
          id: _nextEntityId++,
          kind: state.questTargets[i],
          worldX: state.distance + offset,
          depthFrac: 0.36 + _rng.nextDouble() * 0.40,
          bobPhase: _rng.nextDouble() * math.pi * 2.0,
          shimmerPhase: _rng.nextDouble() * math.pi * 2.0,
        ),
      );
    }

    _updateTreasureAlignment();
    _spawnSparkleBurst(state.boatScreenXFrac, waterlineYFraction - 0.08, count: 22);
    state.bannerText = 'NEW TREASURE MAP!';
    state.bannerTimer = 2.0;
    _emit(BoatSoundCue.colorMagic);
  }

  /// Calls the giant smiling Blue Whale and two playful leaping dolphins.
  void triggerWhaleShow() {
    final boatOnRight = state.boatScreenXFrac > 0.54;
    state.hornTimer = _hornDuration;
    state.whaleEvent
      ..active = true
      ..progress = 0.0
      ..normX = boatOnRight ? 0.30 : 0.68
      ..facingRight = boatOnRight
      ..spoutPhase = 0.0;

    state.dolphins.addAll(<DolphinLeap>[
      DolphinLeap(startNormX: 0.16, direction: 1.0, arcHeight: 0.15),
      DolphinLeap(startNormX: 0.84, direction: -1.0, arcHeight: 0.19),
    ]);

    state.bannerText = 'WHALE HELLO!';
    state.bannerTimer = 2.4;
    _emit(BoatSoundCue.boatHorn);
  }

  /// Sends a giant turquoise surf wave lifting the boat high into the air.
  void triggerBigWave() {
    state.bigWaveActive = true;
    state.bigWaveTimer = 0.0;
    state.bigWaveProgress = 0.0;
    _bigWaveSplashDone = false;

    _spawnFoamBurst(state.boatScreenXFrac, waterlineYFraction + 0.02, count: 16);
    state.bannerText = 'COWABUNGA WAVE!';
    state.bannerTimer = 2.0;
    _emit(BoatSoundCue.boing);
  }

  /// Cycles through Sunny Lagoon -> Golden Sunset -> Rainbow Showers -> Starry Glow.
  void cycleOceanMood() {
    const moods = OceanMood.values;
    state.mood = moods[(state.mood.index + 1) % moods.length];
    final theme = OceanMoodTheme.of(state.mood);

    state.moodFlashTimer = _moodFlashDuration;
    state.bannerText = theme.name.toUpperCase();
    state.bannerTimer = 2.2;
    _emit(BoatSoundCue.colorMagic);
  }

  /// Applies a customized [BoatDesign] with a joyful sparkle burst.
  void setBoatDesign(BoatDesign design) {
    state.boatDesign = design;
    _spawnSparkleBurst(state.boatScreenXFrac, waterlineYFraction - 0.05, count: 22);
    state.bannerText = 'NEW BOAT READY!';
    state.bannerTimer = 2.2;
    _emit(BoatSoundCue.colorMagic);
  }

  /// Handles direct player taps using normalized coordinates in `[0, 1]`.
  void handleWorldTap(
    double normX,
    double normY,
    double viewportWidth,
    double viewportHeight,
  ) {
    if (viewportWidth <= 0 || viewportHeight <= 0) return;

    final tapX = normX * viewportWidth;
    final tapY = normY * viewportHeight;
    final waterlineY = viewportHeight * waterlineYFraction;
    final boost = _bigWaveBoost;

    // 1. Tap uncollected underwater treasure (radius 44px).
    for (final treasure in state.treasures) {
      if (treasure.collected) continue;
      final tx = worldToScreenX(
        treasure.worldX,
        state.distance,
        viewportWidth,
        state.boatScreenXFrac,
      );
      final ty = underwaterYFor(treasure.depthFrac, waterlineY, viewportHeight) +
          math.sin(treasure.bobPhase) * 6.0;
      if ((tapX - tx) * (tapX - tx) + (tapY - ty) * (tapY - ty) <= 44.0 * 44.0) {
        _collectTreasure(treasure, sparkleX: normX, sparkleY: normY, fanfare: false);
        return;
      }
    }

    // 2. Tap underwater sea creature to make it spin (radius 42px).
    for (final creature in state.creatures) {
      final cx = worldToScreenX(
        creature.worldX,
        state.distance,
        viewportWidth,
        state.boatScreenXFrac,
      );
      final cy = underwaterYFor(creature.depthFrac, waterlineY, viewportHeight) +
          math.sin(creature.phase) * 7.0;
      if ((tapX - cx) * (tapX - cx) + (tapY - cy) * (tapY - cy) <= 42.0 * 42.0) {
        creature.spinTimer = 1.2;
        _spawnSparkleBurst(normX, normY, count: 12);
        _emit(BoatSoundCue.starChime);
        return;
      }
    }

    // 3. Tap floating surface toy to make it bounce high (radius 44px).
    for (final toy in state.surfaceToys) {
      final sx = worldToScreenX(
        toy.worldX,
        state.distance,
        viewportWidth,
        state.boatScreenXFrac,
      );
      final waveY = _waveOffsetAt(sx, state.distance, state.elapsedTime, bigWaveBoost: boost);
      final sy = waterlineY + waveY - toy.bounceOffset - 6.0;
      if ((tapX - sx) * (tapX - sx) + (tapY - sy) * (tapY - sy) <= 44.0 * 44.0) {
        toy.bounceVel = 240.0;
        state.splashesCount++;
        _spawnFoamBurst(normX, normY, count: 10);
        _emit(BoatSoundCue.boing);
        return;
      }
    }

    // 4. Tap the boat itself to toot the horn (radius 64px).
    final boatX = viewportWidth * state.boatScreenXFrac;
    final boatWaveY = _waveOffsetAt(boatX, state.distance, state.elapsedTime, bigWaveBoost: boost);
    final boatY = waterlineY + boatWaveY - state.boatSurfOffset - 18.0;
    if ((tapX - boatX) * (tapX - boatX) + (tapY - boatY) * (tapY - boatY) <= 64.0 * 64.0) {
      state.hornTimer = _hornDuration;
      _spawnSparkleBurst(normX, normY, count: 14);
      _emit(BoatSoundCue.boatHorn);
      return;
    }

    // 5. Anywhere else steers the boat gently toward the tap!
    setSteerTarget(normX);
    _spawnSparkleBurst(normX, normY, count: 8);
    _emit(BoatSoundCue.starChime);
  }

  /// Advances the ocean world simulation by [rawDt] seconds (clamped `0.0..0.05`).
  void step(double rawDt) {
    if (rawDt <= 0.0) return;
    final dt = rawDt.clamp(0.0, 0.05);
    state.elapsedTime += dt;

    _updateTimersAndMood(dt);
    _updateMotionAndBigWave(dt);
    _updateWakeParticles(dt);
    _updateScoopLine(dt);
    _updateWhaleAndDolphins(dt);
    _updateWaterDroplets(dt);
    _updatePopParticles(dt);
    _updateCreatures(dt);
    _updateTreasures(dt);
    _updateTreasureAlignment();
    _updateSurfaceToys(dt);
    _updateIslands(dt);
    _updateSeagulls(dt);
  }

  void _updateTimersAndMood(double dt) {
    if (state.hornTimer > 0.0) {
      state.hornTimer = math.max(0.0, state.hornTimer - dt);
    }
    if (state.cannonTimer > 0.0) {
      state.cannonTimer = math.max(0.0, state.cannonTimer - dt);
    }
    if (state.moodFlashTimer > 0.0) {
      state.moodFlashTimer = math.max(0.0, state.moodFlashTimer - dt);
    }
    if (state.bannerTimer > 0.0) {
      state.bannerTimer = math.max(0.0, state.bannerTimer - dt);
      if (state.bannerTimer == 0.0) {
        state.bannerText = null;
      }
    }

    final targetLantern = state.mood == OceanMood.starryGlow ? 1.0 : 0.0;
    final t = (dt * 3.8).clamp(0.0, 1.0);
    state.lanternAmount += (targetLantern - state.lanternAmount) * t;
    if ((targetLantern - state.lanternAmount).abs() < 0.005) {
      state.lanternAmount = targetLantern;
    }
  }

  void _updateMotionAndBigWave(double dt) {
    final double targetSpeed;
    switch (state.speedMode) {
      case BoatSpeedMode.bobbing:
        targetSpeed = bobbingSpeed;
      case BoatSpeedMode.sailing:
        targetSpeed = sailingSpeed;
      case BoatSpeedMode.turbo:
        targetSpeed = turboSpeed;
    }

    if (state.speed < targetSpeed) {
      state.speed = math.min(targetSpeed, state.speed + _accelRate * dt);
    } else if (state.speed > targetSpeed) {
      state.speed = math.max(targetSpeed, state.speed - _decelRate * dt);
    }

    state.distance += state.speed * dt;

    final clampedTarget =
        state.targetScreenXFrac.clamp(minBoatScreenXFrac, maxBoatScreenXFrac);
    state.targetScreenXFrac = clampedTarget;
    final steerLerp = (dt * 5.0).clamp(0.0, 1.0);
    state.boatScreenXFrac += (clampedTarget - state.boatScreenXFrac) * steerLerp;
    state.boatScreenXFrac =
        state.boatScreenXFrac.clamp(minBoatScreenXFrac, maxBoatScreenXFrac);

    if (state.bigWaveActive) {
      state.bigWaveTimer += dt;
      state.bigWaveProgress =
          (state.bigWaveTimer / _bigWaveDuration).clamp(0.0, 1.0);
      state.boatSurfOffset = math.sin(state.bigWaveProgress * math.pi) * 92.0;

      if (!_bigWaveSplashDone && state.bigWaveProgress >= 0.82) {
        _bigWaveSplashDone = true;
        state.splashesCount++;
        _spawnBigWaveSplashdown();
        _emit(BoatSoundCue.splash);
      }

      if (state.bigWaveProgress >= 1.0) {
        state.bigWaveActive = false;
        state.bigWaveTimer = 0.0;
        state.bigWaveProgress = 0.0;
        state.boatSurfOffset = 0.0;
      }
    } else {
      state.boatSurfOffset = 0.0;
    }

    // Gently align boat pitch with wave slope plus big wave surf angle.
    final refX = state.boatScreenXFrac * 960.0;
    final boost = _bigWaveBoost;
    final yLeft = _waveOffsetAt(refX - 20.0, state.distance, state.elapsedTime, bigWaveBoost: boost);
    final yRight = _waveOffsetAt(refX + 20.0, state.distance, state.elapsedTime, bigWaveBoost: boost);
    double targetAngle = math.atan2(yRight - yLeft, 40.0) * 0.65;
    if (state.bigWaveActive) {
      targetAngle += math.cos(state.bigWaveProgress * math.pi) * -0.22;
    }
    targetAngle = targetAngle.clamp(-0.36, 0.36);
    state.waveRockAngle += (targetAngle - state.waveRockAngle) * (dt * 7.0).clamp(0.0, 1.0);
  }

  void _spawnBigWaveSplashdown() {
    for (int i = 0; i < 14; i++) {
      final side = i.isEven ? 1.0 : -1.0;
      final spread = 0.08 + _rng.nextDouble() * 0.30;
      state.waterDroplets.add(
        WaterDroplet(
          normX: state.boatScreenXFrac + side * 0.03,
          normY: waterlineYFraction,
          vx: side * spread,
          vy: -0.28 - _rng.nextDouble() * 0.30,
          maxAge: 0.70 + _rng.nextDouble() * 0.35,
          radius: 4.5 + _rng.nextDouble() * 4.5,
          colorArgb: i % 3 == 0 ? 0xFFFFFFFF : 0xFF8FF2FF,
        ),
      );
    }
  }

  void _updateWakeParticles(double dt) {
    final double interval;
    switch (state.speedMode) {
      case BoatSpeedMode.turbo:
        interval = 0.045;
      case BoatSpeedMode.sailing:
        interval = 0.085;
      case BoatSpeedMode.bobbing:
        interval = 0.24;
    }

    _wakeSpawnAccum += dt;
    while (_wakeSpawnAccum >= interval) {
      _wakeSpawnAccum -= interval;
      _spawnWakeParticle();
    }

    for (final p in state.wakeParticles) {
      p.age += dt;
      p.worldX += p.vx * dt;
      p.yOffset += p.vy * dt;
    }
    state.wakeParticles.removeWhere((p) => p.age >= p.maxAge);
    if (state.wakeParticles.length > _maxWakeParticles) {
      state.wakeParticles.removeRange(
        0,
        state.wakeParticles.length - _maxWakeParticles,
      );
    }
  }

  void _spawnWakeParticle() {
    final wakeIndex = state.boatDesign.wakeIndex;
    final option = BoatDesignCatalog.optionAt(BoatPartArea.wake, wakeIndex);
    final sternSign = state.facingRight ? -1.0 : 1.0;
    final int colorArgb;
    if (wakeIndex == 1 || wakeIndex == 9) {
      colorArgb = _rainbowColors[_rng.nextInt(_rainbowColors.length)];
    } else {
      colorArgb = _rng.nextBool() ? option.primaryColorArgb : option.accentColorArgb;
    }

    state.wakeParticles.add(
      WakeParticle(
        worldX: state.distance + sternSign * 70.0 + (_rng.nextDouble() - 0.5) * 14.0,
        yOffset: (_rng.nextDouble() - 0.5) * 10.0,
        vx: sternSign * (14.0 + _rng.nextDouble() * 34.0),
        vy: -14.0 + _rng.nextDouble() * 28.0,
        maxAge: 0.90 + _rng.nextDouble() * 0.55,
        size: 6.0 + _rng.nextDouble() * 7.5,
        seedAngle: _rng.nextDouble() * math.pi * 2.0,
        wakeIndex: wakeIndex,
        colorArgb: colorArgb,
      ),
    );
  }

  void _updateScoopLine(double dt) {
    final scoop = state.scoopLine;
    if (!scoop.active) return;

    scoop.progress += dt / _scoopDuration;
    if (scoop.progress < 0.45) {
      scoop.depthProgress = (scoop.progress / 0.45).clamp(0.0, 1.0);
    } else {
      if (!scoop.hasGrabbed) {
        _completePendingScoopGrab(scoop);
      }
      scoop.depthProgress = ((1.0 - scoop.progress) / 0.55).clamp(0.0, 1.0);
    }

    if (scoop.progress >= 1.0) {
      scoop
        ..active = false
        ..progress = 0.0
        ..depthProgress = 0.0
        ..caughtKind = null
        ..caughtSilly = null
        ..hasGrabbed = false;
      _scoopTargetId = null;
      _scoopSillyTarget = null;
    }
  }

  void _completePendingScoopGrab(ScoopLineState scoop) {
    scoop.hasGrabbed = true;
    final sparkleY =
        (waterlineYFraction + 0.14 + scoop.targetDepthFrac * 0.24).clamp(0.55, 0.88);

    final silly = _scoopSillyTarget ?? scoop.caughtSilly;
    if (silly != null) {
      scoop.caughtKind = null;
      scoop.caughtSilly = silly;
      _scoopTargetId = null;
      _scoopSillyTarget = null;
      state.sillyCatchesCount++;
      state.bannerText = 'HAHA! ${silly.displayName}';
      state.bannerTimer = 2.4;
      _spawnFoamBurst(state.boatScreenXFrac, sparkleY, count: 16);
      _emit(BoatSoundCue.boing);
      return;
    }

    UnderwaterTreasure? target;
    if (_scoopTargetId != null) {
      for (final treasure in state.treasures) {
        if (treasure.id == _scoopTargetId && !treasure.collected) {
          target = treasure;
          break;
        }
      }
    }

    if (target != null) {
      scoop.caughtKind = target.kind;
      scoop.caughtSilly = null;
      _collectTreasure(
        target,
        sparkleX: state.boatScreenXFrac,
        sparkleY: sparkleY,
        fanfare: true,
      );
    } else {
      final kind = scoop.caughtKind ?? TreasureKind.chest;
      scoop.caughtKind = kind;
      scoop.caughtSilly = null;
      _scoopTargetId = null;
      state.treasuresCollected++;
      state.bannerText = 'FOUND ${kind.displayName}!';
      state.bannerTimer = 2.4;
      _spawnSparkleBurst(state.boatScreenXFrac, sparkleY, count: 18);
      _ensureMinimumTreasures();
      _emit(BoatSoundCue.treasureDing);
      _emit(BoatSoundCue.landingFanfare);
      _recordQuestTreasure(kind);
    }
  }

  void _collectTreasure(
    UnderwaterTreasure treasure, {
    required double sparkleX,
    required double sparkleY,
    required bool fanfare,
  }) {
    treasure.collected = true;
    if (_scoopTargetId == treasure.id && state.scoopLine.active) {
      state.scoopLine.hasGrabbed = true;
      state.scoopLine.caughtKind = treasure.kind;
      state.scoopLine.caughtSilly = null;
      _scoopTargetId = null;
      _scoopSillyTarget = null;
    }

    state.treasuresCollected++;
    state.bannerText = 'FOUND ${treasure.kind.displayName}!';
    state.bannerTimer = 2.4;
    _spawnSparkleBurst(sparkleX, sparkleY, count: fanfare ? 20 : 14);
    _spawnReplacementTreasureAhead();
    _emit(BoatSoundCue.treasureDing);
    if (fanfare) {
      _emit(BoatSoundCue.landingFanfare);
    }
    _recordQuestTreasure(treasure.kind);
  }

  void _recordQuestTreasure(TreasureKind kind) {
    if (state.questCompleted) return;
    for (int i = 0; i < state.questTargets.length && i < state.questFound.length; i++) {
      if (!state.questFound[i] && state.questTargets[i] == kind) {
        state.questFound[i] = true;
        break;
      }
    }

    if (state.questTargets.isNotEmpty &&
        state.questTargets.length == state.questFound.length &&
        state.questFound.every((f) => f)) {
      state.questCompleted = true;
      state.questsCompletedCount++;
      triggerWhaleShow();
      _spawnSparkleBurst(0.5, 0.36, count: 28);
      _spawnSparkleBurst(state.boatScreenXFrac, waterlineYFraction - 0.08, count: 20);
      state.bannerText = 'TREASURE MAP COMPLETE! ★★★';
      state.bannerTimer = 3.2;
      _emit(BoatSoundCue.landingFanfare);
    }
  }

  List<TreasureKind> _pickQuestTargets({List<TreasureKind>? previous}) {
    final pool = List<TreasureKind>.from(TreasureKind.values);
    pool.shuffle(_rng);
    final picked = pool.sublist(0, 3);
    if (previous != null &&
        previous.length == 3 &&
        picked.every((k) => previous.contains(k))) {
      final remaining = pool.sublist(3);
      if (remaining.isNotEmpty) {
        picked[0] = remaining.first;
      }
    }
    return picked;
  }

  List<TreasureKind> _unfoundQuestKinds() {
    final needed = <TreasureKind>[];
    for (int i = 0; i < state.questTargets.length && i < state.questFound.length; i++) {
      if (!state.questFound[i]) {
        needed.add(state.questTargets[i]);
      }
    }
    return needed;
  }

  TreasureKind _pickTreasureKind() {
    final unfound = _unfoundQuestKinds();
    if (unfound.isNotEmpty && _rng.nextDouble() < 0.7) {
      return unfound[_rng.nextInt(unfound.length)];
    }
    return TreasureKind.values[_rng.nextInt(TreasureKind.values.length)];
  }

  void _updateTreasureAlignment() {
    state.treasureAlignedBelow = state.treasures.any(
      (t) => !t.collected && (t.worldX - state.distance).abs() <= scoopAimRadius,
    );
  }

  void _spawnReplacementTreasureAhead() {
    double farthestX = state.distance + 320.0;
    for (final t in state.treasures) {
      if (!t.collected && t.worldX > farthestX) {
        farthestX = t.worldX;
      }
    }
    state.treasures.add(
      UnderwaterTreasure(
        id: _nextEntityId++,
        kind: _pickTreasureKind(),
        worldX: farthestX + 180.0 + _rng.nextDouble() * 140.0,
        depthFrac: 0.30 + _rng.nextDouble() * 0.52,
        bobPhase: _rng.nextDouble() * math.pi * 2.0,
        shimmerPhase: _rng.nextDouble() * math.pi * 2.0,
      ),
    );
  }

  void _ensureMinimumTreasures() {
    int activeCount = 0;
    for (final t in state.treasures) {
      if (!t.collected) activeCount++;
    }
    while (activeCount < _minActiveTreasures) {
      _spawnReplacementTreasureAhead();
      activeCount++;
    }
  }

  void _updateWhaleAndDolphins(double dt) {
    final whale = state.whaleEvent;
    if (whale.active) {
      whale.progress += dt / _whaleDuration;
      whale.spoutPhase += dt * 7.5;
      if (whale.progress >= 1.0) {
        whale.active = false;
        whale.progress = 0.0;
      }
    }

    for (final d in state.dolphins) {
      d.progress += dt / _dolphinDuration;
    }
    state.dolphins.removeWhere((d) => d.progress >= 1.0);
  }

  void _updateWaterDroplets(double dt) {
    for (final d in state.waterDroplets) {
      final prevY = d.normY;
      d.age += dt;
      d.normX += d.vx * dt;
      d.normY += d.vy * dt;
      d.vy += 1.45 * dt;

      if (prevY < waterlineYFraction && d.normY >= waterlineYFraction) {
        _spawnFoamBurst(d.normX, waterlineYFraction, count: 2);
        // Bounce surface toys hit by water droplets (assuming ~960px reference viewport).
        for (final toy in state.surfaceToys) {
          final toyNormX =
              state.boatScreenXFrac + (toy.worldX - state.distance) / 960.0;
          if ((toyNormX - d.normX).abs() < 0.065) {
            toy.bounceVel = math.max(toy.bounceVel, 185.0);
          }
        }
      }
    }
    state.waterDroplets.removeWhere((d) => d.age >= d.maxAge || d.normY > 0.94);
  }

  void _updatePopParticles(double dt) {
    for (final p in state.popParticles) {
      p.age += dt;
      p.normX += p.vx * dt;
      p.normY += p.vy * dt;
      p.vy += 0.45 * dt;
    }
    state.popParticles.removeWhere((p) => p.age >= p.maxAge);
  }

  void _updateCreatures(double dt) {
    double farthestX = state.distance + 450.0;
    for (final c in state.creatures) {
      if (c.worldX > farthestX) farthestX = c.worldX;
    }

    for (final c in state.creatures) {
      c.worldX += (c.movingRight ? 1.0 : -1.0) * c.speed * dt;
      c.phase += dt * 3.0;
      if (c.spinTimer > 0.0) {
        c.spinTimer = math.max(0.0, c.spinTimer - dt);
      }

      if (c.worldX < state.distance - 720.0) {
        c.worldX = farthestX + 120.0 + _rng.nextDouble() * 140.0;
        farthestX = c.worldX;
        c.depthFrac = 0.18 + _rng.nextDouble() * 0.64;
        c.movingRight = _rng.nextBool();
      } else if (c.worldX > state.distance + 1320.0) {
        c.movingRight = false;
      }
    }
  }

  void _updateTreasures(double dt) {
    state.treasures.removeWhere((t) => t.collected);

    double farthestX = state.distance + 260.0;
    for (final t in state.treasures) {
      t.bobPhase += dt * 2.2;
      t.shimmerPhase += dt * 3.6;
      if (t.worldX > farthestX) farthestX = t.worldX;
    }

    for (final t in state.treasures) {
      if (t.worldX < state.distance - 680.0 && t.id != _scoopTargetId) {
        t.worldX = farthestX + 180.0 + _rng.nextDouble() * 140.0;
        t.depthFrac = 0.30 + _rng.nextDouble() * 0.52;
        t.kind = _pickTreasureKind();
        farthestX = t.worldX;
      }
    }

    _ensureMinimumTreasures();
  }

  void _updateSurfaceToys(double dt) {
    double farthestX = state.distance + 380.0;
    for (final toy in state.surfaceToys) {
      if (toy.worldX > farthestX) farthestX = toy.worldX;
    }

    for (final toy in state.surfaceToys) {
      toy.spinPhase += dt * 2.2;
      if (toy.bounceOffset > 0.0 || toy.bounceVel > 0.0) {
        toy.bounceOffset += toy.bounceVel * dt;
        toy.bounceVel -= 620.0 * dt;
        if (toy.bounceOffset <= 0.0) {
          toy.bounceOffset = 0.0;
          toy.bounceVel = 0.0;
        }
      }

      if (toy.worldX < state.distance - 640.0) {
        toy.worldX = farthestX + 260.0 + _rng.nextDouble() * 150.0;
        farthestX = toy.worldX;
      }
    }
  }

  void _updateIslands(double dt) {
    final parallaxDist = state.distance * islandParallax;
    double farthestX = parallaxDist + 620.0;
    for (final island in state.islands) {
      if (island.worldX > farthestX) farthestX = island.worldX;
    }

    for (final island in state.islands) {
      if (island.worldX < parallaxDist - 840.0) {
        island.worldX = farthestX + 420.0 + _rng.nextDouble() * 180.0;
        island.width = 175.0 + _rng.nextDouble() * 58.0;
        island.height = 50.0 + _rng.nextDouble() * 22.0;
        island.hasLighthouse = _rng.nextDouble() < 0.5;
        island.palmCount = island.hasLighthouse ? 1 + _rng.nextInt(2) : 2 + _rng.nextInt(2);
        island.seed = _rng.nextInt(1000);
        farthestX = island.worldX;
      }
    }
  }

  void _updateSeagulls(double dt) {
    for (final gull in state.seagulls) {
      gull.normX -= gull.speed * dt;
      gull.wingPhase += dt * 6.0;
      gull.bobTimer += dt * 2.1;
      if (gull.normX < -0.14) {
        gull.normX = 1.12 + _rng.nextDouble() * 0.24;
        gull.normY = 0.14 + _rng.nextDouble() * 0.20;
        gull.speed = 0.025 + _rng.nextDouble() * 0.032;
      }
    }
  }

  void _spawnSparkleBurst(double normX, double normY, {required int count}) {
    for (int i = 0; i < count; i++) {
      final angle = _rng.nextDouble() * math.pi * 2.0;
      final mag = 0.06 + _rng.nextDouble() * 0.24;
      state.popParticles.add(
        BoatPopParticle(
          normX: normX,
          normY: normY,
          vx: math.cos(angle) * mag,
          vy: math.sin(angle) * mag - 0.12,
          maxAge: 0.65 + _rng.nextDouble() * 0.45,
          size: 6.5 + _rng.nextDouble() * 7.5,
          colorArgb: _rainbowColors[i % _rainbowColors.length],
          isStar: i.isEven,
        ),
      );
    }
  }

  void _spawnFoamBurst(double normX, double normY, {required int count}) {
    for (int i = 0; i < count; i++) {
      final angle = -math.pi * _rng.nextDouble();
      final mag = 0.05 + _rng.nextDouble() * 0.18;
      state.popParticles.add(
        BoatPopParticle(
          normX: normX,
          normY: normY,
          vx: math.cos(angle) * mag,
          vy: math.sin(angle) * mag - 0.08,
          maxAge: 0.45 + _rng.nextDouble() * 0.35,
          size: 4.5 + _rng.nextDouble() * 5.0,
          colorArgb: i.isEven ? 0xFFFFFFFF : 0xFF9DF2FF,
          isStar: false,
        ),
      );
    }
  }
}
