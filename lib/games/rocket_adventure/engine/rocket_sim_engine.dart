import 'dart:math' as math;

import '../models/planet_world.dart';
import '../models/rocket_design.dart';
import '../models/rocket_phase.dart';
import '../models/rocket_state.dart';
import '../models/world_objects.dart';

/// Pure-Dart deterministic simulation engine for Rocket Adventure.
///
/// Designed for a 4-year-old: zero failure states, generous star collection,
/// automatic helper parachute near ground, joyful reactions to every button,
/// and interplanetary rainbow warp travel across Earth, Moon, Mars, and Saturn.
class RocketSimEngine {
  RocketSimEngine({
    int? seed,
    RocketDesign? initialDesign,
    Set<PlanetId>? initialVisitedPlanets,
  }) : _rng = math.Random(seed) {
    state = _createInitialState(
      initialDesign: initialDesign,
      initialVisitedPlanets: initialVisitedPlanets,
    );
  }

  static const double maxAltitude = 960.0;
  static const double spaceFloatThreshold = 840.0;
  static const double spaceFloatDuration = 14.0;
  static const double warpDuration = 2.4;
  static const double autoParachuteAltitude = 120.0;
  static const double bullseyeMinAltitude = 210.0;
  static const double bullseyeMaxAltitude = 420.0;
  static const double spinDuration = 0.85;
  static const double danceDuration = 3.2;
  static const double minX = -0.75;
  static const double maxX = 0.75;

  /// True when the descending rocket is inside the emerald parachute bullseye.
  bool isInParachuteBullseye() =>
      state.phase == RocketPhase.descending &&
      state.altitude >= bullseyeMinAltitude &&
      state.altitude <= bullseyeMaxAltitude;

  static const List<int> _rainbowColors = <int>[
    0xFFFF6B6B,
    0xFFFFB347,
    0xFFFFE156,
    0xFF6BE585,
    0xFF56CCF2,
    0xFFB388FF,
    0xFFFF85C0,
  ];

  final math.Random _rng;
  late RocketState state;
  double _flameSpawnAccum = 0.0;
  double _smokeSpawnAccum = 0.0;
  double _danceNoteAccum = 0.0;
  double _shootingStarCooldown = 2.8;
  bool _spaceChimePlayed = false;

  RocketState _createInitialState({
    RocketDesign? initialDesign,
    Set<PlanetId>? initialVisitedPlanets,
  }) {
    final starfield = List<StarfieldDot>.generate(95, (i) {
      const palette = <int>[
        0xFFFFFFFF,
        0xFFFFF6C8,
        0xFFD6EEFF,
        0xFFFFDDE8,
      ];
      return StarfieldDot(
        xFraction: _rng.nextDouble(),
        yFraction: _rng.nextDouble() * 0.85,
        radius: 1.0 + _rng.nextDouble() * 2.6,
        phase: _rng.nextDouble() * math.pi * 2,
        colorArgb: palette[i % palette.length],
      );
    });

    final ufo = UfoItem(
      x: -0.58,
      altitude: 892.0,
      speed: 0.14,
      bobPhase: 0.0,
    );

    final s = RocketState(
      clouds: _buildClouds(),
      birds: _buildBirds(),
      balloons: _buildBalloons(),
      satellites: _buildSatellites(),
      ufo: ufo,
      collectibleStars: _buildCollectibleStars(),
      starfield: starfield,
    );
    if (initialDesign != null) {
      s.rocketDesign = initialDesign;
    }
    if (initialVisitedPlanets != null) {
      s.visitedPlanets.addAll(initialVisitedPlanets);
    }
    if (s.visitedPlanets.contains(PlanetId.moon)) {
      s.currentMission = _rollNextMission(
        currentPlanet: s.currentPlanet,
        visitedPlanets: s.visitedPlanets,
        previousCargo: null,
      );
    }
    return s;
  }

  RocketMission _rollNextMission({
    required PlanetId currentPlanet,
    required Set<PlanetId> visitedPlanets,
    required SpaceCargoKind? previousCargo,
  }) {
    final unvisited = PlanetId.values
        .where((p) => p != currentPlanet && !visitedPlanets.contains(p))
        .toList();
    final candidates = unvisited.isNotEmpty
        ? unvisited
        : PlanetId.values.where((p) => p != currentPlanet).toList();
    final nextTarget = candidates[_rng.nextInt(candidates.length)];
    final nextCargo = previousCargo == null
        ? SpaceCargoKind.values[_rng.nextInt(SpaceCargoKind.values.length)]
        : SpaceCargoKind.values[
            (previousCargo.index + 1) % SpaceCargoKind.values.length];
    return RocketMission(cargo: nextCargo, targetPlanet: nextTarget);
  }

  List<CloudItem> _buildClouds() {
    return <CloudItem>[
      CloudItem(x: -0.62, altitude: 68, scale: 1.05, speed: 0.03),
      CloudItem(x: 0.58, altitude: 105, scale: 1.25, speed: -0.024),
      CloudItem(x: -0.25, altitude: 162, scale: 0.92, speed: 0.035),
      CloudItem(x: 0.68, altitude: 210, scale: 1.15, speed: -0.032),
      CloudItem(x: -0.55, altitude: 268, scale: 1.18, speed: 0.028),
      CloudItem(x: 0.22, altitude: 326, scale: 0.95, speed: -0.026),
      CloudItem(x: -0.66, altitude: 375, scale: 1.02, speed: 0.022),
      CloudItem(x: 0.52, altitude: 422, scale: 0.88, speed: -0.02),
    ];
  }

  List<BirdItem> _buildBirds() {
    return <BirdItem>[
      BirdItem(
        x: -0.82,
        altitude: 56,
        speed: 0.22,
        wingPhase: 0.0,
        colorArgb: 0xFFFFFFFF,
      ),
      BirdItem(
        x: -0.66,
        altitude: 72,
        speed: 0.20,
        wingPhase: 1.5,
        colorArgb: 0xFFFFE082,
      ),
      BirdItem(
        x: 0.80,
        altitude: 138,
        speed: -0.21,
        wingPhase: 2.3,
        colorArgb: 0xFFFFAB91,
      ),
      BirdItem(
        x: 0.45,
        altitude: 192,
        speed: -0.18,
        wingPhase: 0.7,
        colorArgb: 0xFF81D4FA,
      ),
    ];
  }

  List<BalloonItem> _buildBalloons() {
    return <BalloonItem>[
      BalloonItem(
        x: 0.62,
        altitude: 148,
        bobPhase: 0.4,
        primaryColorArgb: 0xFFFF6E61,
        stripeColorArgb: 0xFFFFE156,
      ),
      BalloonItem(
        x: -0.64,
        altitude: 256,
        bobPhase: 2.1,
        primaryColorArgb: 0xFF42C2FF,
        stripeColorArgb: 0xFFFFFFFF,
      ),
    ];
  }

