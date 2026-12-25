import 'dart:math' as math;

import '../models/train_design.dart';
import '../models/train_world.dart';

/// Pure-Dart deterministic simulation engine for Choo-Choo Express.
///
/// Designed for a 4-year-old: gentle braking, playful domino wave jumps,
/// joyful station boarding (both auto-board on stop and direct tap),
/// interactive scenery props, tunnels with automatic headlights, bridges,
/// balloon showers, and four vibrant biomes.
class ChooChooSimEngine {
  ChooChooSimEngine({int? seed, TrainDesign? initialDesign})
      : _rng = math.Random(seed) {
    state = _createInitialState();
    if (initialDesign != null) {
      state.trainDesign = initialDesign;
    }
  }

  static const int stopsPerRoute = 3;
  static const double cruiseSpeed = 190.0;
  static const double turboSpeed = 340.0;
  static const double initialStationDistance = 2400.0;
  static const double stationSpacing = 3600.0;
  static const double stationSlowdownDistance = 540.0;
  static const double stationApproachSpeed = 58.0;
  static const double stationAutoStopDistance = 52.0;
  static const double pixelsPerWorldUnit = 1.0;
  static const double railYFraction = 0.58;

  static const double _accelRate = 280.0;
  static const double _brakeRate = 260.0;
  static const double _stationBrakeRate = 380.0;
  static const double _wheelRadius = 22.0;
  static const double _hopImpulse = 520.0;
  static const double _hopGravity = 1500.0;
  static const double _car1HopDelay = 0.10;
  static const double _car2HopDelay = 0.20;
  static const double _smokestackXOffset = 104.0;
  static const double _smokestackYOffset = 78.0;
  static const double _boardingDuration = 0.85;
  static const int _maxPassengers = 6;

  static const List<int> _rainbowColors = <int>[
    0xFFFF6B6B,
    0xFFFFB347,
    0xFFFFE156,
    0xFF6BE585,
    0xFF56CCF2,
    0xFFB388FF,
    0xFFFF85C0,
  ];

  static const List<int> _stationRoofColors = <int>[
    0xFFE8524A,
    0xFF28A4E8,
    0xFF9C5CFF,
    0xFF3CC272,
    0xFFFF9636,
  ];

  final math.Random _rng;
  late TrainState state;

  double _engineHopVy = 0.0;
  final List<double> _carHopVy = <double>[0.0, 0.0];
  final List<double> _carHopDelay = <double>[-1.0, -1.0];

  double _smokeSpawnAccum = 0.0;
  double _chugAccum = 0.0;
  double _featureBaseX = initialStationDistance;
  double _legStartDistance = 0.0;
  bool _playerStoppedAtCurrentStation = false;
  int _nextAnimalIndex = 2;
  int _nextStationRoofIndex = 1;

  /// Converts a world X coordinate into logical screen X relative to the train.
  static double worldToScreenX(
    double worldX,
    double distance,
    double viewportWidth,
  ) {
    return viewportWidth * 0.50 + (worldX - distance) * pixelsPerWorldUnit;
  }

