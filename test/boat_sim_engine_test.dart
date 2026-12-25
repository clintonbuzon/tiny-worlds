import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:tiny_worlds/games/ocean_boats/engine/boat_sim_engine.dart';
import 'package:tiny_worlds/games/ocean_boats/models/boat_design.dart';
import 'package:tiny_worlds/games/ocean_boats/models/boat_world.dart';
import 'package:tiny_worlds/games/ocean_boats/painters/ocean_scenery_painter.dart';

void main() {
  void advance(BoatSimEngine engine, double seconds, {double dt = 0.02}) {
    final steps = (seconds / dt).ceil();
    for (int i = 0; i < steps; i++) {
      engine.step(dt);
    }
  }

  test('initial world state matches Ocean Boats defaults and populates all kinds', () {
    final engine = BoatSimEngine(seed: 1);
    final state = engine.state;

    expect(state.speedMode, BoatSpeedMode.sailing);
    expect(state.speed, BoatSimEngine.sailingSpeed);
    expect(state.mood, OceanMood.sunnyLagoon);
    expect(state.islands.length, 3);
    expect(state.seagulls.length, 4);
    expect(state.creatures.length, 7);
    expect(
      state.creatures.map((c) => c.kind).toSet(),
      SeaCreatureKind.values.toSet(),
    );
    expect(state.treasures.length, 5);
    expect(
      state.treasures.map((t) => t.kind).toSet(),
      TreasureKind.values.toSet(),
    );
    expect(state.surfaceToys.length, 3);
    expect(
      state.surfaceToys.map((t) => t.kind).toSet(),
      SurfaceToyKind.values.toSet(),
    );
  });

  test('triggerSailOrTurbo cycles sailing -> turbo -> bobbing -> sailing with smooth speed', () {
    final engine = BoatSimEngine(seed: 2);
    expect(engine.state.speedMode, BoatSpeedMode.sailing);
    expect(engine.state.speed, closeTo(115.0, 0.01));

    // sailing -> turbo
    engine.triggerSailOrTurbo();
    expect(engine.state.speedMode, BoatSpeedMode.turbo);
    expect(engine.state.bannerText, 'TURBO SPLASH!');
    expect(engine.takeSoundCues(), contains(BoatSoundCue.splash));
    advance(engine, 1.0);
    expect(engine.state.speed, closeTo(255.0, 0.5));
    expect(engine.state.distance, greaterThan(150.0));
    expect(engine.state.wakeParticles, isNotEmpty);

    // turbo -> bobbing
    engine.triggerSailOrTurbo();
    expect(engine.state.speedMode, BoatSpeedMode.bobbing);
    expect(engine.state.bannerText, 'DRIFTING!');
    expect(engine.takeSoundCues(), contains(BoatSoundCue.starChime));
    advance(engine, 2.0);
    expect(engine.state.speed, closeTo(16.0, 0.5));

    // bobbing -> sailing
    engine.triggerSailOrTurbo();
    expect(engine.state.speedMode, BoatSpeedMode.sailing);
    expect(engine.state.bannerText, 'SAIL AWAY!');
    expect(engine.takeSoundCues(), contains(BoatSoundCue.boatHorn));
    advance(engine, 1.0);
    expect(engine.state.speed, closeTo(115.0, 0.5));
  });

  test('triggerWaterCannon spawns 14 droplets, bounces nearby toys, and increments splashes', () {
    final engine = BoatSimEngine(seed: 3);
    final nearbyToy = engine.state.surfaceToys.first;
    nearbyToy.worldX = engine.state.distance + 120.0;
    nearbyToy.bounceVel = 0.0;

    engine.triggerWaterCannon();
    expect(engine.state.waterDroplets.length, 14);
    expect(engine.state.cannonTimer, closeTo(0.65, 0.001));
    expect(engine.state.splashesCount, 1);
    expect(nearbyToy.bounceVel, greaterThan(0.0));
    expect(engine.takeSoundCues(), contains(BoatSoundCue.waterCannon));

    advance(engine, 0.25);
    expect(nearbyToy.bounceOffset, greaterThan(0.0));
    advance(engine, 1.6);
    expect(nearbyToy.bounceOffset, 0.0);
  });

  test('triggerTreasureScoop catches nearby treasure and guarantees catch when none are near', () {
    final engine = BoatSimEngine(seed: 4);
    final nearTreasure = engine.state.treasures.first;
    nearTreasure.worldX = engine.state.distance + 40.0;
    final expectedKind = nearTreasure.kind;

    engine.triggerTreasureScoop();
    expect(engine.state.scoopLine.active, isTrue);
    expect(engine.state.scoopLine.caughtKind, expectedKind);
    expect(engine.takeSoundCues(), contains(BoatSoundCue.boing));

    // Descend partway before grab.
    advance(engine, 0.35);
    expect(engine.state.scoopLine.hasGrabbed, isFalse);
    expect(engine.state.scoopLine.depthProgress, greaterThan(0.3));

    // Past 45% grabs treasure, spawns replacement, and emits cues.
    advance(engine, 0.55);
    expect(engine.state.scoopLine.hasGrabbed, isTrue);
    expect(engine.state.treasuresCollected, 1);
    expect(engine.state.bannerText, 'FOUND ${expectedKind.displayName}!');
    final cues = engine.takeSoundCues();
    expect(cues, contains(BoatSoundCue.treasureDing));
    expect(cues, contains(BoatSoundCue.landingFanfare));
    expect(engine.state.treasures.where((t) => !t.collected).length, greaterThanOrEqualTo(5));

    // Finish reeling back up.
    advance(engine, 0.85);
    expect(engine.state.scoopLine.active, isFalse);

    // Move all treasures far away and confirm guaranteed surprise catch.
    for (final t in engine.state.treasures) {
      t.worldX = engine.state.distance + 950.0;
    }
    engine.triggerTreasureScoop();
    expect(engine.state.scoopLine.active, isTrue);
    // Double-tap while active finishes first catch cleanly without losing it.
    engine.triggerTreasureScoop();
    expect(engine.state.treasuresCollected, 2);
    advance(engine, 1.7);
    expect(engine.state.treasuresCollected, 3);
    expect(engine.state.scoopLine.active, isFalse);
  });

  test('triggerWhaleShow activates whale, spawns 2 dolphins, and completes cleanly', () {
    final engine = BoatSimEngine(seed: 5);
    engine.triggerWhaleShow();

    expect(engine.state.whaleEvent.active, isTrue);
    expect(engine.state.hornTimer, closeTo(0.85, 0.001));
    expect(engine.state.dolphins.length, 2);
    expect(engine.state.bannerText, 'WHALE HELLO!');
    expect(engine.takeSoundCues(), contains(BoatSoundCue.boatHorn));

    advance(engine, 2.0);
    expect(engine.state.whaleEvent.active, isTrue);
    expect(engine.state.whaleEvent.progress, greaterThan(0.4));
    expect(engine.state.dolphins, isEmpty);

    advance(engine, 2.5);
    expect(engine.state.whaleEvent.active, isFalse);
  });

  test('triggerBigWave lifts boat high and lands with splashdown', () {
    final engine = BoatSimEngine(seed: 6);
    engine.triggerBigWave();

    expect(engine.state.bigWaveActive, isTrue);
    expect(engine.state.bannerText, 'COWABUNGA WAVE!');
    expect(engine.takeSoundCues(), contains(BoatSoundCue.boing));
    expect(engine.state.popParticles, isNotEmpty);

    // Near apex (~0.82s), surf offset should be well above 50.
    advance(engine, 0.82);
    expect(engine.state.boatSurfOffset, greaterThan(50.0));

    // Past 82% progress (~1.36s+), splashdown emits splash cue and increments count.
    advance(engine, 0.68);
    expect(engine.state.splashesCount, 1);
    expect(engine.takeSoundCues(), contains(BoatSoundCue.splash));

    advance(engine, 0.30);
    expect(engine.state.bigWaveActive, isFalse);
    expect(engine.state.boatSurfOffset, 0.0);
  });

  test('cycleOceanMood cycles all 4 moods and ramps lanternAmount in starryGlow', () {
    final engine = BoatSimEngine(seed: 7);
    expect(engine.state.mood, OceanMood.sunnyLagoon);
    expect(engine.state.lanternAmount, 0.0);

    engine.cycleOceanMood();
    expect(engine.state.mood, OceanMood.goldenSunset);
    expect(engine.state.moodFlashTimer, greaterThan(0.0));
    expect(engine.takeSoundCues(), contains(BoatSoundCue.colorMagic));

    engine.cycleOceanMood();
    expect(engine.state.mood, OceanMood.rainbowShowers);

    engine.cycleOceanMood();
    expect(engine.state.mood, OceanMood.starryGlow);
    advance(engine, 1.2);
    expect(engine.state.lanternAmount, greaterThan(0.9));

    engine.cycleOceanMood();
    expect(engine.state.mood, OceanMood.sunnyLagoon);
    advance(engine, 1.4);
    expect(engine.state.lanternAmount, lessThan(0.1));
  });

  test('setBoatDesign updates boat design, spawns sparkles, and emits colorMagic', () {
    final engine = BoatSimEngine(seed: 8);
    const design = BoatDesign(hullIndex: 3, sailIndex: 4, captainIndex: 7, wakeIndex: 1);

    engine.setBoatDesign(design);
    expect(engine.state.boatDesign, design);
    expect(engine.state.bannerText, 'NEW BOAT READY!');
    expect(engine.state.popParticles, isNotEmpty);
    expect(engine.takeSoundCues(), contains(BoatSoundCue.colorMagic));

    // Confirm wake particles use the updated wakeIndex.
    engine.state.wakeParticles.clear();
    advance(engine, 0.20);
    expect(engine.state.wakeParticles, isNotEmpty);
    expect(engine.state.wakeParticles.every((p) => p.wakeIndex == 1), isTrue);
  });

  test('handleWorldTap hits treasure, creature, surface toy, boat, and steering', () {
    final engine = BoatSimEngine(seed: 9);
    const width = 1000.0;
    const height = 600.0;
    final waterlineY = height * OceanSceneryPainter.waterlineYFraction;

    // 1. Tap uncollected treasure.
    final treasure = engine.state.treasures.first;
    treasure.worldX = engine.state.distance + 180.0;
    treasure.bobPhase = 0.0;
    final tx = OceanSceneryPainter.worldToScreenX(
      treasure.worldX,
      engine.state.distance,
      width,
      engine.state.boatScreenXFrac,
    );
    final ty = OceanSceneryPainter.underwaterYFor(treasure.depthFrac, waterlineY, height);
    engine.handleWorldTap(tx / width, ty / height, width, height);
    expect(treasure.collected, isTrue);
    expect(engine.state.treasuresCollected, 1);
    expect(engine.takeSoundCues(), contains(BoatSoundCue.treasureDing));

    // 2. Tap sea creature.
    final creature = engine.state.creatures.first;
    creature.worldX = engine.state.distance - 170.0;
    creature.phase = 0.0;
    creature.depthFrac = 0.4;
    final cx = OceanSceneryPainter.worldToScreenX(
      creature.worldX,
      engine.state.distance,
      width,
      engine.state.boatScreenXFrac,
    );
    final cy = OceanSceneryPainter.underwaterYFor(creature.depthFrac, waterlineY, height);
    engine.handleWorldTap(cx / width, cy / height, width, height);
    expect(creature.spinTimer, closeTo(1.2, 0.001));
    expect(engine.takeSoundCues(), contains(BoatSoundCue.starChime));

    // 3. Tap floating surface toy.
    final toy = engine.state.surfaceToys.first;
    toy.worldX = engine.state.distance + 260.0;
    final sx = OceanSceneryPainter.worldToScreenX(
      toy.worldX,
      engine.state.distance,
      width,
      engine.state.boatScreenXFrac,
    );
    final waveY = OceanSceneryPainter.waveOffsetAt(
      sx,
      engine.state.distance,
      engine.state.elapsedTime,
    );
    final sy = waterlineY + waveY - 6.0;
    engine.handleWorldTap(sx / width, sy / height, width, height);
    expect(toy.bounceVel, closeTo(240.0, 0.01));
    expect(engine.state.splashesCount, 1);
    expect(engine.takeSoundCues(), contains(BoatSoundCue.boing));

    // 4. Tap the boat itself.
    final boatX = width * engine.state.boatScreenXFrac;
    final boatWaveY = OceanSceneryPainter.waveOffsetAt(
      boatX,
      engine.state.distance,
      engine.state.elapsedTime,
    );
    final boatY = waterlineY + boatWaveY - 18.0;
    engine.handleWorldTap(boatX / width, boatY / height, width, height);
    expect(engine.state.hornTimer, closeTo(0.85, 0.001));
    expect(engine.takeSoundCues(), contains(BoatSoundCue.boatHorn));

    // 5. Tap empty sky to steer.
    engine.handleWorldTap(0.74, 0.14, width, height);
    expect(engine.state.targetScreenXFrac, closeTo(0.74, 0.001));
    expect(engine.state.facingRight, isTrue);
    expect(engine.takeSoundCues(), contains(BoatSoundCue.starChime));
  });

  test('OceanSceneryPainter renders cleanly across all 4 moods and active events', () {
    const size = ui.Size(1024, 600);
    final engine = BoatSimEngine(seed: 12);

    // Activate every dramatic visual feature simultaneously.
    engine.triggerWhaleShow();
    engine.triggerBigWave();
    engine.triggerWaterCannon();
    engine.triggerTreasureScoop();
    engine.state.creatures.first.spinTimer = 0.8;
    engine.state.surfaceToys.first.bounceOffset = 22.0;

    for (final mood in OceanMood.values) {
      engine.state.mood = mood;
      engine.state.lanternAmount = mood == OceanMood.starryGlow ? 1.0 : 0.0;
      engine.state.moodFlashTimer = 0.25;

      // Render during scoop descent AND again during scoop ascent with caught treasure.
      for (final targetStep in <double>[0.35, 0.65]) {
        advance(engine, targetStep);
        final recorder = ui.PictureRecorder();
        final canvas = ui.Canvas(recorder, ui.Offset.zero & size);

        OceanSceneryPainter.paintBackground(canvas, size, engine.state);
        OceanSceneryPainter.paintUnderwaterAndForeground(canvas, size, engine.state);

        final picture = recorder.endRecording();
        expect(picture, isNotNull);
        picture.dispose();
      }
      engine.triggerTreasureScoop();
      engine.triggerBigWave();
      engine.triggerWhaleShow();
    }

    // Confirm shared coordinate alignment helper formula.
    expect(
      OceanSceneryPainter.worldToScreenX(100.0, 100.0, 1000.0, 0.42),
      closeTo(420.0, 0.001),
    );
    expect(
      OceanSceneryPainter.waveOffsetAt(120.0, 50.0, 1.5, bigWaveBoost: 0.5),
      isA<double>(),
    );
  });
}