  List<SatelliteItem> _buildSatellites() {
    return <SatelliteItem>[
      SatelliteItem(x: -0.52, altitude: 620, speed: 0.09, phase: 0.2),
      SatelliteItem(x: 0.62, altitude: 745, speed: -0.075, phase: 1.9),
    ];
  }

  List<CollectibleStar> _buildCollectibleStars() {
    final stars = <CollectibleStar>[];
    // Friendly curved trail of stars from mid-sky all the way into outer space.
    final altitudes = <double>[
      135, 200, 265, 330, 395, 455, 515, 575, 635, 695, 755, 810,
      860, 882, 902, 922, 892, 870,
    ];
    for (int i = 0; i < altitudes.length; i++) {
      final alt = altitudes[i];
      final x = math.sin(i * 0.92) * 0.46;
      stars.add(
        CollectibleStar(
          x: x.clamp(-0.62, 0.62),
          altitude: alt,
          twinklePhase: i * 0.7,
        ),
      );
    }
    return stars;
  }

  void _emit(SoundCue cue) {
    state.pendingSoundCues.add(cue);
  }

  /// Drains queued sound cues for playback by the host widget.
  List<SoundCue> takeSoundCues() {
    if (state.pendingSoundCues.isEmpty) return const <SoundCue>[];
    final out = List<SoundCue>.from(state.pendingSoundCues);
    state.pendingSoundCues.clear();
    return out;
  }

  /// Starts countdown from pad, or skips straight to liftoff if pressed again
  /// during countdown.
  void triggerLaunch() {
    if (state.phase == RocketPhase.onPad) {
      state.phase = RocketPhase.countdown;
      state.countdownTimer = 0.0;
      state.countdownValue = 3;
      state.astronautMood = AstronautMood.excited;
      state.squashX = 1.08;
      state.squashY = 0.92;
      _emit(SoundCue.countdownBeep);
      return;
    }
    if (state.phase == RocketPhase.countdown) {
      _startLiftoff();
      return;
    }
    if (state.phase == RocketPhase.landed) {
      triggerPlayAgain();
    }
  }

  void _startLiftoff() {
    state.phase = RocketPhase.ascending;
    state.verticalVelocity = 68.0;
    state.screenShake = 9.0;
    state.squashX = 0.86;
    state.squashY = 1.18;
    state.astronautMood = AstronautMood.excited;
    state.spaceFloatTimer = 0.0;
    state.spaceTotalTime = 0.0;
    _spaceChimePlayed = false;
    _emit(SoundCue.launchBlast);

    // Initial dramatic puff of launchpad clouds.
    for (int i = 0; i < 18; i++) {
      final spread = (_rng.nextDouble() - 0.5) * 1.1;
      state.flameParticles.add(
        FlameParticle(
          x: state.horizontalOffset + spread * 0.25,
          altitude: 2.0 + _rng.nextDouble() * 8.0,
          vx: spread * 0.6,
          vAltitude: -4.0 + _rng.nextDouble() * 14.0,
          size: 16.0 + _rng.nextDouble() * 18.0,
          age: 0,
          lifetime: 0.9 + _rng.nextDouble() * 0.6,
          colorArgb: 0xFFFFFFFF,
          isSmoke: true,
        ),
      );
    }
  }

  /// Triggers a burst of rainbow Turbo Boost! Extends space hover time too.
  void triggerBoost() {
    if (state.phase != RocketPhase.ascending &&
        state.phase != RocketPhase.spaceFloat &&
        state.phase != RocketPhase.warping) {
      return;
    }
    state.boostTimer = math.max(state.boostTimer, 1.35);
    state.squashX = 0.88;
    state.squashY = 1.14;
    state.screenShake = math.max(state.screenShake, 4.5);
    if (!state.isDancing) {
      state.astronautMood = AstronautMood.excited;
    }
    if (state.phase == RocketPhase.spaceFloat) {
      state.spaceFloatTimer = math.max(0.0, state.spaceFloatTimer - 2.6);
    }
    if (state.boostSoundCooldown <= 0) {
      _emit(SoundCue.boostWhoosh);
      state.boostSoundCooldown = 0.45;
    }
    _spawnSparkBurst(10);
  }

  /// Hold-to-boost support for pressing and holding the Boost button.
  void setBoostHeld(bool held) {
    final wasHeld = state.isBoostHeld;
    state.isBoostHeld = held;
    if (held && !wasHeld) {
      triggerBoost();
    }
  }

  /// Plays a joyful 360° barrel roll with star confetti.
  void triggerSpin() {
    if (state.phase == RocketPhase.onPad ||
        state.phase == RocketPhase.countdown) {
      return;
    }
    state.isSpinning = true;
    state.spinProgress = 0.0;
    if (!state.isDancing) {
      state.astronautMood = AstronautMood.giggling;
    }
    if (state.phase == RocketPhase.spaceFloat) {
      state.spaceFloatTimer = math.max(0.0, state.spaceFloatTimer - 2.0);
    }
    _emit(SoundCue.spinWhee);
    _spawnSparkBurst(14);
    if (state.phase == RocketPhase.parachuteGlide) {
      // Gentle playful wiggle sway under the parachute.
      state.parachuteSwayPhase += 1.4;
    }
  }

  /// Silly cartoon space horn! Spawns rainbow bubbles + sound rings and makes
  /// nearby creatures wiggle.
  void triggerHorn() {
    state.hornTimer = 0.45;
    state.squashX = 1.12;
    state.squashY = 0.90;
    if (!state.isDancing) {
      state.astronautMood = AstronautMood.giggling;
    }
    if (state.phase == RocketPhase.spaceFloat) {
      state.spaceFloatTimer = math.max(0.0, state.spaceFloatTimer - 2.0);
    }
    _emit(SoundCue.hornToot);

    state.soundRings.add(
      SoundRing(
        x: state.horizontalOffset,
        altitude: state.altitude + 14.0,
        age: 0,
        lifetime: 0.72,
        colorArgb: 0xFFFFE156,
      ),
    );
    state.soundRings.add(
      SoundRing(
        x: state.horizontalOffset,
        altitude: state.altitude + 14.0,
        age: -0.14,
        lifetime: 0.78,
        colorArgb: 0xFF7BE8FF,
      ),
    );

    for (int i = 0; i < 9; i++) {
      final angle = -math.pi * 0.85 + _rng.nextDouble() * math.pi * 0.7;
      final speed = 0.25 + _rng.nextDouble() * 0.42;
      state.bubbles.add(
        BubbleParticle(
          x: state.horizontalOffset + (_rng.nextDouble() - 0.5) * 0.14,
          altitude: state.altitude + 16.0 + _rng.nextDouble() * 8.0,
          vx: math.cos(angle) * speed,
          vAltitude: 30.0 + _rng.nextDouble() * 45.0,
          radius: 9.0 + _rng.nextDouble() * 12.0,
          age: 0,
          lifetime: 1.4 + _rng.nextDouble() * 0.8,
          colorArgb: _rainbowColors[_rng.nextInt(_rainbowColors.length)],
        ),
      );
    }

    // Playfully surprise nearby birds, satellites, and UFO.
    for (final b in state.birds) {
      if ((b.altitude - state.altitude).abs() < 160) b.wiggleTimer = 0.8;
    }
    for (final sat in state.satellites) {
      if ((sat.altitude - state.altitude).abs() < 190) sat.flashTimer = 0.9;
    }
    if ((state.ufo.altitude - state.altitude).abs() < 210) {
      state.ufo.spinTimer = 0.9;
      state.ufo.beamTimer = 1.0;
    }
  }