  TrainState _createInitialState() {
    final firstStation = TrainStation(
      worldX: initialStationDistance,
      waitingAnimal: AnimalFriend.values[_nextAnimalIndex],
      roofColorArgb: _stationRoofColors[0],
    );
    _nextAnimalIndex = (_nextAnimalIndex + 1) % AnimalFriend.values.length;

    final bridges = <BridgeSegment>[
      BridgeSegment(startX: 440.0, endX: 760.0),
      BridgeSegment(startX: 1780.0, endX: 2080.0),
    ];
    final tunnels = <TunnelSegment>[
      TunnelSegment(startX: 1120.0, endX: 1500.0),
    ];

    final s = TrainState(
      smokePuffs: <SmokePuff>[],
      balloons: <TrackBalloon>[],
      props: <TrackProp>[],
      popParticles: <TrainPopParticle>[],
      tunnels: tunnels,
      bridges: bridges,
      nextStation: firstStation,
    );

    // Populate tunnels and bridges for subsequent legs ahead of the first station.
    _featureBaseX = firstStation.worldX;
    while (_featureBaseX < s.distance + 4400.0) {
      tunnels.add(
        TunnelSegment(
          startX: _featureBaseX + 480.0,
          endX: _featureBaseX + 860.0,
        ),
      );
      bridges.add(
        BridgeSegment(
          startX: _featureBaseX + 1320.0,
          endX: _featureBaseX + 1680.0,
        ),
      );
      tunnels.add(
        TunnelSegment(
          startX: _featureBaseX + 2120.0,
          endX: _featureBaseX + 2480.0,
        ),
      );
      bridges.add(
        BridgeSegment(
          startX: _featureBaseX + 2840.0,
          endX: _featureBaseX + 3140.0,
        ),
      );
      _featureBaseX += stationSpacing;
    }

    // Populate initial biome props and a welcoming handful of overhead balloons.
    s.props.addAll(
      _generatePropsInRange(
        biome: s.biome,
        fromX: -650.0,
        toX: 2200.0,
        tunnels: s.tunnels,
        bridges: s.bridges,
        station: s.nextStation,
      ),
    );
    s.balloons.addAll(<TrackBalloon>[
      TrackBalloon(
        worldX: 280.0,
        heightAboveRail: 165.0,
        colorArgb: _rainbowColors[0],
        bobPhase: 0.3,
      ),
      TrackBalloon(
        worldX: 520.0,
        heightAboveRail: 145.0,
        colorArgb: _rainbowColors[2],
        bobPhase: 1.4,
        isStar: true,
      ),
      TrackBalloon(
        worldX: 830.0,
        heightAboveRail: 185.0,
        colorArgb: _rainbowColors[4],
        bobPhase: 2.6,
      ),
    ]);

    return s;
  }

  /// Drains and returns sound cues emitted since the last call.
  List<TrainSoundCue> takeSoundCues() {
    if (state.pendingSoundCues.isEmpty) return const <TrainSoundCue>[];
    final cues = List<TrainSoundCue>.from(state.pendingSoundCues);
    state.pendingSoundCues.clear();
    return cues;
  }

  void _emit(TrainSoundCue cue) {
    state.pendingSoundCues.add(cue);
  }

  /// Gently brakes the train toward a full stop.
  void triggerStop() {
    state.speedMode = TrainSpeedMode.stopped;
    final station = state.nextStation;
    if (station != null && !station.boarded) {
      final ahead = station.worldX - state.distance;
      if (ahead <= stationSlowdownDistance && ahead >= -40.0) {
        _playerStoppedAtCurrentStation = true;
      }
    }
  }

  /// Cycles throttle upward: stopped → cruising → turbo (and refreshes turbo).
  void triggerGoOrTurbo() {
    if (state.routeCompleted) {
      triggerWhistle();
      return;
    }
    final station = state.nextStation;
    if (station != null && !station.boarded) {
      final ahead = station.worldX - state.distance;
      if (ahead <= stationAutoStopDistance && ahead >= -40.0) {
        if (state.boardingAnim == null) {
          _startBoarding(station);
        }
        triggerWhistle();
        return;
      }
    }
    switch (state.speedMode) {
      case TrainSpeedMode.stopped:
        state.speedMode = TrainSpeedMode.cruising;
        _emit(TrainSoundCue.whistle);
        _spawnSmokeBurst(count: 6, forceRainbow: false);
      case TrainSpeedMode.cruising:
        state.speedMode = TrainSpeedMode.turbo;
        state.turboGlowTimer = 1.2;
        _emit(TrainSoundCue.whistle);
        _spawnSmokeBurst(count: 10, forceRainbow: true);
      case TrainSpeedMode.turbo:
        state.turboGlowTimer = 1.2;
        _spawnSmokeBurst(count: 8, forceRainbow: true);
        _emit(TrainSoundCue.chug);
    }
  }

  /// Directly sets the conductor throttle mode.
  void setSpeedMode(TrainSpeedMode mode) {
    state.speedMode = mode;
    if (mode == TrainSpeedMode.turbo) {
      state.turboGlowTimer = 1.2;
    }
  }

  /// Launches a playful domino wave jump: engine first, then Car 1, then Car 2.
  void triggerJump() {
    _engineHopVy = _hopImpulse;
    _carHopDelay[0] = _car1HopDelay;
    _carHopDelay[1] = _car2HopDelay;
    _emit(TrainSoundCue.boing);
  }

