import 'dart:math' as math;

import '../models/plane_design.dart';
import '../models/plane_world.dart';

/// Pure-Dart deterministic simulation engine for Sky Pilots.
///
/// Designed for a 4-year-old: joyful continuous flight, smooth altitude
/// steering, 360° aerobatic loops with generous magnet assist, supersonic
/// turbo boosts, glowing Golden Sky Hoops with zero-penalty combos, aimed
/// parachute gift deliveries to 5 storybook valley landmarks (with silly
/// giggling balloon misses), 4 magical sky moods, and tap-to-play clouds,
/// hot-air balloons, and airplane tricks.
class PlaneSimEngine {
  PlaneSimEngine({int? seed, PlaneDesign? initialDesign})
      : _rng = math.Random(seed) {
    if (initialDesign != null) {
      state.planeDesign = initialDesign;
    }
    _populateInitialWorld();
  }

  /// Horizontal screen fraction where the airplane cruises (matches `SkySceneryPainter`).
  static const double planeScreenXFraction = 0.32;

  /// Vertical screen fraction for the valley ground line (matches `SkySceneryPainter`).
  static const double groundYFraction = 0.78;

  static const double minAltitudeFrac = 0.18;
  static const double maxAltitudeFrac = 0.66;
  static const double cruiseSpeed = 165.0;
  static const double turboSpeed = 295.0;

  /// Forward lead window where dropping a parachute parcel lands on a house below.
  static const double dropAimLeadMin = 40.0;
  static const double dropAimLeadMax = 240.0;

  static const double _loopDuration = 0.90;
  static const double _turboDuration = 2.6;
  static const double _moodFlashDuration = 0.55;
  static const double _accelRate = 360.0;
  static const double _decelRate = 210.0;
  static const double _referenceViewportWidth = 960.0;
  static const int _maxTrailParticles = 120;
  static const int _minBalloons = 3;

  static const List<int> _rainbowColors = <int>[
    0xFFFF5E7E,
    0xFFFFB347,
    0xFFFFE156,
    0xFF6BE585,
    0xFF4ADEDE,
    0xFF56CCF2,
    0xFFB388FF,
    0xFFFF85C0,
  ];

  static const List<int> _parcelColors = <int>[
    0xFFFF5E7E,
    0xFF39B5FF,
    0xFF4CD168,
    0xFFFFB72B,
    0xFFA46CFF,
  ];

  static const List<(int, int)> _balloonPalettes = <(int, int)>[
    (0xFFFF5964, 0xFFFFE74C),
    (0xFF35A7FF, 0xFFFFFFFF),
    (0xFFFF7CE5, 0xFF7AE8FF),
    (0xFF4CD168, 0xFFFFE156),
    (0xFFFF9F1C, 0xFFFFF3D6),
    (0xFF8C62FF, 0xFFFF9DE2),
  ];

  final math.Random _rng;
  final PlaneState state = PlaneState();

  int _nextEntityId = 1;
  double _trailSpawnAccum = 0.0;
  int _parcelColorCursor = 0;

  /// Converts a world X coordinate into screen X so `distance` equals the plane's world X.
  static double worldToScreenX(double worldX, double distance, double width) {
    return (worldX - distance) + width * planeScreenXFraction;
  }

  /// Vertical bob offset in pixels for a hot-air balloon (matches `SkySceneryPainter`).
  static double balloonBobOffset(double bobPhase) => math.sin(bobPhase) * 9.0;

  /// Horizontal sway offset in pixels for a parachute/balloon parcel (matches `SkySceneryPainter`).
  static double parcelSwayOffset(double swayPhase) => math.sin(swayPhase) * 10.0;