  /// Launches 2-3 joyful bursts of star fireworks across the sky!
  void triggerFireworks() {
    _emit(SoundCue.fireworkPop);
    state.screenShake = math.max(state.screenShake, 2.8);
    if (state.phase == RocketPhase.spaceFloat) {
      state.spaceFloatTimer = math.max(0.0, state.spaceFloatTimer - 2.0);
    }
    final bursts = 2 + _rng.nextInt(2);
    for (int b = 0; b < bursts; b++) {
      final bx = -0.62 + _rng.nextDouble() * 1.24;
      final by = 0.16 + _rng.nextDouble() * 0.28;
      final baseColor = _rainbowColors[_rng.nextInt(_rainbowColors.length)];
      final altColor = _rainbowColors[_rng.nextInt(_rainbowColors.length)];
      const count = 16;
      for (int i = 0; i < count; i++) {
        final angle = (i / count) * math.pi * 2 + _rng.nextDouble() * 0.2;
        final speed = 0.22 + _rng.nextDouble() * 0.42;
        state.fireworkParticles.add(
          FireworkParticle(
            x: bx,
            yFraction: by,
            vx: math.cos(angle) * speed,
            vy: math.sin(angle) * speed * 0.55 - 0.06,
            size: 6.5 + _rng.nextDouble() * 5.5,
            colorArgb: i.isEven ? baseColor : altColor,
            age: 0,
            lifetime: 0.95 + _rng.nextDouble() * 0.55,
            isStar: i % 3 == 0,
          ),
        );
      }
    }
  }

  /// Cycles the rocket's shimmering magic bubble aura and bursts sparkles!
  void triggerMagicGlow() {
    state.rocketColorIndex =
        (state.rocketColorIndex + 1) % RocketColorScheme.presets.length;
    state.colorFlashTimer = 0.55;
    state.squashX = 1.14;
    state.squashY = 0.88;
    if (state.phase == RocketPhase.spaceFloat) {
      state.spaceFloatTimer = math.max(0.0, state.spaceFloatTimer - 2.0);
    }
    _emit(SoundCue.colorMagic);
    _spawnSparkBurst(12);
  }

  /// Starts a cheerful Space Disco Dance Party with music notes and sunglasses!
  void triggerDance() {
    state.danceTimer = danceDuration;
    state.astronautMood = AstronautMood.dancing;
    state.squashX = 1.1;
    state.squashY = 0.92;
    _danceNoteAccum = 0.0;
    if (state.phase == RocketPhase.spaceFloat) {
      state.spaceFloatTimer = math.max(0.0, state.spaceFloatTimer - 3.0);
    }
    _emit(SoundCue.musicJingle);
    _spawnMusicNotes(count: 6);
  }

  /// Applies a custom rocket design returned from the Rocket Creator screen.
  void setRocketDesign(RocketDesign design) {
    state.rocketDesign = design;
    state.colorFlashTimer = 0.65;
    state.squashX = 1.12;
    state.squashY = 0.90;
    _spawnSparkBurst(16);
    _emit(SoundCue.colorMagic);
  }

  /// Warps to another planet from outer space (or descends right back if
  /// [destination] is the current planet).
  void travelToPlanet(PlanetId destination) {
    if (state.phase != RocketPhase.spaceFloat) return;
    if (destination == state.currentPlanet) {
      triggerReturnHome();
      return;
    }
    state.phase = RocketPhase.warping;
    state.targetPlanet = destination;
    state.warpTimer = 0.0;
    state.warpSwitchedPlanet = false;
    state.isBoostHeld = false;
    state.boostTimer = 0.0;
    state.screenShake = 6.0;
    state.squashX = 0.86;
    state.squashY = 1.18;
    state.astronautMood = AstronautMood.excited;
    state.warpStreaks.clear();
    for (int i = 0; i < 38; i++) {
      state.warpStreaks.add(_createWarpStreak(randomY: true));
    }
    _emit(SoundCue.warpZoom);
  }

  /// Leaves outer space early and begins the gentle trip home.
  void triggerReturnHome() {
    if (state.phase != RocketPhase.spaceFloat) return;
    state.phase = RocketPhase.descending;
    state.verticalVelocity = -28.0;
    state.isBoostHeld = false;
    state.boostTimer = 0.0;
    state.astronautMood = AstronautMood.happy;
    _emit(SoundCue.boostWhoosh);
  }

  /// Opens the striped rainbow parachute during descent.
  void triggerParachute({bool automatic = false}) {
    if (state.phase != RocketPhase.descending) return;
    state.phase = RocketPhase.parachuteGlide;
    state.autoParachuteTriggered = automatic;
    state.parachuteOpenAmount = 0.08;
    state.squashX = 0.90;
    state.squashY = 1.12;
    state.astronautMood = AstronautMood.waving;
    _emit(SoundCue.parachutePop);
    if (automatic) {
      state.landingStars = 1;
      state.parachuteBullseyeHit = false;
      _spawnSparkBurst(10);
    } else if (state.altitude >= bullseyeMinAltitude &&
        state.altitude <= bullseyeMaxAltitude) {
      state.landingStars = 3;
      state.parachuteBullseyeHit = true;
      state.starsCollected += 3;
      state.starBadgeBounce = 1.0;
      _spawnSparkBurst(22);
      _emit(SoundCue.landingFanfare);
    } else {
      state.landingStars = 2;
      state.parachuteBullseyeHit = false;
      state.starsCollected += 1;
      state.starBadgeBounce = 1.0;
      _spawnSparkBurst(10);
    }
  }

  /// Resets the rocket for an instant fresh flight countdown from the current
  /// planet.
  void triggerPlayAgain() {
    _resetCommon(startCountdown: true);
  }