  /// Blows the cheerful steam whistle, bursts 10 puffs, and wiggles nearby props.
  void triggerWhistle() {
    state.whistleTimer = 0.55;
    _spawnSmokeBurst(count: 10, forceRainbow: false);
    for (final prop in state.props) {
      if ((prop.worldX - state.distance).abs() < 460.0) {
        prop.wiggleTimer = 0.9;
      }
    }
    _emit(TrainSoundCue.whistle);
  }

  /// Spawns 7 colorful floating balloons (including star balloons) ahead.
  void triggerBalloonShower() {
    for (int i = 0; i < 7; i++) {
      final baseOffset = 60.0 + i * 70.0;
      final jitter = (_rng.nextDouble() - 0.5) * 28.0;
      final worldX = state.distance + (baseOffset + jitter).clamp(60.0, 480.0);
      final height = 115.0 + _rng.nextDouble() * 105.0;
      final isStar = i == 1 || i == 4 || i == 6;
      state.balloons.add(
        TrackBalloon(
          worldX: worldX,
          heightAboveRail: height,
          colorArgb: _rainbowColors[(i + _rng.nextInt(3)) % _rainbowColors.length],
          bobPhase: _rng.nextDouble() * math.pi * 2.0,
          isStar: isStar,
        ),
      );
    }
    _emit(TrainSoundCue.fireworkPop);
  }

  /// Cycles through Sunny Meadow → Beach Boardwalk → Snowy Mountain → Starry Night.
  void cycleBiome() {
    const biomes = TrainBiome.values;
    final nextIndex = (state.biome.index + 1) % biomes.length;
    state.biome = biomes[nextIndex];
    final theme = TrainBiomeTheme.of(state.biome);

    state.biomeFlashTimer = 0.65;
    state.bannerText = '${theme.name.toUpperCase()}!';
    state.bannerTimer = 2.4;

    state.props
      ..clear()
      ..addAll(
        _generatePropsInRange(
          biome: state.biome,
          fromX: state.distance - 700.0,
          toX: state.distance + 2200.0,
          tunnels: state.tunnels,
          bridges: state.bridges,
          station: state.nextStation,
        ),
      );

    _spawnConfettiBurst(0.50, 0.34, count: 20);
    _emit(TrainSoundCue.colorMagic);
  }

  /// Applies a customized [TrainDesign] with celebratory sparkle confetti.
  void setTrainDesign(TrainDesign design) {
    state.trainDesign = design;
    state.biomeFlashTimer = 0.35;
    _spawnConfettiBurst(0.50, 0.48, count: 22);
    _emit(TrainSoundCue.colorMagic);
  }

  /// Resets the 3-stop journey and spawns a fresh station ahead while
  /// preserving [TrainState.trainDesign], [TrainState.biome], and passengers.
  void startNewRoute() {
    state.stopsCompleted = 0;
    state.routeCompleted = false;
    state.routeStars = 0;
    state.lastStopStars = 0;
    state.routeProgress = 0.0;
    state.isStationSlowdown = false;
    state.boardingAnim = null;
    _playerStoppedAtCurrentStation = false;
    _legStartDistance = state.distance;

    final stationX = state.distance + initialStationDistance;
    state.tunnels.removeWhere(
      (t) => stationX >= t.startX - 180.0 && stationX <= t.endX + 180.0,
    );
    state.bridges.removeWhere(
      (b) => stationX >= b.startX - 180.0 && stationX <= b.endX + 180.0,
    );
    state.props.removeWhere((p) => (p.worldX - stationX).abs() < 190.0);

    state.nextStation = TrainStation(
      worldX: stationX,
      waitingAnimal: AnimalFriend.values[_nextAnimalIndex],
      roofColorArgb: _stationRoofColors[_nextStationRoofIndex],
    );
    _nextAnimalIndex = (_nextAnimalIndex + 1) % AnimalFriend.values.length;
    _nextStationRoofIndex =
        (_nextStationRoofIndex + 1) % _stationRoofColors.length;

    state.bannerText = 'ALL ABOARD!';
    state.bannerTimer = 2.0;
    _spawnConfettiBurst(0.50, 0.42, count: 24);
    _emit(TrainSoundCue.whistle);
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
    final railY = viewportHeight * railYFraction;

    // 1. Pop tapped unpopped balloons (generous hit radius for toddlers).
    for (final balloon in state.balloons) {
      if (balloon.popped) continue;
      final bx = worldToScreenX(balloon.worldX, state.distance, viewportWidth);
      final by =
          railY - balloon.heightAboveRail + math.sin(balloon.bobPhase) * 8.0;
      final dx = tapX - bx;
      final dy = tapY - by;
      if (dx * dx + dy * dy <= 54.0 * 54.0) {
        _popBalloon(balloon, screenXFrac: normX, screenYFrac: normY);
        return;
      }
    }

    // 2. Board waiting station animal on direct tap.
    final station = state.nextStation;
    if (station != null && !station.boarded && state.boardingAnim == null) {
      final sx = worldToScreenX(station.worldX, state.distance, viewportWidth);
      final animalY = railY - 46.0;
      if ((tapX - sx).abs() < 92.0 && (tapY - animalY).abs() < 92.0) {
        _startBoarding(station);
        _spawnConfettiBurst(normX, normY, count: 12);
        return;
      }
    }

    // 3. Wiggle interactive trackside props.
    for (final prop in state.props) {
      final px = worldToScreenX(prop.worldX, state.distance, viewportWidth);
      if ((tapX - px).abs() < 56.0 * prop.scale &&
          tapY >= railY - 145.0 * prop.scale &&
          tapY <= railY + 24.0) {
        prop.wiggleTimer = 0.9;
        _spawnConfettiBurst(normX, normY, count: 8);
        _emit(TrainSoundCue.starChime);
        return;
      }
    }

    // 4. Tapping the train itself triggers the whistle and a gentle hop!
    final centerX = viewportWidth * 0.50;
    if (tapX >= centerX - 245.0 &&
        tapX <= centerX + 145.0 &&
        tapY >= railY - 125.0 - state.engineHopOffset &&
        tapY <= railY + 18.0) {
      triggerWhistle();
      if (state.engineHopOffset < 18.0) {
        _engineHopVy = 360.0;
        _carHopDelay[0] = 0.08;
        _carHopDelay[1] = 0.16;
      }
    }
  }

