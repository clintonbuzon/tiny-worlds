import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:tiny_worlds/games/sky_pilots/engine/plane_sim_engine.dart';
import 'package:tiny_worlds/games/sky_pilots/models/plane_design.dart';
import 'package:tiny_worlds/games/sky_pilots/models/plane_world.dart';
import 'package:tiny_worlds/games/sky_pilots/painters/sky_scenery_painter.dart';

void main() {
  void advance(PlaneSimEngine engine, double seconds, {double dt = 0.02}) {
    final steps = (seconds / dt).ceil();
    for (int i = 0; i < steps; i++) {
      engine.step(dt);
    }
  }

  test('initial world state populates distinct mission targets, entities, and initialDesign', () {
    final engine = PlaneSimEngine(seed: 1);
    final state = engine.state;

    expect(state.mood, SkyMood.sunnySkies);
    expect(state.speed, PlaneSimEngine.cruiseSpeed);
    expect(state.missionTargets.length, 3);
    expect(state.missionTargets.toSet().length, 3);
    expect(state.missionFound, <bool>[false, false, false]);
    expect(state.flightCompleted, isFalse);

    expect(state.clouds.length, 6);
    expect(state.balloons.length, 3);
    expect(state.hoops.length, 4);
    expect(state.houses.length, 4);
    for (final hoop in state.hoops) {
      expect(hoop.altitudeFrac, inInclusiveRange(0.22, 0.60));
    }
    for (final target in state.missionTargets) {
      expect(state.houses.any((h) => h.kind == target), isTrue);
    }

    const customDesign = PlaneDesign(
      bodyIndex: 4,
      wingsIndex: 3,
      pilotIndex: 6,
      trailIndex: 2,
    );
    final seededEngine = PlaneSimEngine(seed: 1, initialDesign: customDesign);
    expect(seededEngine.state.planeDesign, customDesign);
  });

  test('steering climbUp, diveDown, and setAltitudeTarget clamp altitude and pitch cleanly', () {
    final engine = PlaneSimEngine(seed: 2);
    final startAlt = engine.state.targetAltitudeFrac;

    engine.climbUp();
    expect(engine.state.targetAltitudeFrac, closeTo(startAlt - 0.12, 0.0001));
    expect(engine.takeSoundCues(), contains(PlaneSoundCue.whoosh));

    engine.step(0.04);
    expect(engine.state.altitudeFrac, lessThan(startAlt));
    expect(engine.state.pitchAngle, lessThan(0.0));

    engine.setAltitudeTarget(0.01);
    expect(engine.state.targetAltitudeFrac, PlaneSimEngine.minAltitudeFrac);
    advance(engine, 1.5);
    expect(
      engine.state.altitudeFrac,
      closeTo(PlaneSimEngine.minAltitudeFrac, 0.01),
    );

    engine.diveDown();
    expect(
      engine.state.targetAltitudeFrac,
      closeTo(PlaneSimEngine.minAltitudeFrac + 0.12, 0.0001),
    );
    expect(engine.takeSoundCues(), contains(PlaneSoundCue.whoosh));

    engine.step(0.04);
    expect(engine.state.pitchAngle, greaterThan(0.0));

    engine.setAltitudeTarget(0.99);
    expect(engine.state.targetAltitudeFrac, PlaneSimEngine.maxAltitudeFrac);
    advance(engine, 1.5);
    expect(
      engine.state.altitudeFrac,
      closeTo(PlaneSimEngine.maxAltitudeFrac, 0.01),
    );
  });

  test('triggerLoop performs 360-degree loop, emits cue, and magnet-clears nearby balloon & hoop', () {
    final engine = PlaneSimEngine(seed: 3);
    final nearBalloon = engine.state.balloons.first;
    nearBalloon.worldX = engine.state.distance + 110.0;
    final nearHoop = engine.state.hoops.first;
    nearHoop.worldX = engine.state.distance + 130.0;
    nearHoop.altitudeFrac = 0.22;

    engine.triggerLoop();
    expect(engine.state.isLooping, isTrue);
    expect(engine.state.loopProgress, 0.0);
    expect(engine.state.honkTimer, closeTo(0.55, 0.001));
    expect(engine.state.popParticles, isNotEmpty);
    expect(engine.state.trailParticles, isNotEmpty);

    // Magnet assist within 160px popped balloon & cleared hoop.
    expect(nearBalloon.popped, isTrue);
    expect(nearHoop.cleared, isTrue);
    expect(engine.state.ringsCleared, 1);
    expect(engine.state.flightStars, 2);

    final cues = engine.takeSoundCues();
    expect(cues, contains(PlaneSoundCue.loop));
    expect(cues, contains(PlaneSoundCue.starChime));
    expect(cues, contains(PlaneSoundCue.ringChime));

    // Mid-loop pitch sweeps across 360 degrees.
    advance(engine, 0.45);
    expect(engine.state.isLooping, isTrue);
    expect(engine.state.loopProgress, greaterThan(0.45));
    expect(engine.state.pitchAngle, greaterThan(math.pi * 0.8));

    // Loop completes cleanly after 0.90s.
    advance(engine, 0.55);
    expect(engine.state.isLooping, isFalse);
    expect(engine.state.loopProgress, 0.0);
    expect(engine.state.pitchAngle.abs(), lessThan(0.5));
  });

  test('triggerTurbo boosts speed, spawns custom trail burst, and relaxes back to cruise', () {
    final engine = PlaneSimEngine(
      seed: 4,
      initialDesign: const PlaneDesign(trailIndex: 5),
    );

    engine.triggerTurbo();
    expect(engine.state.isTurbo, isTrue);
    expect(engine.state.turboTimer, closeTo(2.6, 0.001));
    expect(engine.state.bannerText, 'SUPERSONIC TURBO!');
    expect(engine.takeSoundCues(), contains(PlaneSoundCue.whoosh));
    expect(engine.state.trailParticles.length, greaterThanOrEqualTo(10));
    expect(
      engine.state.trailParticles.every((p) => p.trailIndex == 5),
      isTrue,
    );

    advance(engine, 0.8);
    expect(engine.state.speed, closeTo(PlaneSimEngine.turboSpeed, 1.0));
    expect(engine.state.propellerAngle, greaterThan(15.0));

    // After turbo timer expires, speed smoothly returns to cruiseSpeed.
    advance(engine, 3.0);
    expect(engine.state.isTurbo, isFalse);
    expect(engine.state.speed, closeTo(PlaneSimEngine.cruiseSpeed, 1.0));
  });

  test('Golden Sky Hoops build ringCombo, award bonus stars at 3+, and reset gently when missed', () {
    final engine = PlaneSimEngine(seed: 5);
    // Align 3 hoops right ahead at the airplane's current altitude.
    for (int i = 0; i < 3; i++) {
      engine.state.hoops[i]
        ..worldX = engine.state.distance + 60.0 + i * 110.0
        ..altitudeFrac = engine.state.altitudeFrac
        ..cleared = false;
    }
    // Place 4th hoop far out of altitude reach so it misses and recycles.
    engine.state.hoops[3]
      ..worldX = engine.state.distance + 430.0
      ..altitudeFrac = 0.64
      ..cleared = false;

    // Fly through hoop 1 -> combo 1, +1 star.
    advance(engine, 0.45);
    expect(engine.state.ringsCleared, 1);
    expect(engine.state.ringCombo, 1);
    expect(engine.state.flightStars, 1);
    expect(engine.state.bannerText, 'GOLDEN RING! ★');
    expect(engine.takeSoundCues(), contains(PlaneSoundCue.ringChime));

    // Fly through hoop 2 & 3 -> combo 3, +1 +2 = 4 total stars!
    advance(engine, 1.45);
    expect(engine.state.ringsCleared, 3);
    expect(engine.state.ringCombo, 3);
    expect(engine.state.flightStars, 4);
    expect(engine.state.bannerText, 'SKY RING x3!');
    expect(engine.takeSoundCues(), contains(PlaneSoundCue.ringChime));

    // Pass hoop 4 without hitting it -> once scrolled behind -140, combo gently resets to 0.
    advance(engine, 2.2);
    expect(engine.state.ringCombo, 0);
    expect(engine.state.hoops[3].worldX, greaterThan(engine.state.distance));
  });

  test('aimed Air-Drop HIT delivers to DropTargetHouse, checks off mission, and awards 3 stars', () {
    final engine = PlaneSimEngine(seed: 6);
    final targetKind = engine.state.missionTargets.first;
    final targetHouse =
        engine.state.houses.firstWhere((h) => h.kind == targetKind);

    // Move target house right into the sweet spot of the drop-aim lead window!
    for (final h in engine.state.houses) {
      h.worldX = h == targetHouse
          ? engine.state.distance + 115.0
          : engine.state.distance + 950.0;
    }
    engine.step(0.02);
    expect(engine.state.dropAlignedBelow, isTrue);

    engine.triggerAirDrop();
    expect(engine.state.parcels.length, 1);
    expect(engine.takeSoundCues(), contains(PlaneSoundCue.dropParcel));

    // Step until parcel descends from 0.44 to groundYFraction - 0.04 (0.74) (~1.25s).
    advance(engine, 1.40);
    expect(targetHouse.delivered, isTrue);
    expect(targetHouse.bounceTimer, greaterThan(0.0));
    expect(engine.state.deliveriesCount, 1);
    expect(engine.state.flightStars, 3);
    expect(engine.state.missionFound.first, isTrue);
    expect(
      engine.state.bannerText,
      'DELIVERED TO ${targetKind.displayName}! ★★★',
    );
    final cues = engine.takeSoundCues();
    expect(cues, contains(PlaneSoundCue.starChime));
    expect(cues, contains(PlaneSoundCue.landingFanfare));
  });

  test('aimed Air-Drop MISS turns parcel into giggling floating balloon and cleans up off top', () {
    final engine = PlaneSimEngine(seed: 7);
    // Move all houses far away so the parcel lands on open valley meadow.
    for (final h in engine.state.houses) {
      h.worldX = engine.state.distance + 1200.0;
    }
    engine.step(0.02);
    expect(engine.state.dropAlignedBelow, isFalse);

    engine.triggerAirDrop();
    engine.takeSoundCues();
    expect(engine.state.parcels.length, 1);

    // Let parcel reach the ground and turn into a silly balloon.
    advance(engine, 1.40);
    expect(engine.state.deliveriesCount, 0);
    expect(engine.state.sillyBalloonsCount, 1);
    expect(engine.state.bannerText, 'BOING! SILLY BALLOON!');
    expect(engine.takeSoundCues(), contains(PlaneSoundCue.boing));
    expect(engine.state.parcels.length, 1);
    final balloonParcel = engine.state.parcels.first;
    expect(balloonParcel.turnedIntoBalloon, isTrue);
    expect(balloonParcel.vy, lessThan(0.0));

    final yAfterBounce = balloonParcel.screenYFrac;
    advance(engine, 0.50);
    expect(balloonParcel.screenYFrac, lessThan(yAfterBounce));

    // Continue floating until it rises cleanly past -0.10 and gets removed.
    advance(engine, 5.0);
    expect(engine.state.parcels, isEmpty);
  });

  test('completing all 3 mission deliveries triggers Airshow Hero finale and startNewFlight resets cleanly', () {
    const customDesign = PlaneDesign(
      bodyIndex: 7,
      wingsIndex: 4,
      pilotIndex: 2,
      trailIndex: 1,
    );
    final engine = PlaneSimEngine(seed: 42, initialDesign: customDesign);
    engine.cycleSkyMood(); // sunsetClouds
    final preservedMood = engine.state.mood;
    final originalTargets =
        List<DropTargetKind>.from(engine.state.missionTargets);

    // Move hoops away so only deliveries affect flightStars deterministically.
    for (final hoop in engine.state.hoops) {
      hoop.altitudeFrac = 0.65;
    }
    engine.setAltitudeTarget(0.40);

    for (int i = 0; i < 3; i++) {
      final kind = originalTargets[i];
      // Ensure a fresh undelivered house of `kind` is positioned at the drop landing zone.
      final house = engine.state.houses[i]
        ..kind = kind
        ..delivered = false
        ..bounceTimer = 0.0
        ..worldX = engine.state.distance + 108.0;
      for (final other in engine.state.houses) {
        if (other != house) {
          other.worldX = engine.state.distance + 1100.0;
        }
      }
      engine.takeSoundCues();
      engine.triggerAirDrop();
      advance(engine, 1.45);
      expect(engine.state.missionFound[i], isTrue);
    }

    expect(engine.state.missionFound, <bool>[true, true, true]);
    expect(engine.state.flightCompleted, isTrue);
    expect(engine.state.flightsCompletedCount, 1);
    expect(engine.state.deliveriesCount, 3);
    // 3 deliveries * 3 stars + 3 finale bonus stars = 12 stars!
    expect(engine.state.flightStars, 12);
    expect(engine.state.bannerText, 'AIRSHOW HERO! ★★★');
    final finaleCues = engine.takeSoundCues();
    expect(finaleCues, contains(PlaneSoundCue.fireworkPop));
    expect(finaleCues, contains(PlaneSoundCue.landingFanfare));

    // startNewFlight resets counters and mission while preserving planeDesign & mood!
    engine.startNewFlight();
    expect(engine.state.planeDesign, customDesign);
    expect(engine.state.mood, preservedMood);
    expect(engine.state.flightCompleted, isFalse);
    expect(engine.state.flightsCompletedCount, 1);
    expect(engine.state.deliveriesCount, 0);
    expect(engine.state.ringsCleared, 0);
    expect(engine.state.ringCombo, 0);
    expect(engine.state.flightStars, 0);
    expect(engine.state.missionTargets.length, 3);
    expect(engine.state.missionTargets.toSet().length, 3);
    expect(engine.state.missionFound, <bool>[false, false, false]);
    expect(engine.state.bannerText, 'NEW SKY ADVENTURE!');
    expect(engine.takeSoundCues(), contains(PlaneSoundCue.colorMagic));
    expect(engine.state.houses.length, 4);
    expect(engine.state.houses.every((h) => !h.delivered), isTrue);
  });

  test('cycleSkyMood cycles all 4 moods and animates headlightAmount in starryAurora', () {
    final engine = PlaneSimEngine(seed: 8);
    expect(engine.state.mood, SkyMood.sunnySkies);
    expect(engine.state.headlightAmount, 0.0);

    engine.cycleSkyMood();
    expect(engine.state.mood, SkyMood.sunsetClouds);
    expect(engine.state.moodFlashTimer, closeTo(0.55, 0.001));
    expect(engine.takeSoundCues(), contains(PlaneSoundCue.colorMagic));

    engine.cycleSkyMood();
    expect(engine.state.mood, SkyMood.rainbowStorm);

    engine.cycleSkyMood();
    expect(engine.state.mood, SkyMood.starryAurora);
    advance(engine, 1.3);
    expect(engine.state.headlightAmount, greaterThan(0.9));

    engine.cycleSkyMood();
    expect(engine.state.mood, SkyMood.sunnySkies);
    advance(engine, 1.4);
    expect(engine.state.headlightAmount, lessThan(0.1));
  });

  test('setPlaneDesign updates design, emits colorMagic, and switches trailIndex', () {
    final engine = PlaneSimEngine(seed: 9);
    const design = PlaneDesign(
      bodyIndex: 9,
      wingsIndex: 8,
      pilotIndex: 7,
      trailIndex: 3,
    );

    engine.setPlaneDesign(design);
    expect(engine.state.planeDesign, design);
    expect(engine.state.bannerText, 'NEW PLANE READY!');
    expect(engine.state.popParticles, isNotEmpty);
    expect(engine.takeSoundCues(), contains(PlaneSoundCue.colorMagic));

    engine.state.trailParticles.clear();
    advance(engine, 0.25);
    expect(engine.state.trailParticles, isNotEmpty);
    expect(engine.state.trailParticles.every((p) => p.trailIndex == 3), isTrue);
  });

  test('handleWorldTap hits balloon, silly parcel-balloon, cloud, airplane, and empty sky steering', () {
    final engine = PlaneSimEngine(seed: 10);
    const width = 1000.0;
    const height = 600.0;

    // 1. Tap unpopped hot-air balloon.
    final balloon = engine.state.balloons.first;
    balloon
      ..worldX = engine.state.distance + 240.0
      ..altitudeFrac = 0.30
      ..bobPhase = 0.0;
    final bx = SkySceneryPainter.worldToScreenX(
      balloon.worldX,
      engine.state.distance,
      width,
    );
    final by = balloon.altitudeFrac * height;
    engine.handleWorldTap(bx / width, by / height, width, height);
    expect(balloon.popped, isTrue);
    expect(engine.state.flightStars, 1);
    expect(engine.takeSoundCues(), contains(PlaneSoundCue.starChime));

    // 2. Tap silly floating parcel-balloon.
    final sillyParcel = ParachuteParcel(
      id: 999,
      worldX: engine.state.distance + 410.0,
      screenYFrac: 0.48,
      vx: 0.0,
      vy: -0.18,
      colorArgb: 0xFFFF5E7E,
      swayPhase: 0.0,
      turnedIntoBalloon: true,
    );
    engine.state.parcels.add(sillyParcel);
    final px = SkySceneryPainter.worldToScreenX(
      sillyParcel.worldX,
      engine.state.distance,
      width,
    );
    final py = sillyParcel.screenYFrac * height;
    engine.handleWorldTap(px / width, py / height, width, height);
    expect(sillyParcel.popped, isTrue);
    expect(engine.state.flightStars, 2);
    expect(engine.takeSoundCues(), contains(PlaneSoundCue.starChime));

    // 3. Tap fluffy cloud.
    final cloud = engine.state.clouds.first;
    cloud
      ..worldX = engine.state.distance - 140.0
      ..altitudeFrac = 0.22;
    final cx = SkySceneryPainter.worldToScreenX(
      cloud.worldX,
      engine.state.distance,
      width,
    );
    final cy = cloud.altitudeFrac * height;
    engine.handleWorldTap(cx / width, cy / height, width, height);
    expect(cloud.puffTimer, closeTo(0.8, 0.001));
    expect(engine.takeSoundCues(), contains(PlaneSoundCue.boing));

    // 4. Tap airplane itself.
    engine.handleWorldTap(
      PlaneSimEngine.planeScreenXFraction,
      engine.state.altitudeFrac,
      width,
      height,
    );
    expect(engine.state.honkTimer, closeTo(0.7, 0.001));
    expect(engine.takeSoundCues(), contains(PlaneSoundCue.loop));

    // 5. Tap empty sky to steer airplane altitude smoothly.
    final prevPopCount = engine.state.popParticles.length;
    engine.handleWorldTap(0.86, 0.58, width, height);
    expect(engine.state.targetAltitudeFrac, closeTo(0.58, 0.001));
    expect(engine.state.popParticles.length, greaterThan(prevPopCount));
  });

  test('SkySceneryPainter smoke renders all 4 moods, 5 houses, parcels, aim guide, banner, and icons', () {
    const size = ui.Size(1024, 600);
    final engine = PlaneSimEngine(seed: 12);

    // Ensure all 5 DropTargetKinds are placed in view, with both mission target & bouncing delivered states.
    engine.state.houses
      ..clear()
      ..addAll(<DropTargetHouse>[
        DropTargetHouse(
          id: 1,
          kind: DropTargetKind.redBarn,
          worldX: engine.state.distance + 80.0,
        ),
        DropTargetHouse(
          id: 2,
          kind: DropTargetKind.lighthouse,
          worldX: engine.state.distance + 190.0,
          delivered: true,
          bounceTimer: 0.75,
        ),
        DropTargetHouse(
          id: 3,
          kind: DropTargetKind.castleTower,
          worldX: engine.state.distance + 310.0,
        ),
        DropTargetHouse(
          id: 4,
          kind: DropTargetKind.circusTent,
          worldX: engine.state.distance + 430.0,
        ),
        DropTargetHouse(
          id: 5,
          kind: DropTargetKind.treehouse,
          worldX: engine.state.distance + 550.0,
        ),
      ]);
    engine.state.missionTargets = <DropTargetKind>[
      DropTargetKind.redBarn,
      DropTargetKind.castleTower,
      DropTargetKind.treehouse,
    ];
    engine.state.missionFound = <bool>[false, false, false];

    // Add both an active parachute parcel AND a silly giggling floating balloon!
    engine.state.parcels.addAll(<ParachuteParcel>[
      ParachuteParcel(
        id: 101,
        worldX: engine.state.distance + 120.0,
        screenYFrac: 0.54,
        vx: 65.0,
        vy: 0.24,
        colorArgb: 0xFFFF5E7E,
        swayPhase: 0.6,
      ),
      ParachuteParcel(
        id: 102,
        worldX: engine.state.distance + 260.0,
        screenYFrac: 0.36,
        vx: 10.0,
        vy: -0.18,
        colorArgb: 0xFF39B5FF,
        swayPhase: 1.4,
        turnedIntoBalloon: true,
      ),
    ]);

    // Puff a cloud and spawn pop particles.
    engine.state.clouds.first
      ..worldX = engine.state.distance + 200.0
      ..puffTimer = 0.6;
    engine.triggerLoop();
    engine.state.dropAlignedBelow = true;
    engine.state.flightCompleted = true;

    for (final mood in SkyMood.values) {
      engine.state.mood = mood;
      engine.state.headlightAmount = mood == SkyMood.starryAurora ? 1.0 : 0.0;
      engine.state.moodFlashTimer = 0.35;

      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder, ui.Offset.zero & size);
      SkySceneryPainter.paintBackground(canvas, size, engine.state);
      SkySceneryPainter.paintForeground(canvas, size, engine.state);
      final picture = recorder.endRecording();
      expect(picture, isNotNull);
      picture.dispose();
    }

    // Also smoke test with dropAlignedBelow = false & flightCompleted = false.
    engine.state.dropAlignedBelow = false;
    engine.state.flightCompleted = false;
    final recorder2 = ui.PictureRecorder();
    final canvas2 = ui.Canvas(recorder2, ui.Offset.zero & size);
    SkySceneryPainter.paintBackground(canvas2, size, engine.state);
    SkySceneryPainter.paintForeground(canvas2, size, engine.state);
    final picture2 = recorder2.endRecording();
    expect(picture2, isNotNull);
    picture2.dispose();

    // Smoke test paintHouseIcon across all 5 DropTargetKinds.
    for (final kind in DropTargetKind.values) {
      final iconRecorder = ui.PictureRecorder();
      final iconCanvas =
          ui.Canvas(iconRecorder, const ui.Rect.fromLTWH(0, 0, 32, 32));
      SkySceneryPainter.paintHouseIcon(
        iconCanvas,
        const ui.Size(32, 32),
        kind,
      );
      final iconPic = iconRecorder.endRecording();
      expect(iconPic, isNotNull);
      iconPic.dispose();
    }

    // Confirm shared geometry constants & worldToScreenX match between engine and painter.
    expect(
      SkySceneryPainter.planeScreenXFraction,
      PlaneSimEngine.planeScreenXFraction,
    );
    expect(
      SkySceneryPainter.groundYFraction,
      PlaneSimEngine.groundYFraction,
    );
    expect(
      SkySceneryPainter.worldToScreenX(250.0, 250.0, 1000.0),
      closeTo(320.0, 0.001),
    );
    expect(
      PlaneSimEngine.worldToScreenX(250.0, 250.0, 1000.0),
      closeTo(320.0, 0.001),
    );
  });
}