  /// Resets the rocket cleanly back to the launchpad waiting for Launch.
  void resetToPad() {
    _resetCommon(startCountdown: false);
  }

  void _resetCommon({required bool startCountdown}) {
    if (state.missionDeliveredThisFlight) {
      state.currentMission = _rollNextMission(
        currentPlanet: state.currentPlanet,
        visitedPlanets: state.visitedPlanets,
        previousCargo: state.currentMission.cargo,
      );
    }
    state.missionDeliveredThisFlight = false;
    state.landingStars = 0;
    state.parachuteBullseyeHit = false;
    state.altitude = 0.0;
    state.verticalVelocity = 0.0;
    state.horizontalOffset = 0.0;
    state.steerTarget = 0.0;
    state.tiltAngle = 0.0;
    state.spinAngle = 0.0;
    state.spinProgress = 0.0;
    state.isSpinning = false;
    state.squashX = 1.0;
    state.squashY = 1.0;
    state.boostTimer = 0.0;
    state.isBoostHeld = false;
    state.hornTimer = 0.0;
    state.danceTimer = 0.0;
    state.warpTimer = 0.0;
    state.warpSwitchedPlanet = false;
    state.spaceFloatTimer = 0.0;
    state.spaceTotalTime = 0.0;
    state.parachuteOpenAmount = 0.0;
    state.autoParachuteTriggered = false;
    state.parachuteDetached = false;
    state.parachuteDetachedOffsetX = 0.0;
    state.parachuteDetachedOffsetY = 0.0;
    state.landedTimer = 0.0;
    state.starsCollected = 0;
    state.starBadgeBounce = 0.0;
    state.screenShake = 0.0;
    state.flameParticles.clear();
    state.bubbles.clear();
    state.soundRings.clear();
    state.confetti.clear();
    state.fireworkParticles.clear();
    state.musicNotes.clear();
    state.warpStreaks.clear();
    for (final star in state.collectibleStars) {
      star.collected = false;
      star.collectAnim = 0.0;
    }
    _spaceChimePlayed = false;

    if (startCountdown) {
      state.phase = RocketPhase.countdown;
      state.countdownTimer = 0.0;
      state.countdownValue = 3;
      state.astronautMood = AstronautMood.excited;
      _emit(SoundCue.countdownBeep);
    } else {
      state.phase = RocketPhase.onPad;
      state.countdownTimer = 0.0;
      state.countdownValue = 3;
      state.astronautMood = AstronautMood.happy;
    }
  }

  /// Gently steers rocket horizontally toward [normalizedX] in [-1, 1].
  void setSteerTarget(double normalizedX) {
    if (state.phase == RocketPhase.onPad ||
        state.phase == RocketPhase.countdown ||
        state.phase == RocketPhase.landed) {
      return;
    }
    state.steerTarget = normalizedX.clamp(minX, maxX);
  }

  /// Handles direct touch taps on the canvas sky/world objects.
  ///
  /// [normalizedX] is in [-1, 1], [normalizedY] is screen fraction in [0, 1].
  void handleWorldTap(
    double normalizedX,
    double normalizedY,
    double viewportHeight,
  ) {
    if (viewportHeight <= 0) return;

    // 1. Check UFO tap in space.
    final ufoScreenY = RocketState.worldToScreenY(
          objectAltitude: state.ufo.altitude,
          cameraAltitude: state.altitude,
          viewportHeight: viewportHeight,
        ) /
        viewportHeight;
    if (state.altitude > 620 &&
        (normalizedX - state.ufo.x).abs() < 0.24 &&
        (normalizedY - ufoScreenY).abs() < 0.09) {
      state.ufo.spinTimer = 1.0;
      state.ufo.beamTimer = 1.25;
      _emit(SoundCue.ufoGiggle);
      _spawnConfettiAt(state.ufo.x, ufoScreenY, count: 10);
      return;
    }

    // 1b. Check neighbor planet tap in spaceFloat -> warp jump!
    if (state.phase == RocketPhase.spaceFloat) {
      final neighbors = PlanetTheme.neighborsOf(state.currentPlanet);
      const slots = <List<double>>[
        [-0.56, 0.20], // upper-left
        [0.56, 0.27], // upper-right
        [-0.72, 0.44], // mid-left
      ];
      for (int i = 0; i < neighbors.length && i < slots.length; i++) {
        final sx = slots[i][0];
        final sy = slots[i][1];
        if ((normalizedX - sx).abs() < 0.22 &&
            (normalizedY - sy).abs() < 0.085) {
          travelToPlanet(neighbors[i]);
          return;
        }
      }
    }

    // 2. Check collectible stars tap.
    for (final star in state.collectibleStars) {
      if (star.collected) continue;
      final sy = RocketState.worldToScreenY(
            objectAltitude: star.altitude,
            cameraAltitude: state.altitude,
            viewportHeight: viewportHeight,
          ) /
          viewportHeight;
      if ((normalizedX - star.x).abs() < 0.16 &&
          (normalizedY - sy).abs() < 0.07) {
        _collectStar(star);
        return;
      }
    }

    // 3. Check satellite tap.
    for (final sat in state.satellites) {
      final sy = RocketState.worldToScreenY(
            objectAltitude: sat.altitude,
            cameraAltitude: state.altitude,
            viewportHeight: viewportHeight,
          ) /
          viewportHeight;
      if (state.altitude > 420 &&
          (normalizedX - sat.x).abs() < 0.18 &&
          (normalizedY - sy).abs() < 0.07) {
        sat.flashTimer = 1.0;
        _emit(SoundCue.starChime);
        return;
      }
    }

    // 4. Check rocket tap -> playful wiggle + horn toot!
    final rocketY = RocketState.rocketScreenYFraction(state.altitude);
    if ((normalizedX - state.horizontalOffset).abs() < 0.22 &&
        (normalizedY - rocketY).abs() < 0.12) {
      if (state.phase == RocketPhase.onPad) {
        triggerLaunch();
      } else {
        triggerHorn();
      }
      return;
    }

    // 5. Check cloud tap -> fluffy puff!
    if (PlanetTheme.of(state.currentPlanet).hasClouds) {
      for (final cloud in state.clouds) {
        final cy = RocketState.worldToScreenY(
              objectAltitude: cloud.altitude,
              cameraAltitude: state.altitude,
              viewportHeight: viewportHeight,
            ) /
            viewportHeight;
        if ((normalizedX - cloud.x).abs() < 0.24 * cloud.scale &&
            (normalizedY - cy).abs() < 0.075) {
          cloud.puffTimer = 0.65;
          _emit(SoundCue.parachutePop);
          for (int i = 0; i < 6; i++) {
            state.flameParticles.add(
              FlameParticle(
                x: cloud.x + (_rng.nextDouble() - 0.5) * 0.2,
                altitude: cloud.altitude + (_rng.nextDouble() - 0.5) * 14,
                vx: (_rng.nextDouble() - 0.5) * 0.4,
                vAltitude: (_rng.nextDouble() - 0.3) * 18,
                size: 12 + _rng.nextDouble() * 10,
                age: 0,
                lifetime: 0.65,
                colorArgb: 0xFFFFFFFF,
                isSmoke: true,
              ),
            );
          }
          return;
        }
      }
    }

    // 6. Tapping empty sky gently steers rocket there during flight!
    setSteerTarget(normalizedX);
  }