  /// Advances the simulation by [rawDt] seconds (clamped to `<= 0.05s`).
  void step(double rawDt) {
    if (rawDt <= 0.0) return;
    final dt = rawDt.clamp(0.0, 0.05);
    state.elapsedTime += dt;

    _updateTimers(dt);
    _updateMotion(dt);
    _updateHops(dt);
    _updateSmoke(dt);
    _updateBalloons(dt);
    _updateProps(dt);
    _updateWorldSegments(dt);
    _updateStation();
    _updateBoarding(dt);
    _updateRouteProgress();
    _updatePopParticles(dt);
  }

  void _updateTimers(double dt) {
    if (state.whistleTimer > 0.0) {
      state.whistleTimer = math.max(0.0, state.whistleTimer - dt);
    }
    if (state.turboGlowTimer > 0.0) {
      state.turboGlowTimer = math.max(0.0, state.turboGlowTimer - dt);
    }
    if (state.biomeFlashTimer > 0.0) {
      state.biomeFlashTimer = math.max(0.0, state.biomeFlashTimer - dt);
    }
    if (state.bannerTimer > 0.0) {
      state.bannerTimer = math.max(0.0, state.bannerTimer - dt);
      if (state.bannerTimer == 0.0) {
        state.bannerText = null;
      }
    }
  }

  void _updateMotion(double dt) {
    final station = state.nextStation;
    final ahead = station != null
        ? station.worldX - state.distance
        : double.infinity;
    final approachingStation = station != null &&
        !station.boarded &&
        state.boardingAnim == null &&
        ahead <= stationSlowdownDistance &&
        ahead >= -40.0;
    state.isStationSlowdown = approachingStation &&
        (state.speedMode != TrainSpeedMode.stopped || state.speed > 4.0);

    double targetSpeed;
    switch (state.speedMode) {
      case TrainSpeedMode.stopped:
        targetSpeed = 0.0;
      case TrainSpeedMode.cruising:
        targetSpeed = cruiseSpeed;
      case TrainSpeedMode.turbo:
        targetSpeed = turboSpeed;
    }

    if (approachingStation) {
      if (ahead <= stationAutoStopDistance) {
        state.speedMode = TrainSpeedMode.stopped;
        targetSpeed = 0.0;
      } else if (state.speedMode != TrainSpeedMode.stopped) {
        final t = ((ahead - stationAutoStopDistance) /
                (stationSlowdownDistance - stationAutoStopDistance))
            .clamp(0.0, 1.0);
        final maxAllowedSpeed =
            stationApproachSpeed + (cruiseSpeed - stationApproachSpeed) * t;
        targetSpeed = math.min(targetSpeed, maxAllowedSpeed);
        if (state.speedMode == TrainSpeedMode.turbo &&
            ahead < stationSlowdownDistance * 0.72) {
          state.speedMode = TrainSpeedMode.cruising;
        }
      }
    }

    final brakeRate = (approachingStation && state.speed > targetSpeed)
        ? _stationBrakeRate
        : _brakeRate;

    if (state.speed < targetSpeed) {
      state.speed = math.min(targetSpeed, state.speed + _accelRate * dt);
    } else if (state.speed > targetSpeed) {
      state.speed = math.max(targetSpeed, state.speed - brakeRate * dt);
    }

    final deltaDist = state.speed * dt;
    state.distance += deltaDist;
    state.wheelAngle += deltaDist / _wheelRadius;
  }