  void _populateInitialWorld() {
    state.speed = cruiseSpeed;
    state.altitudeFrac = 0.40;
    state.targetAltitudeFrac = 0.40;
    state.pitchAngle = 0.0;
    state.missionTargets = _pickMissionTargets();
    state.missionFound = <bool>[false, false, false];
    state.flightCompleted = false;

    // 6 drifting fluffy clouds spread across the sky.
    const cloudXs = <double>[-110.0, 150.0, 430.0, 710.0, 1010.0, 1320.0];
    const cloudAlts = <double>[0.18, 0.34, 0.22, 0.48, 0.26, 0.40];
    const cloudScales = <double>[0.92, 1.10, 0.84, 1.04, 1.16, 0.88];
    for (int i = 0; i < cloudXs.length; i++) {
      state.clouds.add(
        SkyCloud(
          worldX: cloudXs[i],
          altitudeFrac: cloudAlts[i],
          scale: cloudScales[i],
        ),
      );
    }

    // 3 cheerful floating hot-air balloons.
    const balloonXs = <double>[230.0, 580.0, 940.0];
    const balloonAlts = <double>[0.24, 0.46, 0.30];
    for (int i = 0; i < balloonXs.length; i++) {
      final palette = _balloonPalettes[i % _balloonPalettes.length];
      state.balloons.add(
        SkyBalloon(
          id: _nextEntityId++,
          worldX: balloonXs[i],
          altitudeFrac: balloonAlts[i],
          primaryColorArgb: palette.$1,
          stripeColorArgb: palette.$2,
          bobPhase: i * 1.9,
        ),
      );
    }

    // 4 glowing Golden Sky Hoops at varied altitudes (0.22..0.60).
    const hoopXs = <double>[320.0, 640.0, 960.0, 1280.0];
    const hoopAlts = <double>[0.36, 0.24, 0.56, 0.42];
    for (int i = 0; i < hoopXs.length; i++) {
      state.hoops.add(
        SkyHoop(
          id: _nextEntityId++,
          worldX: hoopXs[i],
          altitudeFrac: hoopAlts[i],
          colorArgb: 0xFFFFD54F,
          phase: i * 1.4,
        ),
      );
    }

    // 4 delivery target houses ahead, guaranteeing all 3 missionTargets appear early!
    _spawnInitialHousesAhead(startOffset: 280.0);
    _updateDropAlignment();
  }

  void _spawnInitialHousesAhead({required double startOffset}) {
    final kinds = <DropTargetKind>[
      ...state.missionTargets,
      _pickExtraHouseKind(excluding: state.missionTargets),
    ];
    for (int i = 0; i < kinds.length; i++) {
      state.houses.add(
        DropTargetHouse(
          id: _nextEntityId++,
          kind: kinds[i],
          worldX: state.distance + startOffset + i * 330.0,
        ),
      );
    }
  }

  DropTargetKind _pickExtraHouseKind({required List<DropTargetKind> excluding}) {
    for (final kind in DropTargetKind.values) {
      if (!excluding.contains(kind)) {
        return kind;
      }
    }
    return DropTargetKind.values[_rng.nextInt(DropTargetKind.values.length)];
  }

  /// Returns a copy of pending sound cues and clears the queue.
  List<PlaneSoundCue> takeSoundCues() {
    if (state.pendingSoundCues.isEmpty) return const <PlaneSoundCue>[];
    final cues = List<PlaneSoundCue>.from(state.pendingSoundCues);
    state.pendingSoundCues.clear();
    return cues;
  }

  void _emit(PlaneSoundCue cue) {
    state.pendingSoundCues.add(cue);
  }

  /// Sets the smooth altitude target clamped to `[minAltitudeFrac, maxAltitudeFrac]`.
  void setAltitudeTarget(double normY) {
    state.targetAltitudeFrac = normY.clamp(minAltitudeFrac, maxAltitudeFrac);
  }

  /// Nudges the airplane higher in the sky and emits a whoosh cue.
  void climbUp() {
    state.targetAltitudeFrac =
        (state.targetAltitudeFrac - 0.12).clamp(minAltitudeFrac, maxAltitudeFrac);
    _emit(PlaneSoundCue.whoosh);
  }

  /// Nudges the airplane lower toward the valley and emits a whoosh cue.
  void diveDown() {
    state.targetAltitudeFrac =
        (state.targetAltitudeFrac + 0.12).clamp(minAltitudeFrac, maxAltitudeFrac);
    _emit(PlaneSoundCue.whoosh);
  }