  /// Advances simulation by [rawDt] seconds (clamped to 0.05s for safety).
  void step(double rawDt) {
    final dt = rawDt.clamp(0.0, 0.05);
    state.elapsedTime += dt;

    // Decay transient visual timers smoothly.
    state.screenShake = math.max(0.0, state.screenShake - dt * 18.0);
    state.hornTimer = math.max(0.0, state.hornTimer - dt);
    state.colorFlashTimer = math.max(0.0, state.colorFlashTimer - dt);
    state.boostSoundCooldown = math.max(0.0, state.boostSoundCooldown - dt);
    state.starBadgeBounce = math.max(0.0, state.starBadgeBounce - dt * 3.5);
    if (state.boostTimer > 0) {
      state.boostTimer = math.max(0.0, state.boostTimer - dt);
    }

    // Update dance party notes & mood.
    if (state.danceTimer > 0) {
      state.danceTimer = math.max(0.0, state.danceTimer - dt);
      state.astronautMood = AstronautMood.dancing;
      _danceNoteAccum += dt;
      if (_danceNoteAccum >= 0.36) {
        _danceNoteAccum = 0.0;
        _spawnMusicNotes(count: 2);
      }
      if (state.danceTimer == 0.0 && state.phase != RocketPhase.landed) {
        state.astronautMood = state.phase == RocketPhase.spaceFloat
            ? AstronautMood.starryEyed
            : (state.phase == RocketPhase.parachuteGlide
                ? AstronautMood.waving
                : AstronautMood.happy);
      }
    }

    // Relax squash-and-stretch back to (1, 1).
    state.squashX += (1.0 - state.squashX) * math.min(1.0, dt * 8.0);
    state.squashY += (1.0 - state.squashY) * math.min(1.0, dt * 8.0);

    // Update barrel roll spin.
    if (state.isSpinning) {
      state.spinProgress += dt / spinDuration;
      if (state.spinProgress >= 1.0) {
        state.isSpinning = false;
        state.spinProgress = 0.0;
        state.spinAngle = 0.0;
        if (!state.isDancing && state.phase == RocketPhase.spaceFloat) {
          state.astronautMood = AstronautMood.starryEyed;
        }
      } else {
        // Smooth ease-in-out 360° flip.
        final p = state.spinProgress;
        final eased = p < 0.5
            ? 2 * p * p
            : 1 - math.pow(-2 * p + 2, 2) / 2;
        state.spinAngle = eased * math.pi * 2;
      }
    }

    // Update phase logic.
    switch (state.phase) {
      case RocketPhase.onPad:
        _stepOnPad(dt);
        break;
      case RocketPhase.countdown:
        _stepCountdown(dt);
        break;
      case RocketPhase.ascending:
        _stepAscending(dt);
        break;
      case RocketPhase.spaceFloat:
        _stepSpaceFloat(dt);
        break;
      case RocketPhase.warping:
        _stepWarping(dt);
        break;
      case RocketPhase.descending:
        _stepDescending(dt);
        break;
      case RocketPhase.parachuteGlide:
        _stepParachuteGlide(dt);
        break;
      case RocketPhase.landed:
        _stepLanded(dt);
        break;
    }

    _stepHorizontalSteering(dt);
    _stepWorldObjects(dt);
    _stepParticles(dt);
    _checkMagneticStarCollection();
  }

  void _stepOnPad(double dt) {
    state.altitude = 0.0;
    state.verticalVelocity = 0.0;
    state.horizontalOffset = 0.0;
    state.tiltAngle = 0.0;
    if (!state.isDancing) {
      state.astronautMood = AstronautMood.happy;
    }
    _smokeSpawnAccum += dt;
    if (_smokeSpawnAccum >= 0.48) {
      _smokeSpawnAccum = 0.0;
      state.flameParticles.add(
        FlameParticle(
          x: (_rng.nextBool() ? -0.14 : 0.14) + (_rng.nextDouble() - 0.5) * 0.04,
          altitude: 2.0,
          vx: (_rng.nextDouble() - 0.5) * 0.14,
          vAltitude: 6.0 + _rng.nextDouble() * 6.0,
          size: 7.0 + _rng.nextDouble() * 6.0,
          age: 0,
          lifetime: 1.1,
          colorArgb: 0xEEFFFFFF,
          isSmoke: true,
        ),
      );
    }
  }

  void _stepCountdown(double dt) {
    state.countdownTimer += dt;
    final remaining = 3 - state.countdownTimer.floor();
    if (remaining != state.countdownValue && remaining >= 1) {
      state.countdownValue = remaining;
      state.squashX = 1.09;
      state.squashY = 0.91;
      state.screenShake = 2.0 + (3 - remaining) * 1.2;
      _emit(SoundCue.countdownBeep);
    }
    _smokeSpawnAccum += dt;
    if (_smokeSpawnAccum >= 0.09) {
      _smokeSpawnAccum = 0.0;
      state.flameParticles.add(
        FlameParticle(
          x: (_rng.nextDouble() - 0.5) * 0.24,
          altitude: 2.0,
          vx: (_rng.nextDouble() - 0.5) * 0.5,
          vAltitude: 4.0 + _rng.nextDouble() * 8.0,
          size: 11.0 + _rng.nextDouble() * 10.0,
          age: 0,
          lifetime: 0.75,
          colorArgb: 0xFFFFFFFF,
          isSmoke: true,
        ),
      );
    }
    if (state.countdownTimer >= 3.0) {
      _startLiftoff();
    }
  }

  void _stepAscending(double dt) {
    final targetSpeed = state.isBoosting ? 128.0 : 62.0;
    state.verticalVelocity +=
        (targetSpeed - state.verticalVelocity) * math.min(1.0, dt * 4.5);
    state.altitude += state.verticalVelocity * dt;

    if (state.altitude < 70) {
      state.screenShake = math.max(state.screenShake, 2.2);
    }

    _spawnFlameTrail(dt, intense: state.isBoosting);

    if (state.altitude >= 480 && !state.isSpinning && state.hornTimer <= 0) {
      state.astronautMood = AstronautMood.starryEyed;
    }

    if (state.altitude >= spaceFloatThreshold) {
      state.phase = RocketPhase.spaceFloat;
      state.spaceFloatTimer = 0.0;
      state.spaceTotalTime = 0.0;
      if (!_spaceChimePlayed) {
        _spaceChimePlayed = true;
        _emit(SoundCue.starChime);
      }
      state.astronautMood = AstronautMood.starryEyed;
    }
  }