  void _updateHops(double dt) {
    // Engine vertical hop.
    if (state.engineHopOffset > 0.0 || _engineHopVy > 0.0) {
      state.engineHopOffset += _engineHopVy * dt;
      _engineHopVy -= _hopGravity * dt;
      if (state.engineHopOffset <= 0.0) {
        state.engineHopOffset = 0.0;
        _engineHopVy = 0.0;
      }
    }

    // Domino delayed launch + vertical hop for Car 1 and Car 2.
    for (int i = 0; i < 2; i++) {
      if (_carHopDelay[i] >= 0.0) {
        _carHopDelay[i] -= dt;
        if (_carHopDelay[i] <= 0.0) {
          _carHopDelay[i] = -1.0;
          _carHopVy[i] = _hopImpulse;
        }
      }
      if (state.carHopOffsets[i] > 0.0 || _carHopVy[i] > 0.0) {
        state.carHopOffsets[i] += _carHopVy[i] * dt;
        _carHopVy[i] -= _hopGravity * dt;
        if (state.carHopOffsets[i] <= 0.0) {
          state.carHopOffsets[i] = 0.0;
          _carHopVy[i] = 0.0;
        }
      }
    }

    // Auto-pop overhead balloons while the engine hops high!
    if (state.engineHopOffset > 28.0) {
      for (final balloon in state.balloons) {
        if (balloon.popped) continue;
        final dx = (balloon.worldX - (state.distance + 60.0)).abs();
        if (dx < 95.0 &&
            balloon.heightAboveRail < state.engineHopOffset + 150.0) {
          final sx =
              (0.50 + (balloon.worldX - state.distance) / 960.0).clamp(0.08, 0.92);
          final sy =
              (railYFraction - balloon.heightAboveRail / 640.0).clamp(0.10, 0.65);
          _popBalloon(balloon, screenXFrac: sx, screenYFrac: sy);
        }
      }
    }
  }

  void _updateSmoke(double dt) {
    if (state.isMoving) {
      final isTurbo = state.isTurbo;
      final smokeInterval = isTurbo ? 0.11 : 0.19;
      _smokeSpawnAccum += dt;
      while (_smokeSpawnAccum >= smokeInterval) {
        _smokeSpawnAccum -= smokeInterval;
        _spawnSingleSmokePuff(forceRainbow: isTurbo);
      }

      final chugInterval = isTurbo ? 0.30 : 0.52;
      _chugAccum += dt;
      if (_chugAccum >= chugInterval) {
        _chugAccum -= chugInterval;
        _emit(TrainSoundCue.chug);
      }
    } else {
      _smokeSpawnAccum = 0.0;
      _chugAccum = 0.0;
    }

    for (final puff in state.smokePuffs) {
      puff.age += dt;
      puff.xOffset += puff.vx * dt;
      puff.yOffset += puff.vy * dt;
      puff.size += dt * 16.0;
    }
    state.smokePuffs.removeWhere((p) => p.isExpired);
  }