  /// Starts a joyful 360° aerobatic loop with sparkle ring and magnet assist!
  void triggerLoop() {
    state.isLooping = true;
    state.loopProgress = 0.0;
    state.honkTimer = 0.55;
    _emit(PlaneSoundCue.loop);

    // Ring of trail and sparkle particles celebrating the loop.
    for (int i = 0; i < 12; i++) {
      final angle = i * (math.pi * 2.0 / 12.0);
      state.popParticles.add(
        PlanePopParticle(
          normX: planeScreenXFraction + math.cos(angle) * 0.04,
          normY: state.altitudeFrac + math.sin(angle) * 0.06,
          vx: math.cos(angle) * 0.16,
          vy: math.sin(angle) * 0.16 - 0.04,
          maxAge: 0.70 + _rng.nextDouble() * 0.30,
          size: 7.0 + _rng.nextDouble() * 5.0,
          colorArgb: _rainbowColors[i % _rainbowColors.length],
          isStar: i.isEven,
        ),
      );
      _spawnTrailParticle(
        offsetX: math.cos(angle) * 28.0,
        offsetYFrac: math.sin(angle) * 0.035,
      );
    }

    // Generous magnet-assist: pop nearby balloons & clear nearby hoops within 160px!
    for (final balloon in state.balloons) {
      if (balloon.popped) continue;
      if ((balloon.worldX - state.distance).abs() <= 160.0) {
        balloon.popped = true;
        state.flightStars++;
        final bx = _worldXToNormX(balloon.worldX);
        _spawnConfettiBurst(bx, balloon.altitudeFrac, count: 14);
        _emit(PlaneSoundCue.starChime);
      }
    }

    for (final hoop in state.hoops) {
      if (hoop.cleared) continue;
      if ((hoop.worldX - state.distance).abs() <= 160.0) {
        _clearHoop(hoop);
      }
    }
  }

  /// Fires supersonic turbo boost with a burst of custom sky trail particles.
  void triggerTurbo() {
    state.turboTimer = _turboDuration;
    for (int i = 0; i < 10; i++) {
      _spawnTrailParticle(
        offsetX: -32.0 - i * 8.0,
        offsetYFrac: (_rng.nextDouble() - 0.5) * 0.04,
        speedBoost: 1.5,
      );
    }
    state.bannerText = 'SUPERSONIC TURBO!';
    state.bannerTimer = 1.8;
    _emit(PlaneSoundCue.whoosh);
  }

  /// Drops a colorful parachute gift parcel right beneath the airplane.
  void triggerAirDrop() {
    final colorArgb = _parcelColors[_parcelColorCursor % _parcelColors.length];
    _parcelColorCursor++;

    state.parcels.add(
      ParachuteParcel(
        id: _nextEntityId++,
        worldX: state.distance + 18.0,
        screenYFrac: state.altitudeFrac + 0.04,
        vx: state.speed * 0.42,
        vy: 0.24,
        colorArgb: colorArgb,
        swayPhase: _rng.nextDouble() * math.pi * 2.0,
      ),
    );
    _emit(PlaneSoundCue.dropParcel);
  }

  /// Cycles through Sunny Skies -> Sunset Clouds -> Rainbow Skies -> Starry Aurora.
  void cycleSkyMood() {
    const moods = SkyMood.values;
    state.mood = moods[(state.mood.index + 1) % moods.length];
    final theme = SkyMoodTheme.of(state.mood);

    state.moodFlashTimer = _moodFlashDuration;
    state.bannerText = theme.name.toUpperCase();
    state.bannerTimer = 2.2;
    _emit(PlaneSoundCue.colorMagic);
  }

  /// Applies a customized [PlaneDesign] with a joyful sparkle burst.
  void setPlaneDesign(PlaneDesign design) {
    state.planeDesign = design;
    _spawnConfettiBurst(planeScreenXFraction, state.altitudeFrac, count: 20);
    state.bannerText = 'NEW PLANE READY!';
    state.bannerTimer = 2.2;
    _emit(PlaneSoundCue.colorMagic);
  }