  void _stepSpaceFloat(double dt) {
    state.spaceFloatTimer += dt;
    state.spaceTotalTime += dt;

    // Gentle weightless bob around 885, zooming up toward 945 when boosted.
    final baseAlt = state.isBoosting
        ? 935.0
        : 882.0 + math.sin(state.spaceTotalTime * 1.4) * 18.0;
    final desiredAlt = baseAlt.clamp(spaceFloatThreshold, maxAltitude);
    state.verticalVelocity = (desiredAlt - state.altitude) * 2.4;
    state.altitude = (state.altitude + state.verticalVelocity * dt)
        .clamp(spaceFloatThreshold, maxAltitude);

    if (state.isBoosting) {
      state.spaceFloatTimer = math.max(0.0, state.spaceFloatTimer - dt * 1.4);
      _spawnFlameTrail(dt, intense: true);
    } else {
      // Soft sparkling thruster glow puffs in zero-g.
      _flameSpawnAccum += dt;
      if (_flameSpawnAccum >= 0.08) {
        _flameSpawnAccum = 0.0;
        state.flameParticles.add(
          FlameParticle(
            x: state.horizontalOffset + (_rng.nextDouble() - 0.5) * 0.05,
            altitude: state.altitude - 15.0,
            vx: (_rng.nextDouble() - 0.5) * 0.14,
            vAltitude: -22.0 - _rng.nextDouble() * 14.0,
            size: 6.0 + _rng.nextDouble() * 5.0,
            age: 0,
            lifetime: 0.45,
            colorArgb: 0xFFFFD54F,
          ),
        );
      }
    }

    if (state.spaceFloatTimer >= spaceFloatDuration && !state.isBoostHeld) {
      state.phase = RocketPhase.descending;
      state.verticalVelocity = -24.0;
      if (!state.isDancing) {
        state.astronautMood = AstronautMood.happy;
      }
    }
  }

  void _stepWarping(double dt) {
    state.warpTimer += dt;
    state.altitude = 900.0 + math.sin(state.warpTimer * 10.0) * 14.0;
    state.verticalVelocity = 0.0;
    state.screenShake = math.max(state.screenShake, 3.2);
    _spawnFlameTrail(dt, intense: true);

    for (final s in state.warpStreaks) {
      s.yFraction += s.speed * dt;
      if (s.yFraction - s.length > 1.15) {
        final reset = _createWarpStreak(randomY: false);
        s.x = reset.x;
        s.yFraction = reset.yFraction;
        s.speed = reset.speed;
        s.length = reset.length;
        s.width = reset.width;
        s.colorArgb = reset.colorArgb;
      }
    }

    // Halfway through the rainbow tunnel, pop into the destination planet!
    if (!state.warpSwitchedPlanet && state.warpTimer >= warpDuration * 0.5) {
      state.warpSwitchedPlanet = true;
      state.currentPlanet = state.targetPlanet;
      for (final star in state.collectibleStars) {
        star.collected = false;
        star.collectAnim = 0.0;
      }
      _spawnSparkBurst(18);
      _emit(SoundCue.starChime);
    }

    if (state.warpTimer >= warpDuration) {
      state.warpStreaks.clear();
      state.phase = RocketPhase.descending;
      state.verticalVelocity = -30.0;
      if (!state.isDancing) {
        state.astronautMood = AstronautMood.happy;
      }
    }
  }

  void _stepDescending(double dt) {
    final targetSpeed = state.altitude > 400 ? -82.0 : -60.0;
    state.verticalVelocity +=
        (targetSpeed - state.verticalVelocity) * math.min(1.0, dt * 3.0);
    state.altitude = math.max(0.0, state.altitude + state.verticalVelocity * dt);

    // Friendly pink & gold sparkles drifting past during atmospheric re-entry.
    if (state.altitude > 260 && state.altitude < 760) {
      _flameSpawnAccum += dt;
      if (_flameSpawnAccum >= 0.06) {
        _flameSpawnAccum = 0.0;
        state.flameParticles.add(
          FlameParticle(
            x: state.horizontalOffset + (_rng.nextDouble() - 0.5) * 0.22,
            altitude: state.altitude - 18.0,
            vx: (_rng.nextDouble() - 0.5) * 0.22,
            vAltitude: 28.0 + _rng.nextDouble() * 24.0,
            size: 5.0 + _rng.nextDouble() * 5.0,
            age: 0,
            lifetime: 0.42,
            colorArgb: _rng.nextBool() ? 0xFFFFB2E6 : 0xFFFFE57F,
            isSpark: true,
          ),
        );
      }
    }

    // Toddler safety net: never crash! Automatically open helper parachute.
    if (state.altitude <= autoParachuteAltitude) {
      triggerParachute(automatic: true);
    }
  }

  void _stepParachuteGlide(double dt) {
    state.parachuteOpenAmount =
        math.min(1.0, state.parachuteOpenAmount + dt * 4.2);
    state.parachuteSwayPhase += dt * 2.2;

    // Gentle breeze sway + safe deceleration right above launchpad.
    final targetSpeed = state.altitude > 320 ? -56.0 : -38.0;
    state.verticalVelocity +=
        (targetSpeed - state.verticalVelocity) * math.min(1.0, dt * 4.0);
    state.altitude = math.max(0.0, state.altitude + state.verticalVelocity * dt);

    // Auto-center gently below altitude 180 so touchdown hits the pad cleanly.
    if (state.altitude < 180) {
      state.steerTarget += (0.0 - state.steerTarget) * math.min(1.0, dt * 3.0);
    }

    if (state.altitude <= 0.0) {
      state.altitude = 0.0;
      state.verticalVelocity = 0.0;
      state.horizontalOffset = 0.0;
      state.steerTarget = 0.0;
      state.tiltAngle = 0.0;
      state.isSpinning = false;
      state.spinAngle = 0.0;
      state.phase = RocketPhase.landed;
      state.visitedPlanets.add(state.currentPlanet);
      if (state.landingStars == 0) {
        state.landingStars = 1;
      }
      state.landedTimer = 0.0;
      state.parachuteDetached = true;
      state.parachuteDetachedOffsetX = 0.0;
      state.parachuteDetachedOffsetY = 0.0;
      state.squashX = 1.24;
      state.squashY = 0.78;
      state.screenShake = 5.0;
      state.astronautMood = AstronautMood.waving;
      _emit(SoundCue.landingFanfare);

      // Dual joyful confetti cannons from both sides of the launchpad!
      _spawnConfettiAt(-0.55, 0.66, count: 22);
      _spawnConfettiAt(0.55, 0.66, count: 22);

      // Celebrate visual delivery mission completion with bonus stars & fireworks!
      if (state.currentPlanet == state.currentMission.targetPlanet &&
          !state.missionDeliveredThisFlight) {
        state.missionDeliveredThisFlight = true;
        state.missionsCompleted++;
        state.starsCollected += 3;
        state.starBadgeBounce = 1.0;
        _spawnConfettiAt(0.0, 0.36, count: 28);
        triggerFireworks();
      }
    }
  }