  void _updateBalloons(double dt) {
    for (final balloon in state.balloons) {
      balloon.bobPhase += dt * 2.4;
    }
    state.balloons.removeWhere(
      (b) => b.popped || b.worldX < state.distance - 900.0,
    );

    // Keep a couple of cheerful scenic balloons waiting ahead on long rides.
    int aheadCount = 0;
    double farthestX = state.distance;
    for (final balloon in state.balloons) {
      if (balloon.worldX >= state.distance - 40.0) {
        aheadCount++;
        if (balloon.worldX > farthestX) farthestX = balloon.worldX;
      }
    }
    if (aheadCount < 2) {
      final spawnBase = math.max(state.distance + 620.0, farthestX + 260.0);
      state.balloons.add(
        TrackBalloon(
          worldX: spawnBase,
          heightAboveRail: 125.0 + _rng.nextDouble() * 85.0,
          colorArgb: _rainbowColors[_rng.nextInt(_rainbowColors.length)],
          bobPhase: _rng.nextDouble() * math.pi * 2.0,
          isStar: _rng.nextDouble() < 0.35,
        ),
      );
    }
  }

  void _updateProps(double dt) {
    for (final prop in state.props) {
      if (prop.wiggleTimer > 0.0) {
        prop.wiggleTimer = math.max(0.0, prop.wiggleTimer - dt);
      }
    }
    state.props.removeWhere((p) => p.worldX < state.distance - 950.0);

    double farthestX = state.distance - 400.0;
    for (final prop in state.props) {
      if (prop.worldX > farthestX) farthestX = prop.worldX;
    }
    final targetAhead = state.distance + 2200.0;
    if (farthestX < targetAhead - 210.0) {
      state.props.addAll(
        _generatePropsInRange(
          biome: state.biome,
          fromX: farthestX + 190.0,
          toX: targetAhead,
          tunnels: state.tunnels,
          bridges: state.bridges,
          station: state.nextStation,
        ),
      );
    }
  }

  void _updateWorldSegments(double dt) {
    while (_featureBaseX < state.distance + 4400.0) {
      state.tunnels.add(
        TunnelSegment(
          startX: _featureBaseX + 480.0,
          endX: _featureBaseX + 860.0,
        ),
      );
      state.bridges.add(
        BridgeSegment(
          startX: _featureBaseX + 1320.0,
          endX: _featureBaseX + 1680.0,
        ),
      );
      state.tunnels.add(
        TunnelSegment(
          startX: _featureBaseX + 2120.0,
          endX: _featureBaseX + 2480.0,
        ),
      );
      state.bridges.add(
        BridgeSegment(
          startX: _featureBaseX + 2840.0,
          endX: _featureBaseX + 3140.0,
        ),
      );
      _featureBaseX += stationSpacing;
    }

    state.tunnels.removeWhere((t) => t.endX < state.distance - 950.0);
    state.bridges.removeWhere((b) => b.endX < state.distance - 950.0);

    state.inTunnel = state.tunnels.any(
      (t) => state.distance + 80.0 >= t.startX && state.distance - 80.0 <= t.endX,
    );

    final theme = TrainBiomeTheme.of(state.biome);
    final targetHeadlight = (state.inTunnel || theme.isNight) ? 1.0 : 0.0;
    final lerpT = (dt * 4.5).clamp(0.0, 1.0);
    state.headlightAmount += (targetHeadlight - state.headlightAmount) * lerpT;
    if ((targetHeadlight - state.headlightAmount).abs() < 0.005) {
      state.headlightAmount = targetHeadlight;
    }
  }

  void _updateStation() {
    if (state.routeCompleted) return;
    var station = state.nextStation;
    if (station == null) {
      station = TrainStation(
        worldX: state.distance + 3000.0,
        waitingAnimal: AnimalFriend.values[_nextAnimalIndex],
        roofColorArgb: _stationRoofColors[_nextStationRoofIndex],
      );
      _nextAnimalIndex = (_nextAnimalIndex + 1) % AnimalFriend.values.length;
      _nextStationRoofIndex =
          (_nextStationRoofIndex + 1) % _stationRoofColors.length;
      state.nextStation = station;
      return;
    }

    final distFromStation = (station.worldX - state.distance).abs();
    if (!station.bellRung && distFromStation < 260.0) {
      station.bellRung = true;
      _emit(TrainSoundCue.stationBell);
    }

    if (!station.boarded &&
        state.boardingAnim == null &&
        distFromStation < 140.0 &&
        state.speed < 48.0) {
      _startBoarding(station);
    }

    if (state.distance - station.worldX > 420.0) {
      final nextWorldX = math.max(
        station.worldX + stationSpacing,
        state.distance + 3000.0,
      );
      state.nextStation = TrainStation(
        worldX: nextWorldX,
        waitingAnimal: AnimalFriend.values[_nextAnimalIndex],
        roofColorArgb: _stationRoofColors[_nextStationRoofIndex],
      );
      _nextAnimalIndex = (_nextAnimalIndex + 1) % AnimalFriend.values.length;
      _nextStationRoofIndex =
          (_nextStationRoofIndex + 1) % _stationRoofColors.length;
    }
  }