  /// Starts a fresh 3-delivery sky adventure while preserving `planeDesign` & `mood`.
  void startNewFlight() {
    state.missionTargets = _pickMissionTargets(previous: state.missionTargets);
    state.missionFound = <bool>[false, false, false];
    state.flightCompleted = false;
    state.deliveriesCount = 0;
    state.ringsCleared = 0;
    state.ringCombo = 0;
    state.flightStars = 0;

    state.houses.clear();
    _spawnInitialHousesAhead(startOffset: 260.0);
    _updateDropAlignment();

    _spawnConfettiBurst(planeScreenXFraction, state.altitudeFrac, count: 24);
    state.bannerText = 'NEW SKY ADVENTURE!';
    state.bannerTimer = 2.2;
    _emit(PlaneSoundCue.colorMagic);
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

    // 1a. Tap unpopped hot-air balloon (generous 46px radius).
    for (final balloon in state.balloons) {
      if (balloon.popped) continue;
      final bx = worldToScreenX(balloon.worldX, state.distance, viewportWidth);
      final by = balloon.altitudeFrac * viewportHeight +
          balloonBobOffset(balloon.bobPhase);
      if (_withinRadius(tapX, tapY, bx, by, 46.0)) {
        balloon.popped = true;
        state.flightStars++;
        _spawnConfettiBurst(normX, normY, count: 16);
        _emit(PlaneSoundCue.starChime);
        return;
      }
    }

    // 1b. Tap silly giggling floating parcel-balloon (generous 46px radius).
    for (final parcel in state.parcels) {
      if (parcel.popped || !parcel.turnedIntoBalloon) continue;
      final px = worldToScreenX(parcel.worldX, state.distance, viewportWidth) +
          parcelSwayOffset(parcel.swayPhase);
      final py = parcel.screenYFrac * viewportHeight;
      if (_withinRadius(tapX, tapY, px, py, 46.0)) {
        parcel.popped = true;
        state.flightStars++;
        _spawnConfettiBurst(normX, normY, count: 16);
        _emit(PlaneSoundCue.starChime);
        return;
      }
    }

    // 2. Tap fluffy cloud to puff it into sparkles (54px radius).
    for (final cloud in state.clouds) {
      final cx = worldToScreenX(cloud.worldX, state.distance, viewportWidth);
      final cy = cloud.altitudeFrac * viewportHeight;
      if (_withinRadius(tapX, tapY, cx, cy, 54.0)) {
        cloud.puffTimer = 0.8;
        _spawnConfettiBurst(normX, normY, count: 12);
        _emit(PlaneSoundCue.boing);
        return;
      }
    }

    // 3. Tap the airplane itself for a happy toot & sparkle wiggle (62px radius).
    final planeX = planeScreenXFraction * viewportWidth;
    final planeY = state.altitudeFrac * viewportHeight;
    if (_withinRadius(tapX, tapY, planeX, planeY, 62.0)) {
      state.honkTimer = 0.7;
      _spawnConfettiBurst(normX, normY, count: 14);
      _emit(PlaneSoundCue.loop);
      return;
    }

    // 4. Anywhere else smoothly steers airplane altitude toward normY!
    setAltitudeTarget(normY);
    _spawnConfettiBurst(normX, normY, count: 6);
  }

  /// Advances the sky world simulation by [rawDt] seconds (clamped `0.0..0.05`).
  void step(double rawDt) {
    if (rawDt <= 0.0) return;
    final dt = rawDt.clamp(0.0, 0.05);
    state.elapsedTime += dt;

    _updateTimersAndMood(dt);
    _updateMotionAndLoop(dt);
    _updateTrailParticles(dt);
    _updateHoops(dt);
    _updateParcels(dt);
    _updateHouses(dt);
    _updateDropAlignment();
    _updateClouds(dt);
    _updateBalloons(dt);
    _updatePopParticles(dt);
  }