  void _stepLanded(double dt) {
    state.landedTimer += dt;
    if (state.parachuteDetached) {
      state.parachuteDetachedOffsetX += dt * 0.24;
      state.parachuteDetachedOffsetY -= dt * 16.0;
    }
    // Keep gentle sporadic sparkles/confetti drifting for the first 3 seconds.
    if (state.landedTimer < 3.0 && _rng.nextDouble() < dt * 8.0) {
      _spawnConfettiAt(
        (_rng.nextDouble() - 0.5) * 1.4,
        0.15 + _rng.nextDouble() * 0.12,
        count: 1,
      );
    }
  }

  void _stepHorizontalSteering(double dt) {
    if (state.phase == RocketPhase.onPad ||
        state.phase == RocketPhase.countdown ||
        state.phase == RocketPhase.landed) {
      return;
    }
    final prev = state.horizontalOffset;
    state.horizontalOffset +=
        (state.steerTarget - state.horizontalOffset) * math.min(1.0, dt * 5.2);
    final dx = (state.horizontalOffset - prev) / math.max(dt, 0.001);

    if (state.phase == RocketPhase.parachuteGlide) {
      state.tiltAngle = math.sin(state.parachuteSwayPhase) * 0.13 +
          (dx * 0.08).clamp(-0.1, 0.1);
    } else {
      final targetTilt = (dx * 0.28).clamp(-0.28, 0.28);
      state.tiltAngle += (targetTilt - state.tiltAngle) * math.min(1.0, dt * 7.0);
    }
  }

  void _stepWorldObjects(double dt) {
    for (final c in state.clouds) {
      c.x += c.speed * dt;
      if (c.x > 1.35) c.x = -1.35;
      if (c.x < -1.35) c.x = 1.35;
      c.puffTimer = math.max(0.0, c.puffTimer - dt);
    }
    for (final b in state.birds) {
      b.x += b.speed * dt;
      b.wingPhase += dt * (b.wiggleTimer > 0 ? 18.0 : 9.0);
      if (b.x > 1.25) b.x = -1.25;
      if (b.x < -1.25) b.x = 1.25;
      b.wiggleTimer = math.max(0.0, b.wiggleTimer - dt);
    }
    for (final bal in state.balloons) {
      bal.bobPhase += dt * 1.4;
      bal.wiggleTimer = math.max(0.0, bal.wiggleTimer - dt);
    }
    for (final sat in state.satellites) {
      sat.x += sat.speed * dt;
      sat.phase += dt * 2.5;
      if (sat.x > 1.25) sat.x = -1.25;
      if (sat.x < -1.25) sat.x = 1.25;
      sat.flashTimer = math.max(0.0, sat.flashTimer - dt);
    }
    state.ufo.x += state.ufo.speed * dt;
    state.ufo.bobPhase += dt * 2.6;
    if (state.ufo.x > 0.78) {
      state.ufo.x = 0.78;
      state.ufo.speed = -state.ufo.speed.abs();
    } else if (state.ufo.x < -0.78) {
      state.ufo.x = -0.78;
      state.ufo.speed = state.ufo.speed.abs();
    }
    state.ufo.spinTimer = math.max(0.0, state.ufo.spinTimer - dt);
    state.ufo.beamTimer = math.max(0.0, state.ufo.beamTimer - dt);

    for (final star in state.collectibleStars) {
      star.twinklePhase += dt * 3.0;
      if (star.collected && star.collectAnim < 1.0) {
        star.collectAnim = math.min(1.0, star.collectAnim + dt * 3.2);
      }
    }

    // Periodic shooting stars in space.
    if (state.altitude > 500 || !PlanetTheme.of(state.currentPlanet).hasDaySky) {
      _shootingStarCooldown -= dt;
      if (_shootingStarCooldown <= 0) {
        _shootingStarCooldown = 3.2 + _rng.nextDouble() * 3.0;
        final fromLeft = _rng.nextBool();
        state.shootingStars.add(
          ShootingStar(
            x: fromLeft ? -1.05 : 1.05,
            yFraction: 0.08 + _rng.nextDouble() * 0.25,
            vx: fromLeft ? 1.45 : -1.45,
            vy: 0.16 + _rng.nextDouble() * 0.1,
            age: 0,
            lifetime: 1.1,
          ),
        );
      }
    }
  }

  void _stepParticles(double dt) {
    for (final p in state.flameParticles) {
      p.age += dt;
      p.x += p.vx * dt;
      p.altitude += p.vAltitude * dt;
      if (p.isSmoke) {
        p.size += dt * 16.0;
      }
    }
    state.flameParticles.removeWhere((p) => p.isExpired);

    for (final b in state.bubbles) {
      b.age += dt;
      b.x += (b.vx + math.sin(b.age * 5.0) * 0.08) * dt;
      b.altitude += b.vAltitude * dt;
    }
    state.bubbles.removeWhere((b) => b.isExpired);

    for (final r in state.soundRings) {
      r.age += dt;
    }
    state.soundRings.removeWhere((r) => r.isExpired);

    for (final c in state.confetti) {
      c.age += dt;
      c.x += c.vx * dt;
      c.yFraction += c.vy * dt;
      c.vy += 0.45 * dt; // soft floaty gravity
      c.rotation += c.spinSpeed * dt;
    }
    state.confetti.removeWhere((c) => c.isExpired);

    for (final ss in state.shootingStars) {
      ss.age += dt;
      ss.x += ss.vx * dt;
      ss.yFraction += ss.vy * dt;
    }
    state.shootingStars.removeWhere((ss) => ss.isExpired);

    for (final fw in state.fireworkParticles) {
      fw.age += dt;
      fw.x += fw.vx * dt;
      fw.yFraction += fw.vy * dt;
      fw.vy += 0.24 * dt; // gentle sparkling fall
      fw.vx *= math.pow(0.28, dt).toDouble();
    }
    state.fireworkParticles.removeWhere((fw) => fw.isExpired);

    for (final n in state.musicNotes) {
      n.age += dt;
      n.x += (n.vx + math.sin(n.age * 6.0 + n.wavePhase) * 0.09) * dt;
      n.yFraction += n.vy * dt;
    }
    state.musicNotes.removeWhere((n) => n.isExpired);
  }