  void _startBoarding(TrainStation station) {
    station.boarded = true;
    state.isStationSlowdown = false;
    state.boardingAnim = BoardingAnimalAnim(
      animal: station.waitingAnimal,
      startWorldX: station.worldX,
      progress: 0.0,
    );
  }

  void _updateBoarding(double dt) {
    final anim = state.boardingAnim;
    if (anim == null) return;

    anim.progress += dt / _boardingDuration;
    if (anim.progress >= 1.0) {
      state.passengers.add(anim.animal);
      if (state.passengers.length > _maxPassengers) {
        state.passengers.removeAt(0);
      }
      state.lastStopStars = _playerStoppedAtCurrentStation ? 3 : 2;
      state.routeStars += state.lastStopStars;
      state.stopsCompleted++;
      _playerStoppedAtCurrentStation = false;
      _legStartDistance = state.distance;
      if (state.stopsCompleted >= stopsPerRoute) {
        state.routeCompleted = true;
        state.routesCompleted++;
        state.routeProgress = 1.0;
        state.speedMode = TrainSpeedMode.stopped;
        state.speed = 0.0;
        state.bannerText = 'GRAND PARTY STATION! ★★★';
        state.bannerTimer = 3.5;
        _spawnConfettiBurst(0.50, 0.40, count: 42);
        _emit(TrainSoundCue.landingFanfare);
      } else {
        final starsText = state.lastStopStars == 3 ? '★★★' : '★★';
        state.bannerText =
            '${anim.animal.displayName.toUpperCase()} HOPPED ON! $starsText';
        state.bannerTimer = 2.6;
        _spawnConfettiBurst(0.46, 0.44, count: 24);
        _emit(TrainSoundCue.landingFanfare);
      }
      state.boardingAnim = null;
    }
  }

  void _updateRouteProgress() {
    if (state.routeCompleted) {
      state.routeProgress = 1.0;
      return;
    }
    final station = state.nextStation;
    final double legFrac;
    if (station == null) {
      legFrac = 0.0;
    } else if (station.boarded) {
      legFrac = state.boardingAnim != null ? 1.0 : 0.0;
    } else {
      final span = station.worldX - _legStartDistance;
      legFrac = span > 0.0
          ? ((state.distance - _legStartDistance) / span).clamp(0.0, 1.0)
          : 1.0;
    }
    state.routeProgress =
        ((state.stopsCompleted + legFrac) / stopsPerRoute).clamp(0.0, 1.0);
  }

  void _updatePopParticles(double dt) {
    for (final p in state.popParticles) {
      p.age += dt;
      p.screenXFrac += p.vx * dt;
      p.screenYFrac += p.vy * dt;
      p.vy += 0.55 * dt;
      p.rotation += p.spinSpeed * dt;
    }
    state.popParticles.removeWhere((p) => p.isExpired);
  }

  void _popBalloon(
    TrackBalloon balloon, {
    required double screenXFrac,
    required double screenYFrac,
  }) {
    balloon.popped = true;
    state.balloonsPopped++;
    _spawnConfettiBurst(screenXFrac, screenYFrac, count: 16);
    _emit(TrainSoundCue.starChime);
  }

  void _spawnSmokeBurst({required int count, required bool forceRainbow}) {
    for (int i = 0; i < count; i++) {
      _spawnSingleSmokePuff(forceRainbow: forceRainbow, burstSpread: true);
    }
  }