  void _updateTimersAndMood(double dt) {
    if (state.turboTimer > 0.0) {
      state.turboTimer = math.max(0.0, state.turboTimer - dt);
    }
    if (state.honkTimer > 0.0) {
      state.honkTimer = math.max(0.0, state.honkTimer - dt);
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

    final targetHeadlight = state.mood == SkyMood.starryAurora ? 1.0 : 0.0;
    final lerpT = (dt * 3.8).clamp(0.0, 1.0);
    state.headlightAmount += (targetHeadlight - state.headlightAmount) * lerpT;
    if ((targetHeadlight - state.headlightAmount).abs() < 0.005) {
      state.headlightAmount = targetHeadlight;
    }
  }

  void _updateMotionAndLoop(double dt) {
    final targetSpeed = state.isTurbo ? turboSpeed : cruiseSpeed;
    if (state.speed < targetSpeed) {
      state.speed = math.min(targetSpeed, state.speed + _accelRate * dt);
    } else if (state.speed > targetSpeed) {
      state.speed = math.max(targetSpeed, state.speed - _decelRate * dt);
    }

    state.distance += state.speed * dt;
    state.propellerAngle += dt * (state.isTurbo ? 34.0 : 22.0);

    final clampedTarget =
        state.targetAltitudeFrac.clamp(minAltitudeFrac, maxAltitudeFrac);
    state.targetAltitudeFrac = clampedTarget;

    final altLerp = (dt * 5.2).clamp(0.0, 1.0);
    state.altitudeFrac += (clampedTarget - state.altitudeFrac) * altLerp;
    state.altitudeFrac =
        state.altitudeFrac.clamp(minAltitudeFrac, maxAltitudeFrac);

    if (state.isLooping) {
      state.loopProgress += dt / _loopDuration;
      if (state.loopProgress >= 1.0) {
        state.isLooping = false;
        state.loopProgress = 0.0;
      }
    }

    final basePitch =
        ((state.targetAltitudeFrac - state.altitudeFrac) * 1.4).clamp(-0.42, 0.42);
    state.pitchAngle = state.isLooping
        ? basePitch + state.loopProgress * 2.0 * math.pi
        : basePitch;
  }

  void _updateTrailParticles(double dt) {
    final double interval;
    if (state.isTurbo) {
      interval = 0.032;
    } else if (state.isLooping) {
      interval = 0.04;
    } else {
      interval = 0.075;
    }

    _trailSpawnAccum += dt;
    while (_trailSpawnAccum >= interval) {
      _trailSpawnAccum -= interval;
      _spawnTrailParticle();
    }

    for (final p in state.trailParticles) {
      p.age += dt;
      p.worldX += p.vx * dt;
      p.screenYFrac += p.vy * dt;
    }
    state.trailParticles.removeWhere((p) => p.age >= p.maxAge);
    if (state.trailParticles.length > _maxTrailParticles) {
      state.trailParticles.removeRange(
        0,
        state.trailParticles.length - _maxTrailParticles,
      );
    }
  }

  void _spawnTrailParticle({
    double offsetX = -46.0,
    double offsetYFrac = 0.0,
    double speedBoost = 1.0,
  }) {
    final trailIndex = state.planeDesign.trailIndex;
    final option = PlaneDesignCatalog.optionAt(PlanePartArea.trail, trailIndex);
    final int colorArgb;
    if (trailIndex == 1 || trailIndex == 9) {
      colorArgb = _rainbowColors[_rng.nextInt(_rainbowColors.length)];
    } else {
      colorArgb =
          _rng.nextBool() ? option.primaryColorArgb : option.accentColorArgb;
    }

    state.trailParticles.add(
      SkyTrailParticle(
        worldX: state.distance + offsetX + (_rng.nextDouble() - 0.5) * 10.0,
        screenYFrac: state.altitudeFrac +
            offsetYFrac +
            (_rng.nextDouble() - 0.5) * 0.014,
        vx: -(18.0 + _rng.nextDouble() * 30.0) * speedBoost,
        vy: (_rng.nextDouble() - 0.5) * 0.045,
        maxAge: 0.85 + _rng.nextDouble() * 0.50,
        size: 6.0 + _rng.nextDouble() * 7.5,
        seedAngle: _rng.nextDouble() * math.pi * 2.0,
        trailIndex: trailIndex,
        colorArgb: colorArgb,
      ),
    );
  }

  void _updateHoops(double dt) {
    double farthestX = state.distance + 400.0;
    for (final hoop in state.hoops) {
      hoop.phase += dt * 3.0;
      if (hoop.worldX > farthestX) farthestX = hoop.worldX;
    }

    final altTolerance = state.isLooping ? 0.15 : 0.095;
    for (final hoop in state.hoops) {
      if (!hoop.cleared &&
          (hoop.worldX - state.distance).abs() < 46.0 &&
          (hoop.altitudeFrac - state.altitudeFrac).abs() < altTolerance) {
        _clearHoop(hoop);
      }

      if (hoop.worldX < state.distance - 140.0) {
        if (!hoop.cleared) {
          state.ringCombo = 0;
        }
        hoop.id = _nextEntityId++;
        hoop.worldX = farthestX + 280.0 + _rng.nextDouble() * 140.0;
        hoop.altitudeFrac = 0.22 + _rng.nextDouble() * 0.38;
        hoop.cleared = false;
        hoop.phase = _rng.nextDouble() * math.pi * 2.0;
        farthestX = hoop.worldX;
      }
    }
  }

  void _clearHoop(SkyHoop hoop) {
    hoop.cleared = true;
    state.ringsCleared++;
    state.ringCombo++;
    state.flightStars += state.ringCombo >= 3 ? 2 : 1;

    _spawnGoldenSparkles(planeScreenXFraction, hoop.altitudeFrac, count: 16);
    state.bannerText = state.ringCombo >= 2
        ? 'SKY RING x${state.ringCombo}!'
        : 'GOLDEN RING! ★';
    state.bannerTimer = 2.0;
    _emit(PlaneSoundCue.ringChime);
  }

  void _updateParcels(double dt) {
    for (final parcel in state.parcels) {
      if (parcel.popped) continue;

      if (!parcel.turnedIntoBalloon) {
        parcel.worldX += parcel.vx * dt;
        parcel.screenYFrac += parcel.vy * dt;
        parcel.swayPhase += dt * 4.2;

        if (parcel.screenYFrac >= groundYFraction - 0.04) {
          DropTargetHouse? hitHouse;
          double bestDist = double.infinity;
          for (final house in state.houses) {
            if (house.delivered) continue;
            final dist = (house.worldX - parcel.worldX).abs();
            if (dist <= 95.0 && dist < bestDist) {
              bestDist = dist;
              hitHouse = house;
            }
          }

          if (hitHouse != null) {
            parcel.popped = true;
            hitHouse.delivered = true;
            hitHouse.bounceTimer = 1.1;
            state.deliveriesCount++;
            state.flightStars += 3;

            final houseNormX = _worldXToNormX(hitHouse.worldX);
            _spawnConfettiBurst(houseNormX, groundYFraction - 0.06, count: 20);
            state.bannerText =
                'DELIVERED TO ${hitHouse.kind.displayName}! ★★★';
            state.bannerTimer = 2.4;
            _emit(PlaneSoundCue.starChime);
            _emit(PlaneSoundCue.landingFanfare);

            _recordMissionDelivery(hitHouse.kind);
          } else {
            parcel.turnedIntoBalloon = true;
            parcel.vy = -0.18;
            parcel.vx *= 0.25;
            state.sillyBalloonsCount++;
            state.bannerText = 'BOING! SILLY BALLOON!';
            state.bannerTimer = 2.0;
            _emit(PlaneSoundCue.boing);
          }
        }
      } else {
        parcel.worldX += parcel.vx * dt;
        parcel.screenYFrac += parcel.vy * dt;
        parcel.swayPhase += dt * 3.8;
      }
    }

    state.parcels.removeWhere(
      (p) => p.popped || (p.turnedIntoBalloon && p.screenYFrac < -0.10),
    );
  }

  void _recordMissionDelivery(DropTargetKind kind) {
    if (state.flightCompleted) return;
    for (int i = 0;
        i < state.missionTargets.length && i < state.missionFound.length;
        i++) {
      if (!state.missionFound[i] && state.missionTargets[i] == kind) {
        state.missionFound[i] = true;
        break;
      }
    }

    if (state.missionTargets.isNotEmpty &&
        state.missionTargets.length == state.missionFound.length &&
        state.missionFound.every((f) => f)) {
      state.flightCompleted = true;
      state.flightsCompletedCount++;
      state.flightStars += 3;
      state.bannerText = 'AIRSHOW HERO! ★★★';
      state.bannerTimer = 3.5;

      // Big festive airshow firework & confetti bursts!
      _spawnConfettiBurst(0.28, 0.26, count: 20);
      _spawnConfettiBurst(0.52, 0.22, count: 24);
      _spawnConfettiBurst(0.76, 0.28, count: 20);
      _emit(PlaneSoundCue.fireworkPop);
      _emit(PlaneSoundCue.landingFanfare);
    }
  }

  void _updateHouses(double dt) {
    double farthestX = state.distance + 440.0;
    for (final house in state.houses) {
      if (house.bounceTimer > 0.0) {
        house.bounceTimer = math.max(0.0, house.bounceTimer - dt);
      }
      if (house.worldX > farthestX) farthestX = house.worldX;
    }

    for (final house in state.houses) {
      if (house.worldX < state.distance - 520.0) {
        house.id = _nextEntityId++;
        house.worldX = farthestX + 310.0 + _rng.nextDouble() * 130.0;
        house.kind = _pickNextHouseKind();
        house.delivered = false;
        house.bounceTimer = 0.0;
        farthestX = house.worldX;
      }
    }
  }

  void _updateDropAlignment() {
    state.dropAlignedBelow = state.houses.any((house) {
      if (house.delivered) return false;
      final dx = house.worldX - state.distance;
      return dx >= dropAimLeadMin && dx <= dropAimLeadMax;
    });
  }

  void _updateClouds(double dt) {
    double farthestX = state.distance + 520.0;
    for (final cloud in state.clouds) {
      if (cloud.puffTimer > 0.0) {
        cloud.puffTimer = math.max(0.0, cloud.puffTimer - dt);
      }
      // Gently puff a cloud when the plane flies right through it!
      if (cloud.puffTimer == 0.0 &&
          (cloud.worldX - state.distance).abs() < 38.0 &&
          (cloud.altitudeFrac - state.altitudeFrac).abs() < 0.065) {
        cloud.puffTimer = 0.75;
        _spawnConfettiBurst(planeScreenXFraction, cloud.altitudeFrac, count: 6);
      }
      if (cloud.worldX > farthestX) farthestX = cloud.worldX;
    }

    for (final cloud in state.clouds) {
      if (cloud.worldX < state.distance - 540.0) {
        cloud.worldX = farthestX + 240.0 + _rng.nextDouble() * 140.0;
        cloud.altitudeFrac = 0.14 + _rng.nextDouble() * 0.40;
        cloud.scale = 0.80 + _rng.nextDouble() * 0.42;
        cloud.puffTimer = 0.0;
        farthestX = cloud.worldX;
      }
    }
  }

  void _updateBalloons(double dt) {
    state.balloons.removeWhere((b) => b.popped);

    double farthestX = state.distance + 420.0;
    for (final balloon in state.balloons) {
      balloon.bobPhase += dt * 2.4;
      if (balloon.worldX > farthestX) farthestX = balloon.worldX;
    }

    for (final balloon in state.balloons) {
      if (balloon.worldX < state.distance - 460.0) {
        final palette =
            _balloonPalettes[_rng.nextInt(_balloonPalettes.length)];
        balloon.id = _nextEntityId++;
        balloon.worldX = farthestX + 300.0 + _rng.nextDouble() * 180.0;
        balloon.altitudeFrac = 0.20 + _rng.nextDouble() * 0.34;
        balloon.primaryColorArgb = palette.$1;
        balloon.stripeColorArgb = palette.$2;
        balloon.bobPhase = _rng.nextDouble() * math.pi * 2.0;
        balloon.popped = false;
        farthestX = balloon.worldX;
      }
    }

    while (state.balloons.length < _minBalloons) {
      final palette = _balloonPalettes[_rng.nextInt(_balloonPalettes.length)];
      farthestX += 300.0 + _rng.nextDouble() * 160.0;
      state.balloons.add(
        SkyBalloon(
          id: _nextEntityId++,
          worldX: farthestX,
          altitudeFrac: 0.20 + _rng.nextDouble() * 0.34,
          primaryColorArgb: palette.$1,
          stripeColorArgb: palette.$2,
          bobPhase: _rng.nextDouble() * math.pi * 2.0,
        ),
      );
    }
  }

  void _updatePopParticles(double dt) {
    for (final p in state.popParticles) {
      p.age += dt;
      p.normX += p.vx * dt;
      p.normY += p.vy * dt;
      p.vy += 0.42 * dt;
    }
    state.popParticles.removeWhere((p) => p.age >= p.maxAge);
  }

  List<DropTargetKind> _pickMissionTargets({List<DropTargetKind>? previous}) {
    final pool = List<DropTargetKind>.from(DropTargetKind.values);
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

  List<DropTargetKind> _unfoundMissionKinds() {
    final needed = <DropTargetKind>[];
    for (int i = 0;
        i < state.missionTargets.length && i < state.missionFound.length;
        i++) {
      if (!state.missionFound[i]) {
        needed.add(state.missionTargets[i]);
      }
    }
    return needed;
  }

  DropTargetKind _pickNextHouseKind() {
    final unfound = _unfoundMissionKinds();
    if (unfound.isNotEmpty && _rng.nextDouble() < 0.75) {
      return unfound[_rng.nextInt(unfound.length)];
    }
    return DropTargetKind.values[_rng.nextInt(DropTargetKind.values.length)];
  }

  void _spawnConfettiBurst(double normX, double normY, {required int count}) {
    for (int i = 0; i < count; i++) {
      final angle = _rng.nextDouble() * math.pi * 2.0;
      final mag = 0.06 + _rng.nextDouble() * 0.24;
      state.popParticles.add(
        PlanePopParticle(
          normX: normX,
          normY: normY,
          vx: math.cos(angle) * mag,
          vy: math.sin(angle) * mag - 0.10,
          maxAge: 0.65 + _rng.nextDouble() * 0.45,
          size: 6.5 + _rng.nextDouble() * 7.0,
          colorArgb: _rainbowColors[i % _rainbowColors.length],
          isStar: i.isEven,
        ),
      );
    }
  }

  void _spawnGoldenSparkles(double normX, double normY, {required int count}) {
    const goldPalette = <int>[
      0xFFFFE55C,
      0xFFFFC107,
      0xFFFFFFFF,
      0xFFFF9E2C,
    ];
    for (int i = 0; i < count; i++) {
      final angle = _rng.nextDouble() * math.pi * 2.0;
      final mag = 0.06 + _rng.nextDouble() * 0.22;
      state.popParticles.add(
        PlanePopParticle(
          normX: normX,
          normY: normY,
          vx: math.cos(angle) * mag,
          vy: math.sin(angle) * mag - 0.08,
          maxAge: 0.55 + _rng.nextDouble() * 0.40,
          size: 7.0 + _rng.nextDouble() * 6.5,
          colorArgb: goldPalette[i % goldPalette.length],
          isStar: true,
        ),
      );
    }
  }

  double _worldXToNormX(double worldX) {
    return (planeScreenXFraction +
            (worldX - state.distance) / _referenceViewportWidth)
        .clamp(0.06, 0.94);
  }

  static bool _withinRadius(
    double x1,
    double y1,
    double x2,
    double y2,
    double radius,
  ) {
    final dx = x1 - x2;
    final dy = y1 - y2;
    return dx * dx + dy * dy <= radius * radius;
  }
}
