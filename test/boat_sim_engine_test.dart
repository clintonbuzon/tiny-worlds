import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tiny_worlds/core/audio/sound_manager.dart';
import 'package:tiny_worlds/core/storage/progress_store.dart';
import 'package:tiny_worlds/games/ocean_boats/engine/boat_sim_engine.dart';
import 'package:tiny_worlds/games/ocean_boats/models/boat_design.dart';
import 'package:tiny_worlds/games/ocean_boats/models/boat_world.dart';
import 'package:tiny_worlds/games/ocean_boats/ocean_boats_game.dart';
import 'package:tiny_worlds/games/ocean_boats/painters/ocean_scenery_painter.dart';
import 'package:tiny_worlds/games/ocean_boats/ui/boat_game_screen.dart';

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
    expect(state.questTargets.length, 3);
    expect(state.questTargets.toSet().length, 3);
    expect(state.questFound, <bool>[false, false, false]);
    expect(state.questCompleted, isFalse);

    const customDesign = BoatDesign(
      hullIndex: 2,
      sailIndex: 1,
      captainIndex: 3,
      wakeIndex: 4,
    );
    final seededEngine = BoatSimEngine(seed: 1, initialDesign: customDesign);
    expect(seededEngine.state.boatDesign, customDesign);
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

  test('triggerTreasureScoop catches aligned treasure and reels up silly catch when unaligned', () {
    final engine = BoatSimEngine(seed: 4);
    final questKind = engine.state.questTargets.first;
    final nearTreasure = engine.state.treasures.firstWhere((t) => t.kind == questKind);
    // Move all other treasures far away so alignment and targeting are deterministic.
    for (final t in engine.state.treasures) {
      t.worldX = t == nearTreasure
          ? engine.state.distance + 40.0
          : engine.state.distance + 950.0;
    }
    engine.step(0.02);
    expect(engine.state.treasureAlignedBelow, isTrue);

    engine.triggerTreasureScoop();
    expect(engine.state.scoopLine.active, isTrue);
    expect(engine.state.scoopLine.caughtKind, questKind);
    expect(engine.state.scoopLine.caughtSilly, isNull);
    expect(engine.takeSoundCues(), contains(BoatSoundCue.boing));

    // Descend partway before grab.
    advance(engine, 0.35);
    expect(engine.state.scoopLine.hasGrabbed, isFalse);
    expect(engine.state.scoopLine.depthProgress, greaterThan(0.3));

    // Past 45% grabs treasure, checks off quest slot, spawns replacement, and emits cues.
    advance(engine, 0.55);
    expect(engine.state.scoopLine.hasGrabbed, isTrue);
    expect(engine.state.treasuresCollected, 1);
    expect(engine.state.sillyCatchesCount, 0);
    expect(engine.state.questFound.first, isTrue);
    expect(engine.state.bannerText, 'FOUND ${questKind.displayName}!');
    final cues = engine.takeSoundCues();
    expect(cues, contains(BoatSoundCue.treasureDing));
    expect(cues, contains(BoatSoundCue.landingFanfare));
    expect(engine.state.treasures.where((t) => !t.collected).length, greaterThanOrEqualTo(5));

    // Finish reeling back up.
    advance(engine, 0.85);
    expect(engine.state.scoopLine.active, isFalse);

    // Move all treasures far away so scoop misses and reels up a silly catch.
    for (final t in engine.state.treasures) {
      t.worldX = engine.state.distance + 950.0;
    }
    engine.step(0.02);
    expect(engine.state.treasureAlignedBelow, isFalse);

    engine.triggerTreasureScoop();
    expect(engine.state.scoopLine.active, isTrue);
    expect(engine.state.scoopLine.caughtKind, isNull);
    expect(engine.state.scoopLine.caughtSilly, isNotNull);
    expect(engine.state.scoopLine.targetDepthFrac, closeTo(0.62, 0.001));
    final firstSilly = engine.state.scoopLine.caughtSilly!;

    // Double-tap while active resolves first silly catch cleanly without awarding treasure.
    engine.triggerTreasureScoop();
    expect(engine.state.sillyCatchesCount, 1);
    expect(engine.state.treasuresCollected, 1);
    expect(engine.takeSoundCues(), contains(BoatSoundCue.boing));

    advance(engine, 0.90);
    expect(engine.state.scoopLine.hasGrabbed, isTrue);
    expect(engine.state.sillyCatchesCount, 2);
    expect(engine.state.treasuresCollected, 1);
    expect(engine.state.bannerText, startsWith('HAHA! '));
    expect(
      SillyCatchKind.values.map((k) => 'HAHA! ${k.displayName}'),
      contains(engine.state.bannerText),
    );
    expect(firstSilly.displayName, isNotEmpty);

    advance(engine, 0.90);
    expect(engine.state.scoopLine.active, isFalse);
    expect(engine.state.scoopLine.caughtSilly, isNull);
  });

  test('completing all 3 questTargets triggers whale finale and startNewQuest preserves boatDesign', () {
    const customDesign = BoatDesign(
      hullIndex: 4,
      sailIndex: 2,
      captainIndex: 6,
      wakeIndex: 3,
    );
    final engine = BoatSimEngine(seed: 42, initialDesign: customDesign);
    final originalTargets = List<TreasureKind>.from(engine.state.questTargets);
    expect(originalTargets.length, 3);
    expect(originalTargets.toSet().length, 3);

    const width = 1000.0;
    const height = 600.0;
    final waterlineY = height * OceanSceneryPainter.waterlineYFraction;

    // Collect targets 0 and 1 via direct tap to verify handleWorldTap quest tracking.
    for (int i = 0; i < 2; i++) {
      final kind = originalTargets[i];
      final target = engine.state.treasures.firstWhere(
        (t) => !t.collected && t.kind == kind,
      );
      target.worldX = engine.state.distance + 170.0;
      target.bobPhase = 0.0;
      final tx = OceanSceneryPainter.worldToScreenX(
        target.worldX,
        engine.state.distance,
        width,
        engine.state.boatScreenXFrac,
      );
      final ty = OceanSceneryPainter.underwaterYFor(
        target.depthFrac,
        waterlineY,
        height,
      );
      engine.handleWorldTap(tx / width, ty / height, width, height);
      expect(engine.state.questFound[i], isTrue);
      expect(engine.state.questCompleted, isFalse);
    }

    // Collect final target via aimed scoop.
    final lastKind = originalTargets[2];
    UnderwaterTreasure? lastTarget;
    for (final t in engine.state.treasures) {
      if (!t.collected && t.kind == lastKind) {
        lastTarget = t;
        break;
      }
    }
    if (lastTarget == null) {
      lastTarget = UnderwaterTreasure(
        id: 9999,
        kind: lastKind,
        worldX: engine.state.distance,
        depthFrac: 0.55,
        bobPhase: 0.0,
        shimmerPhase: 0.0,
      );
      engine.state.treasures.add(lastTarget);
    } else {
      lastTarget.worldX = engine.state.distance + 15.0;
    }
    for (final t in engine.state.treasures) {
      if (t != lastTarget) {
        t.worldX = engine.state.distance + 900.0;
      }
    }
    engine.takeSoundCues();
    engine.triggerTreasureScoop();
    advance(engine, 0.90);

    expect(engine.state.questFound, <bool>[true, true, true]);
    expect(engine.state.questCompleted, isTrue);
    expect(engine.state.questsCompletedCount, 1);
    expect(engine.state.whaleEvent.active, isTrue);
    expect(engine.state.bannerText, 'TREASURE MAP COMPLETE! ★★★');
    expect(engine.takeSoundCues(), contains(BoatSoundCue.landingFanfare));

    // Reset with startNewQuest() and confirm boatDesign is preserved and 2+ targets spawn ahead.
    final startDist = engine.state.distance;
    engine.startNewQuest();
    expect(engine.state.boatDesign, customDesign);
    expect(engine.state.questCompleted, isFalse);
    expect(engine.state.questFound, <bool>[false, false, false]);
    expect(engine.state.questTargets.length, 3);
    expect(engine.state.questTargets.toSet().length, 3);
    expect(engine.state.bannerText, 'NEW TREASURE MAP!');
    expect(engine.takeSoundCues(), contains(BoatSoundCue.colorMagic));

    final aheadTargets = engine.state.treasures.where(
      (t) =>
          !t.collected &&
          engine.state.questTargets.contains(t.kind) &&
          t.worldX >= startDist + 160.0 &&
          t.worldX <= startDist + 480.0,
    );
    expect(aheadTargets.length, greaterThanOrEqualTo(2));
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

    // Paint aligned sonar beam (with and without an aligned treasure) and all 3 silly catches.
    engine.state.treasureAlignedBelow = true;
    engine.state.treasures.first.worldX = engine.state.distance + 20.0;
    for (final silly in SillyCatchKind.values) {
      engine.state.scoopLine
        ..active = true
        ..hasGrabbed = true
        ..progress = 0.68
        ..depthProgress = 0.58
        ..targetDepthFrac = 0.62
        ..caughtKind = null
        ..caughtSilly = silly;
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder, ui.Offset.zero & size);
      OceanSceneryPainter.paintBackground(canvas, size, engine.state);
      OceanSceneryPainter.paintUnderwaterAndForeground(canvas, size, engine.state);
      for (final kind in TreasureKind.values) {
        OceanSceneryPainter.paintTreasureIcon(
          canvas,
          const ui.Offset(24, 24),
          kind,
          scale: 0.5,
        );
      }
      final picture = recorder.endRecording();
      expect(picture, isNotNull);
      picture.dispose();
    }

    // Also render sonar beam ring fallback when flag is true with treasures far away.
    for (final t in engine.state.treasures) {
      t.worldX = engine.state.distance + 950.0;
    }
    engine.state.treasureAlignedBelow = true;
    final fallbackRecorder = ui.PictureRecorder();
    final fallbackCanvas = ui.Canvas(fallbackRecorder, ui.Offset.zero & size);
    OceanSceneryPainter.paintBackground(fallbackCanvas, size, engine.state);
    OceanSceneryPainter.paintUnderwaterAndForeground(fallbackCanvas, size, engine.state);
    final fallbackPicture = fallbackRecorder.endRecording();
    expect(fallbackPicture, isNotNull);
    fallbackPicture.dispose();
  });

  testWidgets('BoatGameScreen renders quest strip, finale card, and persists progress cleanly at 400x720', (tester) async {
    tester.view.physicalSize = const ui.Size(400, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final sound = SoundManager(enabled: false);
    addTearDown(sound.dispose);
    final engine = BoatSimEngine(seed: 101);
    final progress = TinyWorldsProgress.inMemory();

    await tester.pumpWidget(
      MaterialApp(
        home: BoatGameScreen(
          soundManager: sound,
          engine: engine,
          progress: progress,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));

    // Quest strip renders cleanly below top bar with zero overflow.
    expect(find.byKey(const ValueKey('boat-quest-strip')), findsOneWidget);
    expect(find.byKey(const ValueKey('boat-finale-card')), findsNothing);
    expect(tester.takeException(), isNull);

    // Collect all 3 quest targets to trigger finale card and persistence sync.
    final targets = List<TreasureKind>.from(engine.state.questTargets);
    for (final kind in targets) {
      final matching = engine.state.treasures.where(
        (t) => !t.collected && t.kind == kind,
      );
      final target = matching.isNotEmpty
          ? matching.first
          : (UnderwaterTreasure(
              id: 5000 + kind.index,
              kind: kind,
              worldX: engine.state.distance,
              depthFrac: 0.5,
              bobPhase: 0.0,
              shimmerPhase: 0.0,
            ));
      if (matching.isEmpty) {
        engine.state.treasures.add(target);
      }
      for (final t in engine.state.treasures) {
        t.worldX = t == target
            ? engine.state.distance + 10.0
            : engine.state.distance + 950.0;
      }
      engine.triggerTreasureScoop();
      advance(engine, 0.90);
    }

    await tester.pump(const Duration(milliseconds: 80));
    expect(engine.state.questCompleted, isTrue);
    expect(find.byKey(const ValueKey('boat-finale-card')), findsOneWidget);
    expect(find.text('YAY! MAP COMPLETE!'), findsOneWidget);
    expect(find.byKey(const ValueKey('btn-boat-new-quest')), findsOneWidget);
    expect(progress.boatQuestsCompleted, 1);
    expect(progress.totalStars, engine.state.treasuresCollected + 3);
    expect(tester.takeException(), isNull);

    // Tap NEW TREASURE MAP! button and verify clean quest reset.
    await tester.tap(find.byKey(const ValueKey('btn-boat-new-quest')));
    await tester.pump(const Duration(milliseconds: 60));

    expect(engine.state.questCompleted, isFalse);
    expect(engine.state.questFound, <bool>[false, false, false]);
    expect(find.byKey(const ValueKey('boat-finale-card')), findsNothing);
    expect(find.byKey(const ValueKey('boat-quest-strip')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('OceanBoatsGame forwards progress store and renders cleanly at 400x720', (tester) async {
    tester.view.physicalSize = const ui.Size(400, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final sound = SoundManager(enabled: false);
    addTearDown(sound.dispose);
    const savedDesign = BoatDesign(
      hullIndex: 3,
      sailIndex: 2,
      captainIndex: 4,
      wakeIndex: 1,
    );
    final progress = TinyWorldsProgress.inMemory()..saveBoatDesign(savedDesign);

    await tester.pumpWidget(
      MaterialApp(
        home: OceanBoatsGame(
          soundManager: sound,
          progress: progress,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byKey(const ValueKey('boat-quest-strip')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