  void _spawnSingleSmokePuff({
    required bool forceRainbow,
    bool burstSpread = false,
  }) {
    final smokeIndex = state.trainDesign.smokeIndex;
    final option = TrainDesignCatalog.optionAt(TrainPartArea.smoke, smokeIndex);
    final int colorArgb;
    if (forceRainbow || smokeIndex == 1) {
      colorArgb = _rainbowColors[_rng.nextInt(_rainbowColors.length)];
    } else {
      final pick = _rng.nextInt(3);
      if (pick == 0) {
        colorArgb = option.primaryColorArgb;
      } else if (pick == 1) {
        colorArgb = option.secondaryColorArgb;
      } else {
        colorArgb = option.accentColorArgb;
      }
    }

    final spreadVx = burstSpread
        ? -25.0 - _rng.nextDouble() * 65.0
        : -38.0 - (state.speed * 0.25) - _rng.nextDouble() * 28.0;
    final spreadVy = burstSpread
        ? 62.0 + _rng.nextDouble() * 78.0
        : 48.0 + _rng.nextDouble() * 34.0;

    state.smokePuffs.add(
      SmokePuff(
        xOffset: _smokestackXOffset + (_rng.nextDouble() - 0.5) * 14.0,
        yOffset: _smokestackYOffset + state.engineHopOffset + _rng.nextDouble() * 6.0,
        vx: spreadVx,
        vy: spreadVy,
        size: 10.0 + _rng.nextDouble() * 9.0,
        age: 0.0,
        lifetime: 1.05 + _rng.nextDouble() * 0.55,
        smokeIndex: smokeIndex,
        colorArgb: colorArgb,
        seedAngle: _rng.nextDouble() * math.pi * 2.0,
      ),
    );
  }

  void _spawnConfettiBurst(
    double screenXFrac,
    double screenYFrac, {
    required int count,
  }) {
    for (int i = 0; i < count; i++) {
      final angle = _rng.nextDouble() * math.pi * 2.0;
      final mag = 0.08 + _rng.nextDouble() * 0.28;
      state.popParticles.add(
        TrainPopParticle(
          screenXFrac: screenXFrac,
          screenYFrac: screenYFrac,
          vx: math.cos(angle) * mag,
          vy: math.sin(angle) * mag - 0.16,
          size: 7.0 + _rng.nextDouble() * 8.0,
          rotation: _rng.nextDouble() * math.pi * 2.0,
          spinSpeed: (_rng.nextDouble() - 0.5) * 10.0,
          colorArgb: _rainbowColors[i % _rainbowColors.length],
          age: 0.0,
          lifetime: 0.75 + _rng.nextDouble() * 0.45,
          isStar: i.isEven,
        ),
      );
    }
  }

  List<TrackProp> _generatePropsInRange({
    required TrainBiome biome,
    required double fromX,
    required double toX,
    required List<TunnelSegment> tunnels,
    required List<BridgeSegment> bridges,
    required TrainStation? station,
  }) {
    final kinds = _propKindsForBiome(biome);
    final result = <TrackProp>[];
    double x = fromX;
    int idx = _rng.nextInt(kinds.length);

    while (x <= toX) {
      final blockedByTunnel = tunnels.any(
        (t) => x >= t.startX - 55.0 && x <= t.endX + 55.0,
      );
      final blockedByBridge = bridges.any(
        (b) => x >= b.startX - 55.0 && x <= b.endX + 55.0,
      );
      final blockedByStation =
          station != null && (x - station.worldX).abs() < 190.0;

      if (!blockedByTunnel && !blockedByBridge && !blockedByStation) {
        result.add(
          TrackProp(
            kind: kinds[idx % kinds.length],
            worldX: x,
            scale: 0.86 + _rng.nextDouble() * 0.30,
          ),
        );
        idx++;
      }

      x += 185.0 + _rng.nextDouble() * 85.0;
    }

    return result;
  }

  static List<TrackPropKind> _propKindsForBiome(TrainBiome biome) {
    switch (biome) {
      case TrainBiome.sunnyMeadow:
        return const <TrackPropKind>[
          TrackPropKind.tree,
          TrackPropKind.windmill,
          TrackPropKind.flowerPatch,
          TrackPropKind.tree,
          TrackPropKind.flowerPatch,
        ];
      case TrainBiome.beachBoardwalk:
        return const <TrackPropKind>[
          TrackPropKind.palm,
          TrackPropKind.lighthouse,
          TrackPropKind.palm,
          TrackPropKind.flowerPatch,
        ];
      case TrainBiome.snowyMountain:
        return const <TrackPropKind>[
          TrackPropKind.pine,
          TrackPropKind.snowman,
          TrackPropKind.pine,
          TrackPropKind.snowman,
        ];
      case TrainBiome.starryNight:
        return const <TrackPropKind>[
          TrackPropKind.lollipop,
          TrackPropKind.lamp,
          TrackPropKind.lollipop,
          TrackPropKind.lamp,
        ];
    }
  }
}
