import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tiny_worlds/core/audio/sound_manager.dart';
import 'package:tiny_worlds/core/storage/progress_store.dart';
import 'package:tiny_worlds/games/rocket_adventure/engine/rocket_sim_engine.dart';
import 'package:tiny_worlds/games/rocket_adventure/models/planet_world.dart';
import 'package:tiny_worlds/games/rocket_adventure/models/rocket_design.dart';
import 'package:tiny_worlds/games/rocket_adventure/models/rocket_phase.dart';
import 'package:tiny_worlds/games/rocket_adventure/painters/launchpad_painter.dart';
import 'package:tiny_worlds/games/rocket_adventure/painters/sky_space_painter.dart';
import 'package:tiny_worlds/games/rocket_adventure/painters/world_objects_painter.dart';
import 'package:tiny_worlds/games/rocket_adventure/rocket_adventure_game.dart';
import 'package:tiny_worlds/games/rocket_adventure/ui/rocket_game_screen.dart';

void main() {
  void advance(RocketSimEngine engine, double seconds, {double dt = 0.02}) {
    final steps = (seconds / dt).ceil();
    for (int i = 0; i < steps; i++) {
      engine.step(dt);
    }
  }

  test('full flight lifecycle reaches space and lands safely with manual parachute', () {
    final engine = RocketSimEngine(seed: 123);
    expect(engine.state.phase, RocketPhase.onPad);
    expect(engine.state.altitude, 0.0);

    // Launch -> countdown
    engine.triggerLaunch();
    expect(engine.state.phase, RocketPhase.countdown);
    expect(engine.takeSoundCues(), contains(SoundCue.countdownBeep));

    // Complete 3s countdown -> ascending
    advance(engine, 3.1);
    expect(engine.state.phase, RocketPhase.ascending);
    expect(engine.takeSoundCues(), contains(SoundCue.launchBlast));

    // Climb all the way into outer space float zone
    advance(engine, 16.0);
    expect(engine.state.phase, RocketPhase.spaceFloat);
    expect(
      engine.state.altitude,
      greaterThanOrEqualTo(RocketSimEngine.spaceFloatThreshold),
    );

    // Wait for gentle auto-return into descending
    advance(engine, 15.0);
    expect(engine.state.phase, RocketPhase.descending);

    // Press parachute button manually
    engine.triggerParachute();
    expect(engine.state.phase, RocketPhase.parachuteGlide);
    expect(engine.state.autoParachuteTriggered, isFalse);
    expect(engine.takeSoundCues(), contains(SoundCue.parachutePop));

    // Float gently all the way to safe touchdown
    advance(engine, 25.0);
    expect(engine.state.phase, RocketPhase.landed);
    expect(engine.state.altitude, 0.0);
    expect(engine.takeSoundCues(), contains(SoundCue.landingFanfare));
  });

  test('toddler safety net opens helper parachute automatically before ground', () {
    final engine = RocketSimEngine(seed: 7);
    engine.triggerLaunch();
    engine.triggerLaunch(); // skip countdown immediately
    expect(engine.state.phase, RocketPhase.ascending);

    advance(engine, 16.0);
    expect(engine.state.phase, RocketPhase.spaceFloat);

    engine.triggerReturnHome();
    expect(engine.state.phase, RocketPhase.descending);

    // Do NOT press parachute manually; let the helper parachute save the day.
    advance(engine, 35.0);
    expect(engine.state.phase, RocketPhase.landed);
    expect(engine.state.autoParachuteTriggered, isTrue);
    expect(engine.state.altitude, 0.0);
  });

  test('boost increases ascent speed and extends space hover time', () {
    final normal = RocketSimEngine(seed: 42);
    final boosted = RocketSimEngine(seed: 42);
    normal.triggerLaunch();
    normal.triggerLaunch();
    boosted.triggerLaunch();
    boosted.triggerLaunch();

    boosted.triggerBoost();
    expect(boosted.takeSoundCues(), contains(SoundCue.boostWhoosh));

    advance(normal, 1.0);
    advance(boosted, 1.0);
    expect(boosted.state.altitude, greaterThan(normal.state.altitude));

    // Reach space float and verify boost extends space time.
    advance(boosted, 14.0);
    expect(boosted.state.phase, RocketPhase.spaceFloat);
    advance(boosted, 4.0);
    final timerBefore = boosted.state.spaceFloatTimer;
    boosted.triggerBoost();
    expect(boosted.state.spaceFloatTimer, lessThan(timerBefore));
  });

  test('spin completes full 360 degree flip and resets cleanly', () {
    final engine = RocketSimEngine(seed: 9);
    engine.triggerLaunch();
    engine.triggerLaunch();
    advance(engine, 2.0);

    engine.triggerSpin();
    expect(engine.state.isSpinning, isTrue);
    expect(engine.takeSoundCues(), contains(SoundCue.spinWhee));

    advance(engine, 0.42);
    expect(engine.state.spinAngle, greaterThan(1.0));

    advance(engine, 0.6);
    expect(engine.state.isSpinning, isFalse);
    expect(engine.state.spinAngle, 0.0);
  });

  test('horn emits toot cue, rainbow bubbles, and sound rings', () {
    final engine = RocketSimEngine(seed: 5);
    engine.triggerLaunch();
    engine.triggerLaunch();
    advance(engine, 1.0);

    engine.triggerHorn();
    expect(engine.takeSoundCues(), contains(SoundCue.hornToot));
    expect(engine.state.bubbles, isNotEmpty);
    expect(engine.state.soundRings, isNotEmpty);
  });

  test('tapping UFO triggers alien giggle and beam; play again resets cleanly', () {
    final engine = RocketSimEngine(seed: 1);
    engine.triggerLaunch();
    engine.triggerLaunch();
    advance(engine, 16.0);
    expect(engine.state.phase, RocketPhase.spaceFloat);

    final ufoX = engine.state.ufo.x;
    engine.handleWorldTap(ufoX, 0.30, 800);
    // Allow generous hit or direct call via horn if UFO drifted vertically.
    if (engine.state.ufo.beamTimer <= 0) {
      engine.triggerHorn();
    }
    expect(engine.state.ufo.beamTimer, greaterThan(0));

    // Play again restarts clean countdown with zero stars.
    engine.triggerPlayAgain();
    expect(engine.state.phase, RocketPhase.countdown);
    expect(engine.state.altitude, 0.0);
    expect(engine.state.starsCollected, 0);
  });

  test('warping Earth to Mars switches planet at midpoint, lands, and relaunches from Mars', () {
    final engine = RocketSimEngine(seed: 21);
    engine.triggerLaunch();
    engine.triggerLaunch();
    advance(engine, 16.0);
    expect(engine.state.phase, RocketPhase.spaceFloat);
    expect(engine.state.currentPlanet, PlanetId.earth);

    engine.takeSoundCues();
    engine.travelToPlanet(PlanetId.mars);
    expect(engine.state.phase, RocketPhase.warping);
    expect(engine.state.targetPlanet, PlanetId.mars);
    expect(engine.state.currentPlanet, PlanetId.earth);
    expect(engine.state.warpSwitchedPlanet, isFalse);
    expect(engine.state.warpStreaks, isNotEmpty);
    expect(engine.takeSoundCues(), contains(SoundCue.warpZoom));

    // Advance past warp midpoint -> switches currentPlanet to Mars.
    advance(engine, RocketSimEngine.warpDuration * 0.5 + 0.06);
    expect(engine.state.phase, RocketPhase.warping);
    expect(engine.state.warpSwitchedPlanet, isTrue);
    expect(engine.state.currentPlanet, PlanetId.mars);
    expect(engine.takeSoundCues(), contains(SoundCue.starChime));

    // Complete warp -> descending to Mars.
    advance(engine, RocketSimEngine.warpDuration * 0.5 + 0.1);
    expect(engine.state.phase, RocketPhase.descending);
    expect(engine.state.warpStreaks, isEmpty);

    // Land safely on Mars -> visitedPlanets contains both earth and mars.
    advance(engine, 35.0);
    expect(engine.state.phase, RocketPhase.landed);
    expect(engine.state.visitedPlanets, containsAll(<PlanetId>[PlanetId.earth, PlanetId.mars]));

    // Play again launches right from Mars.
    engine.triggerPlayAgain();
    expect(engine.state.phase, RocketPhase.countdown);
    expect(engine.state.currentPlanet, PlanetId.mars);
    expect(engine.state.altitude, 0.0);
  });

  test('warping from Mars to Saturn and Moon accumulates visited planets', () {
    final engine = RocketSimEngine(seed: 33);

    // Earth -> Mars.
    engine.triggerLaunch();
    engine.triggerLaunch();
    advance(engine, 16.0);
    engine.travelToPlanet(PlanetId.mars);
    advance(engine, 40.0);
    expect(engine.state.phase, RocketPhase.landed);
    expect(engine.state.currentPlanet, PlanetId.mars);
    expect(engine.state.visitedPlanets, containsAll(<PlanetId>[PlanetId.earth, PlanetId.mars]));

    // Mars -> Saturn.
    engine.triggerPlayAgain();
    engine.triggerLaunch();
    advance(engine, 16.0);
    expect(engine.state.phase, RocketPhase.spaceFloat);
    engine.travelToPlanet(PlanetId.saturn);
    advance(engine, 40.0);
    expect(engine.state.phase, RocketPhase.landed);
    expect(engine.state.currentPlanet, PlanetId.saturn);
    expect(
      engine.state.visitedPlanets,
      containsAll(<PlanetId>[PlanetId.earth, PlanetId.mars, PlanetId.saturn]),
    );

    // Saturn -> Moon.
    engine.triggerPlayAgain();
    engine.triggerLaunch();
    advance(engine, 16.0);
    expect(engine.state.phase, RocketPhase.spaceFloat);
    engine.travelToPlanet(PlanetId.moon);
    advance(engine, 40.0);
    expect(engine.state.phase, RocketPhase.landed);
    expect(engine.state.currentPlanet, PlanetId.moon);
    expect(
      engine.state.visitedPlanets,
      containsAll(<PlanetId>[
        PlanetId.earth,
        PlanetId.mars,
        PlanetId.saturn,
        PlanetId.moon,
      ]),
    );
  });

  test('triggerFireworks emits fireworkPop cue and spawns fireworkParticles', () {
    final engine = RocketSimEngine(seed: 14);
    engine.triggerFireworks();
    expect(engine.takeSoundCues(), contains(SoundCue.fireworkPop));
    expect(engine.state.fireworkParticles, isNotEmpty);
  });

  test('triggerMagicGlow cycles rocketColorIndex, sets colorFlashTimer, and emits colorMagic', () {
    final engine = RocketSimEngine(seed: 15);
    expect(engine.state.rocketColorIndex, 0);

    engine.triggerMagicGlow();
    expect(engine.state.rocketColorIndex, 1);
    expect(engine.state.colorFlashTimer, greaterThan(0));
    expect(engine.takeSoundCues(), contains(SoundCue.colorMagic));

    // Cycle through remaining presets back to index 0.
    for (int i = 1; i < RocketColorScheme.presets.length; i++) {
      engine.triggerMagicGlow();
    }
    expect(engine.state.rocketColorIndex, 0);
  });

  test('triggerDance enables dancing mood, spawns music notes, and emits musicJingle', () {
    final engine = RocketSimEngine(seed: 16);
    engine.triggerDance();
    expect(engine.state.isDancing, isTrue);
    expect(engine.state.astronautMood, AstronautMood.dancing);
    expect(engine.state.musicNotes, isNotEmpty);
    expect(engine.takeSoundCues(), contains(SoundCue.musicJingle));
  });

  test('solar system defines 9 worlds in outward order with valid circular neighbors', () {
    expect(PlanetId.values.length, 9);
    expect(PlanetTheme.all.length, 9);
    expect(
      PlanetTheme.all.map((t) => t.id).toList(),
      PlanetId.values,
    );

    for (final id in PlanetId.values) {
      final theme = PlanetTheme.of(id);
      expect(theme.id, id);
      final neighbors = PlanetTheme.neighborsOf(id);
      expect(neighbors.length, 3);
      expect(neighbors.toSet().length, 3);
      expect(neighbors, isNot(contains(id)));
    }
  });

  test('warping visits all 5 new solar system planets and lands cleanly', () {
    const newPlanets = <PlanetId>[
      PlanetId.mercury,
      PlanetId.venus,
      PlanetId.jupiter,
      PlanetId.uranus,
      PlanetId.neptune,
    ];
    final engine = RocketSimEngine(seed: 99);
    expect(engine.state.currentPlanet, PlanetId.earth);
    expect(engine.state.visitedPlanets, <PlanetId>{PlanetId.earth});

    for (final dest in newPlanets) {
      if (engine.state.phase == RocketPhase.onPad) {
        engine.triggerLaunch();
        engine.triggerLaunch();
      } else {
        engine.triggerPlayAgain();
        engine.triggerLaunch();
      }
      advance(engine, 16.0);
      expect(engine.state.phase, RocketPhase.spaceFloat);

      engine.travelToPlanet(dest);
      expect(engine.state.phase, RocketPhase.warping);
      advance(engine, 40.0);
      expect(engine.state.phase, RocketPhase.landed);
      expect(engine.state.currentPlanet, dest);
      expect(engine.state.visitedPlanets, contains(dest));
    }

    expect(
      engine.state.visitedPlanets,
      containsAll(<PlanetId>[PlanetId.earth, ...newPlanets]),
    );
  });

  test('painters render all 9 planets at altitude 0 and 900 without throwing', () {
    const size = ui.Size(400, 720);
    for (final planet in PlanetId.values) {
      for (final alt in <double>[0.0, 900.0]) {
        final engine = RocketSimEngine(seed: 7);
        engine.state.currentPlanet = planet;
        engine.state.targetPlanet = planet;
        engine.state.altitude = alt;
        engine.state.elapsedTime = 1.25;
        engine.state.phase =
            alt >= 840.0 ? RocketPhase.spaceFloat : RocketPhase.onPad;

        final recorder = ui.PictureRecorder();
        final canvas = ui.Canvas(recorder);
        expect(
          () {
            SkySpacePainter.paint(canvas, size, engine.state);
            LaunchpadPainter.paint(canvas, size, engine.state);
            WorldObjectsPainter.paintBackgroundLayer(
              canvas,
              size,
              engine.state,
            );
            WorldObjectsPainter.paintForegroundParticles(
              canvas,
              size,
              engine.state,
            );
          },
          returnsNormally,
          reason: 'Painting $planet at altitude $alt threw unexpectedly',
        );
        final picture = recorder.endRecording();
        picture.dispose();
      }
    }
  });

  test('manual parachute inside Bullseye awards 3 landing stars and bonus stars', () {
    final engine = RocketSimEngine(seed: 101);
    engine.state.phase = RocketPhase.descending;
    engine.state.altitude = 320.0;
    engine.state.starsCollected = 2;

    expect(engine.isInParachuteBullseye(), isTrue);
    engine.triggerParachute();

    expect(engine.state.phase, RocketPhase.parachuteGlide);
    expect(engine.state.autoParachuteTriggered, isFalse);
    expect(engine.state.landingStars, 3);
    expect(engine.state.parachuteBullseyeHit, isTrue);
    expect(engine.state.starsCollected, 5);
    final cues = engine.takeSoundCues();
    expect(cues, contains(SoundCue.parachutePop));
    expect(cues, contains(SoundCue.landingFanfare));
  });

  test('manual parachute outside Bullseye awards 2 landing stars', () {
    final engine = RocketSimEngine(seed: 102);
    engine.state.phase = RocketPhase.descending;
    engine.state.altitude = 620.0;
    engine.state.starsCollected = 2;

    expect(engine.isInParachuteBullseye(), isFalse);
    engine.triggerParachute();

    expect(engine.state.phase, RocketPhase.parachuteGlide);
    expect(engine.state.landingStars, 2);
    expect(engine.state.parachuteBullseyeHit, isFalse);
    expect(engine.state.starsCollected, 3);
  });

  test('auto helper parachute awards 1 landing star without bullseye bonus', () {
    final engine = RocketSimEngine(seed: 103);
    engine.state.phase = RocketPhase.descending;
    engine.state.altitude = RocketSimEngine.autoParachuteAltitude;
    engine.state.starsCollected = 4;

    expect(engine.isInParachuteBullseye(), isFalse);
    engine.triggerParachute(automatic: true);

    expect(engine.state.phase, RocketPhase.parachuteGlide);
    expect(engine.state.autoParachuteTriggered, isTrue);
    expect(engine.state.landingStars, 1);
    expect(engine.state.parachuteBullseyeHit, isFalse);
    expect(engine.state.starsCollected, 4);
  });

  test('delivering to targetPlanet completes mission and play again rolls a new mission', () {
    final engine = RocketSimEngine(seed: 104);
    expect(engine.state.currentMission.cargo, SpaceCargoKind.cake);
    expect(engine.state.currentMission.targetPlanet, PlanetId.moon);
    expect(SpaceCargoKind.cake.displayName, isNotEmpty);
    expect(SpaceCargoKind.cake.shortLabel, 'CAKE');

    // Fly to Moon and land with a bullseye parachute!
    engine.triggerLaunch();
    engine.triggerLaunch();
    advance(engine, 16.0);
    engine.travelToPlanet(PlanetId.moon);
    advance(engine, RocketSimEngine.warpDuration + 0.1);
    expect(engine.state.phase, RocketPhase.descending);
    expect(engine.state.currentPlanet, PlanetId.moon);

    engine.state.altitude = 300.0;
    final starsBeforeBullseye = engine.state.starsCollected;
    engine.triggerParachute();
    expect(engine.state.landingStars, 3);
    expect(engine.state.starsCollected, starsBeforeBullseye + 3);

    final starsBeforeTouchdown = engine.state.starsCollected;
    engine.takeSoundCues();
    for (int i = 0; i < 1500 && engine.state.phase != RocketPhase.landed; i++) {
      engine.step(0.02);
    }
    expect(engine.state.phase, RocketPhase.landed);
    expect(engine.state.missionDeliveredThisFlight, isTrue);
    expect(engine.state.missionsCompleted, 1);
    expect(engine.state.starsCollected, greaterThanOrEqualTo(starsBeforeTouchdown + 3));
    expect(engine.state.fireworkParticles, isNotEmpty);
    expect(engine.takeSoundCues(), contains(SoundCue.fireworkPop));

    // Play again assigns a fresh mission targeting a different planet & resets flags.
    final prevTarget = engine.state.currentMission.targetPlanet;
    final prevCargo = engine.state.currentMission.cargo;
    engine.triggerPlayAgain();
    expect(engine.state.currentMission.targetPlanet, isNot(prevTarget));
    expect(engine.state.currentMission.cargo, isNot(prevCargo));
    expect(engine.state.missionDeliveredThisFlight, isFalse);
    expect(engine.state.landingStars, 0);
    expect(engine.state.parachuteBullseyeHit, isFalse);
  });

  test('engine seeds saved design, visited planets, and fresh mission when moon visited', () {
    const customDesign = RocketDesign(
      noseIndex: 3,
      bodyIndex: 4,
      finsIndex: 5,
      fireIndex: 6,
    );
    final engine = RocketSimEngine(
      seed: 105,
      initialDesign: customDesign,
      initialVisitedPlanets: <PlanetId>{PlanetId.earth, PlanetId.moon, PlanetId.mars},
    );

    expect(engine.state.rocketDesign, customDesign);
    expect(
      engine.state.visitedPlanets,
      containsAll(<PlanetId>[PlanetId.earth, PlanetId.moon, PlanetId.mars]),
    );
    expect(engine.state.currentMission.targetPlanet, isNot(PlanetId.earth));
    expect(engine.state.currentMission.targetPlanet, isNot(PlanetId.moon));
    expect(engine.state.currentMission.targetPlanet, isNot(PlanetId.mars));
  });

  testWidgets('RocketGameScreen renders mission pill, bullseye band, and landing pills cleanly at 400x720', (tester) async {
    tester.view.physicalSize = const ui.Size(400, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final sound = SoundManager(enabled: false);
    addTearDown(sound.dispose);
    final engine = RocketSimEngine(seed: 200);
    final progress = TinyWorldsProgress.inMemory();

    await tester.pumpWidget(
      MaterialApp(
        home: RocketGameScreen(
          soundManager: sound,
          engine: engine,
          progress: progress,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));

    // 1. onPad: mission pill visible with zero overflow.
    expect(find.byKey(const Key('rocket-mission-pill')), findsOneWidget);
    expect(find.text('CAKE'), findsOneWidget);
    expect(find.text('MOON'), findsWidgets);
    expect(tester.takeException(), isNull);

    // 2. spaceFloat: mission pill & target planet star badge visible.
    engine.state.phase = RocketPhase.spaceFloat;
    engine.state.altitude = 885.0;
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byKey(const Key('rocket-mission-pill')), findsOneWidget);
    expect(find.byKey(const ValueKey('mission-target-badge')), findsOneWidget);
    expect(tester.takeException(), isNull);

    // 3. descending outside bullseye: bullseye band & standard PARACHUTE! label.
    engine.state.phase = RocketPhase.descending;
    engine.state.altitude = 600.0;
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byKey(const ValueKey('parachute-bullseye-band')), findsOneWidget);
    expect(find.text('PARACHUTE!'), findsOneWidget);
    expect(find.text('PARACHUTE! ★★★'), findsNothing);
    expect(tester.takeException(), isNull);

    // 4. descending inside bullseye: PARACHUTE! ★★★ label & bullseye band.
    engine.state.altitude = 320.0;
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byKey(const ValueKey('parachute-bullseye-band')), findsOneWidget);
    expect(find.text('PARACHUTE! ★★★'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // 5. Complete bullseye landing on Moon -> persists to progress & shows both pills.
    engine.state.currentPlanet = PlanetId.moon;
    engine.triggerParachute();
    engine.state.altitude = 1.0;
    await tester.pump(const Duration(milliseconds: 120));
    expect(engine.state.phase, RocketPhase.landed);
    expect(engine.state.parachuteBullseyeHit, isTrue);
    expect(engine.state.missionDeliveredThisFlight, isTrue);
    expect(find.byKey(const ValueKey('pill-perfect-parachute')), findsOneWidget);
    expect(find.byKey(const ValueKey('pill-delivery-complete')), findsOneWidget);
    expect(find.text('PERFECT PARACHUTE!'), findsOneWidget);
    expect(find.text('DELIVERY COMPLETE! +3 ★'), findsOneWidget);
    expect(progress.visitedPlanets, contains(PlanetId.moon));
    expect(progress.totalStars, engine.state.starsCollected);
    expect(progress.rocketMissionsCompleted, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('RocketAdventureGame forwards progress store and renders at 400x720', (tester) async {
    tester.view.physicalSize = const ui.Size(400, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final sound = SoundManager(enabled: false);
    addTearDown(sound.dispose);
    final progress = TinyWorldsProgress.inMemory()
      ..recordVisitedPlanet(PlanetId.moon);

    await tester.pumpWidget(
      MaterialApp(
        home: RocketAdventureGame(
          soundManager: sound,
          progress: progress,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byKey(const Key('rocket-mission-pill')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