  WarpStreak _createWarpStreak({required bool randomY}) {
    return WarpStreak(
      x: -1.0 + _rng.nextDouble() * 2.0,
      yFraction: randomY ? _rng.nextDouble() * 1.1 : -0.15 - _rng.nextDouble() * 0.2,
      speed: 1.5 + _rng.nextDouble() * 1.8,
      length: 0.14 + _rng.nextDouble() * 0.22,
      width: 2.5 + _rng.nextDouble() * 4.0,
      colorArgb: _rainbowColors[_rng.nextInt(_rainbowColors.length)],
    );
  }

  void _spawnMusicNotes({required int count}) {
    final ry = RocketState.rocketScreenYFraction(state.altitude);
    for (int i = 0; i < count; i++) {
      state.musicNotes.add(
        MusicNoteParticle(
          x: state.horizontalOffset + (_rng.nextDouble() - 0.5) * 0.28,
          yFraction: ry - 0.02 + (_rng.nextDouble() - 0.5) * 0.06,
          vx: (_rng.nextDouble() - 0.5) * 0.18,
          vy: -0.16 - _rng.nextDouble() * 0.1,
          wavePhase: _rng.nextDouble() * math.pi * 2,
          colorArgb: _rainbowColors[_rng.nextInt(_rainbowColors.length)],
          age: 0,
          lifetime: 1.6 + _rng.nextDouble() * 0.7,
          doubleNote: _rng.nextBool(),
        ),
      );
    }
  }

  void _spawnFlameTrail(double dt, {required bool intense}) {
    _flameSpawnAccum += dt;
    final interval = intense ? 0.018 : 0.032;
    while (_flameSpawnAccum >= interval) {
      _flameSpawnAccum -= interval;
      final isSpark = intense && _rng.nextDouble() < 0.45;
      final color = intense
          ? _rainbowColors[_rng.nextInt(_rainbowColors.length)]
          : (_rng.nextBool() ? 0xFFFFB74D : 0xFFFF7043);
      state.flameParticles.add(
        FlameParticle(
          x: state.horizontalOffset + (_rng.nextDouble() - 0.5) * 0.09,
          altitude: state.altitude - 15.0,
          vx: (_rng.nextDouble() - 0.5) * (intense ? 0.42 : 0.22),
          vAltitude: -42.0 - _rng.nextDouble() * (intense ? 50.0 : 24.0),
          size: isSpark
              ? 8.0 + _rng.nextDouble() * 6.0
              : 10.0 + _rng.nextDouble() * 10.0,
          age: 0,
          lifetime: intense ? 0.52 : 0.36,
          colorArgb: color,
          isSpark: isSpark,
        ),
      );

      // Billowing smoke plume near launchpad.
      if (state.altitude < 95 && _rng.nextDouble() < 0.6) {
        state.flameParticles.add(
          FlameParticle(
            x: state.horizontalOffset + (_rng.nextDouble() - 0.5) * 0.16,
            altitude: math.max(1.0, state.altitude - 16.0),
            vx: (_rng.nextDouble() - 0.5) * 0.35,
            vAltitude: -12.0,
            size: 14.0 + _rng.nextDouble() * 12.0,
            age: 0,
            lifetime: 0.95,
            colorArgb: 0xEEFFFFFF,
            isSmoke: true,
          ),
        );
      }
    }
  }

  void _spawnSparkBurst(int count) {
    for (int i = 0; i < count; i++) {
      final ang = _rng.nextDouble() * math.pi * 2;
      final spd = 0.25 + _rng.nextDouble() * 0.55;
      state.flameParticles.add(
        FlameParticle(
          x: state.horizontalOffset,
          altitude: state.altitude,
          vx: math.cos(ang) * spd,
          vAltitude: math.sin(ang) * 58.0,
          size: 9.0 + _rng.nextDouble() * 7.0,
          age: 0,
          lifetime: 0.62 + _rng.nextDouble() * 0.28,
          colorArgb: _rainbowColors[i % _rainbowColors.length],
          isSpark: true,
        ),
      );
    }
  }

  void _spawnConfettiAt(double x, double yFraction, {required int count}) {
    for (int i = 0; i < count; i++) {
      final ang = -math.pi * 0.85 + _rng.nextDouble() * math.pi * 0.7;
      final spd = 0.25 + _rng.nextDouble() * 0.55;
      state.confetti.add(
        ConfettiPiece(
          x: x,
          yFraction: yFraction,
          vx: math.cos(ang) * spd,
          vy: -0.28 - _rng.nextDouble() * 0.32,
          rotation: _rng.nextDouble() * math.pi * 2,
          spinSpeed: (_rng.nextDouble() - 0.5) * 10.0,
          width: 9.0 + _rng.nextDouble() * 6.0,
          height: 6.0 + _rng.nextDouble() * 6.0,
          colorArgb: _rainbowColors[i % _rainbowColors.length],
          age: 0,
          lifetime: 2.2 + _rng.nextDouble() * 1.4,
          isStar: i % 4 == 0,
        ),
      );
    }
  }

  void _checkMagneticStarCollection() {
    if (state.phase == RocketPhase.onPad ||
        state.phase == RocketPhase.countdown ||
        state.phase == RocketPhase.landed) {
      return;
    }
    for (final star in state.collectibleStars) {
      if (star.collected) continue;
      final dx = (star.x - state.horizontalOffset).abs();
      final dy = (star.altitude - state.altitude).abs();
      if (dx < 0.26 && dy < 38.0) {
        _collectStar(star);
      }
    }
  }

  void _collectStar(CollectibleStar star) {
    if (star.collected) return;
    star.collected = true;
    star.collectAnim = 0.0;
    state.starsCollected++;
    state.starBadgeBounce = 1.0;
    _emit(SoundCue.starChime);
    for (int i = 0; i < 6; i++) {
      final ang = _rng.nextDouble() * math.pi * 2;
      state.flameParticles.add(
        FlameParticle(
          x: star.x,
          altitude: star.altitude,
          vx: math.cos(ang) * 0.32,
          vAltitude: math.sin(ang) * 38.0,
          size: 8.0 + _rng.nextDouble() * 5.0,
          age: 0,
          lifetime: 0.48,
          colorArgb: i.isEven ? 0xFFFFE156 : 0xFFFFFFFF,
          isSpark: true,
        ),
      );
    }
  }
}
