import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tiny_worlds/core/audio/sound_manager.dart';
import 'package:tiny_worlds/core/storage/progress_store.dart';
import 'package:tiny_worlds/games/choo_choo/engine/choo_choo_sim_engine.dart';
import 'package:tiny_worlds/games/choo_choo/models/train_design.dart';
import 'package:tiny_worlds/games/choo_choo/models/train_world.dart';
import 'package:tiny_worlds/games/choo_choo/ui/choo_choo_game_screen.dart';

void main() {
  void advance(ChooChooSimEngine engine, double seconds, {double dt = 0.02}) {
    final steps = (seconds / dt).ceil();
    for (int i = 0; i < steps; i++) {
      engine.step(dt);
    }
  }

  test('throttle transitions Go -> Turbo -> Stop and updates speed smoothly', () {
    final engine = ChooChooSimEngine(seed: 10);
    expect(engine.state.speedMode, TrainSpeedMode.stopped);
    expect(engine.state.speed, 0.0);

    // Stopped -> Cruising.
    engine.triggerGoOrTurbo();
    expect(engine.state.speedMode, TrainSpeedMode.cruising);
    expect(engine.takeSoundCues(), contains(TrainSoundCue.whistle));
    advance(engine, 1.2);
    expect(engine.state.speed, closeTo(ChooChooSimEngine.cruiseSpeed, 0.5));
    expect(engine.state.distance, greaterThan(100.0));
    expect(engine.state.wheelAngle, greaterThan(0.0));

    // Cruising -> Turbo.
    engine.triggerGoOrTurbo();
    expect(engine.state.speedMode, TrainSpeedMode.turbo);
    expect(engine.state.turboGlowTimer, greaterThan(0.5));
    expect(engine.takeSoundCues(), contains(TrainSoundCue.whistle));
    advance(engine, 1.0);
    expect(engine.state.speed, closeTo(ChooChooSimEngine.turboSpeed, 0.5));

    // Turbo tap refreshes glow and emits chug.
    advance(engine, 0.6);
    final beforeRefresh = engine.state.turboGlowTimer;
    engine.triggerGoOrTurbo();
    expect(engine.state.turboGlowTimer, greaterThan(beforeRefresh));
    expect(engine.takeSoundCues(), contains(TrainSoundCue.chug));

    // Stop gently brakes back to zero.
    engine.triggerStop();
    expect(engine.state.speedMode, TrainSpeedMode.stopped);
    advance(engine, 0.3);
    expect(engine.state.speed, greaterThan(0.0));
    expect(engine.state.speed, lessThan(ChooChooSimEngine.turboSpeed));
    advance(engine, 2.0);
    expect(engine.state.speed, 0.0);
  });

  test('wave-ripple triggerJump lifts engine first, then Car 1, then Car 2, and pops overhead balloons', () {
    final engine = ChooChooSimEngine(seed: 22);
    engine.state.balloons.clear();
    engine.state.balloons.add(
      TrackBalloon(
        worldX: engine.state.distance + 60.0,
        heightAboveRail: 150.0,
        colorArgb: 0xFFFF6B6B,
        bobPhase: 0.0,
      ),
    );

    engine.triggerJump();
    expect(engine.takeSoundCues(), contains(TrainSoundCue.boing));

    // At 0.04s: engine is rising, both cars still grounded.
    advance(engine, 0.04);
    expect(engine.state.engineHopOffset, greaterThan(0.0));
    expect(engine.state.carHopOffsets[0], 0.0);
    expect(engine.state.carHopOffsets[1], 0.0);

    // At ~0.12s: engine and Car 1 are aloft, Car 2 still grounded.
    advance(engine, 0.08);
    expect(engine.state.engineHopOffset, greaterThan(0.0));
    expect(engine.state.carHopOffsets[0], greaterThan(0.0));
    expect(engine.state.carHopOffsets[1], 0.0);

    // At ~0.24s: Car 2 has joined the domino wave jump!
    advance(engine, 0.12);
    expect(engine.state.carHopOffsets[1], greaterThan(0.0));
    expect(engine.state.balloonsPopped, 1);
    expect(engine.takeSoundCues(), contains(TrainSoundCue.starChime));

    // Settles smoothly back onto the rails.
    advance(engine, 1.0);
    expect(engine.state.engineHopOffset, 0.0);
    expect(engine.state.carHopOffsets[0], 0.0);
    expect(engine.state.carHopOffsets[1], 0.0);
  });

  test('triggerWhistle emits whistle cue and spawns smoke puffs matching trainDesign smokeIndex', () {
    final engine = ChooChooSimEngine(seed: 33);
    const customDesign = TrainDesign(
      engineIndex: 2,
      carIndex: 4,
      wheelsIndex: 1,
      smokeIndex: 3,
    );
    engine.setTrainDesign(customDesign);
    engine.takeSoundCues();
    engine.state.smokePuffs.clear();

    engine.triggerWhistle();
    expect(engine.state.whistleTimer, closeTo(0.55, 0.001));
    expect(engine.takeSoundCues(), contains(TrainSoundCue.whistle));
    expect(engine.state.smokePuffs.length, 10);
    expect(
      engine.state.smokePuffs.every((p) => p.smokeIndex == customDesign.smokeIndex),
      isTrue,
    );
  });

  test('triggerBalloonShower spawns 7 balloons and emits fireworkPop', () {
    final engine = ChooChooSimEngine(seed: 44);
    final beforeCount = engine.state.balloons.length;

    engine.triggerBalloonShower();
    expect(engine.state.balloons.length - beforeCount, 7);
    expect(engine.takeSoundCues(), contains(TrainSoundCue.fireworkPop));
  });

  test('cycleBiome cycles cleanly through all four biomes', () {
    final engine = ChooChooSimEngine(seed: 55);
    expect(engine.state.biome, TrainBiome.sunnyMeadow);

    engine.cycleBiome();
    expect(engine.state.biome, TrainBiome.beachBoardwalk);
    expect(engine.state.biomeFlashTimer, greaterThan(0.0));
    expect(engine.state.bannerText, isNotNull);
    expect(engine.takeSoundCues(), contains(TrainSoundCue.colorMagic));

    engine.cycleBiome();
    expect(engine.state.biome, TrainBiome.snowyMountain);

    engine.cycleBiome();
    expect(engine.state.biome, TrainBiome.starryNight);

    engine.cycleBiome();
    expect(engine.state.biome, TrainBiome.sunnyMeadow);
  });

  test('station animal boards when stopping at the station', () {
    final engine = ChooChooSimEngine(seed: 66);
    final station = engine.state.nextStation!;
    final waitingAnimal = station.waitingAnimal;
    final initialPassengers = engine.state.passengers.length;

    // Move right up to the station and brake gently to stop.
    engine.state.distance = station.worldX - 40.0;
    engine.state.speed = 10.0;
    engine.state.speedMode = TrainSpeedMode.stopped;

    advance(engine, 0.04);
    expect(station.bellRung, isTrue);
    expect(station.boarded, isTrue);
    expect(engine.state.boardingAnim, isNotNull);
    expect(engine.takeSoundCues(), contains(TrainSoundCue.stationBell));

    // Finish boarding animation leap.
    advance(engine, 1.0);
    expect(engine.state.boardingAnim, isNull);
    expect(engine.state.passengers.length, initialPassengers + 1);
    expect(engine.state.passengers.last, waitingAnimal);
    expect(engine.state.bannerText, contains(waitingAnimal.displayName.toUpperCase()));
    expect(engine.takeSoundCues(), contains(TrainSoundCue.landingFanfare));
  });

  test('station animal boards when tapped directly', () {
    final engine = ChooChooSimEngine(seed: 77);
    final station = engine.state.nextStation!;
    final waitingAnimal = station.waitingAnimal;
    const width = 1000.0;
    const height = 600.0;

    // Bring station onto screen and tap directly on the waiting animal.
    engine.state.distance = station.worldX - 180.0;
    engine.state.balloons.clear();
    final sx = ChooChooSimEngine.worldToScreenX(
      station.worldX,
      engine.state.distance,
      width,
    );
    final normX = sx / width;
    final normY = (height * ChooChooSimEngine.railYFraction - 46.0) / height;

    engine.handleWorldTap(normX, normY, width, height);
    expect(station.boarded, isTrue);
    expect(engine.state.boardingAnim, isNotNull);

    advance(engine, 1.0);
    expect(engine.state.passengers.last, waitingAnimal);
    expect(engine.takeSoundCues(), contains(TrainSoundCue.landingFanfare));
  });

  test('entering a tunnel activates inTunnel and ramps up headlightAmount', () {
    final engine = ChooChooSimEngine(seed: 88);
    expect(engine.state.inTunnel, isFalse);
    expect(engine.state.headlightAmount, 0.0);

    final tunnel = engine.state.tunnels.first;
    engine.state.distance = (tunnel.startX + tunnel.endX) * 0.5;
    advance(engine, 0.8);

    expect(engine.state.inTunnel, isTrue);
    expect(engine.state.headlightAmount, greaterThan(0.8));

    // Leaving tunnel in daytime smoothly dims headlight back down.
    engine.state.distance = tunnel.endX + 200.0;
    advance(engine, 1.2);
    expect(engine.state.inTunnel, isFalse);
    expect(engine.state.headlightAmount, lessThan(0.2));
  });

  test('setTrainDesign updates state.trainDesign and emits colorMagic', () {
    final engine = ChooChooSimEngine(seed: 99);
    const updated = TrainDesign(
      engineIndex: 5,
      carIndex: 7,
      wheelsIndex: 8,
      smokeIndex: 9,
    );

    engine.setTrainDesign(updated);
    expect(engine.state.trainDesign, updated);
    expect(engine.state.biomeFlashTimer, greaterThan(0.0));
    expect(engine.state.popParticles, isNotEmpty);
    expect(engine.takeSoundCues(), contains(TrainSoundCue.colorMagic));
  });

  test('station spacing and initial leg produce rides over 10 seconds at cruise speed', () {
    final engine = ChooChooSimEngine(seed: 101);
    expect(ChooChooSimEngine.stationSpacing, greaterThanOrEqualTo(3000.0));
    expect(
      ChooChooSimEngine.initialStationDistance,
      greaterThanOrEqualTo(2200.0),
    );
    final station = engine.state.nextStation!;
    expect(station.worldX, ChooChooSimEngine.initialStationDistance);

    // Richer initial leg includes 2 bridges and 1 tunnel before first station.
    final initialBridges = engine.state.bridges
        .where((b) => b.endX < station.worldX)
        .toList();
    final initialTunnels = engine.state.tunnels
        .where((t) => t.endX < station.worldX)
        .toList();
    expect(initialBridges.length, 2);
    expect(initialTunnels.length, 1);

    engine.triggerGoOrTurbo();
    expect(engine.state.speedMode, TrainSpeedMode.cruising);

    const dt = 0.02;
    int steps = 0;
    while (!station.boarded && steps < 1200) {
      engine.step(dt);
      steps++;
    }

    final elapsedSeconds = steps * dt;
    expect(station.boarded, isTrue);
    expect(elapsedSeconds, greaterThan(10.0));
  });

  test('forced slowdown stops train from full turbo, boards animal, and lets GO depart cleanly', () {
    final engine = ChooChooSimEngine(seed: 202);
    final station = engine.state.nextStation!;
    final waitingAnimal = station.waitingAnimal;
    final initialPassengers = engine.state.passengers.length;

    // Bring train to full turbo speed well ahead of the slowdown zone.
    engine.state.distance = station.worldX - 1300.0;
    engine.triggerGoOrTurbo();
    engine.triggerGoOrTurbo();
    expect(engine.state.speedMode, TrainSpeedMode.turbo);
    advance(engine, 1.4);
    expect(engine.state.speed, closeTo(ChooChooSimEngine.turboSpeed, 0.5));
    expect(
      station.worldX - engine.state.distance,
      greaterThan(ChooChooSimEngine.stationSlowdownDistance),
    );

    bool sawSlowdown = false;
    bool droppedBelowCruiseWhileApproaching = false;
    bool sawBoardingAnim = false;

    for (int i = 0; i < 400; i++) {
      engine.step(0.02);
      if (engine.state.isStationSlowdown) {
        sawSlowdown = true;
        if (!station.boarded &&
            engine.state.speed < ChooChooSimEngine.cruiseSpeed * 0.6) {
          droppedBelowCruiseWhileApproaching = true;
        }
      }
      if (engine.state.boardingAnim != null) {
        sawBoardingAnim = true;
      }
    }

    expect(sawSlowdown, isTrue);
    expect(droppedBelowCruiseWhileApproaching, isTrue);
    expect(sawBoardingAnim, isTrue);
    expect(engine.state.speedMode, TrainSpeedMode.stopped);
    expect(engine.state.speed, 0.0);
    expect(engine.state.distance, lessThan(station.worldX + 80.0));
    expect(station.boarded, isTrue);
    expect(engine.state.isStationSlowdown, isFalse);
    expect(engine.state.passengers.length, initialPassengers + 1);
    expect(engine.state.passengers.last, waitingAnimal);

    // Once boarded, GO! pulls cleanly out of the station with zero delay.
    final departureStart = engine.state.distance;
    engine.triggerGoOrTurbo();
    expect(engine.state.speedMode, TrainSpeedMode.cruising);
    advance(engine, 1.0);
    expect(engine.state.speed, closeTo(ChooChooSimEngine.cruiseSpeed, 0.5));
    expect(engine.state.distance, greaterThan(departureStart + 100.0));
    expect(engine.state.isStationSlowdown, isFalse);
  });

  test('triggerGoOrTurbo at unboarded station boards animal instead of departing', () {
    final engine = ChooChooSimEngine(seed: 303);
    final station = engine.state.nextStation!;
    engine.state.distance = station.worldX - 30.0;
    engine.state.speed = 0.0;
    engine.state.speedMode = TrainSpeedMode.stopped;

    engine.triggerGoOrTurbo();
    expect(station.boarded, isTrue);
    expect(engine.state.boardingAnim, isNotNull);
    expect(engine.state.speedMode, TrainSpeedMode.stopped);
    expect(engine.takeSoundCues(), contains(TrainSoundCue.whistle));

    // Next tap after boarding begins pulls out cleanly.
    engine.triggerGoOrTurbo();
    expect(engine.state.speedMode, TrainSpeedMode.cruising);
  });

  test('manual triggerStop inside slowdown zone awards 3 Golden Stop stars vs 2 for auto-stop', () {
    // Golden Conductor Stop: manual triggerStop() inside slowdown zone.
    final manualEngine = ChooChooSimEngine(seed: 404);
    final manualStation = manualEngine.state.nextStation!;
    manualEngine.state.distance =
        manualStation.worldX - ChooChooSimEngine.stationSlowdownDistance + 40.0;
    manualEngine.state.speed = ChooChooSimEngine.cruiseSpeed;
    manualEngine.state.speedMode = TrainSpeedMode.cruising;

    manualEngine.triggerStop();
    expect(manualEngine.state.speedMode, TrainSpeedMode.stopped);

    // Move right next to station platform so auto-boarding runs cleanly.
    manualEngine.state.distance = manualStation.worldX - 30.0;
    manualEngine.state.speed = 10.0;
    advance(manualEngine, 1.1);

    expect(manualEngine.state.lastStopStars, 3);
    expect(manualEngine.state.routeStars, 3);
    expect(manualEngine.state.stopsCompleted, 1);
    expect(manualEngine.state.bannerText, contains('★★★'));

    // Auto-stop without calling triggerStop() inside slowdown zone awards 2 stars.
    final autoEngine = ChooChooSimEngine(seed: 405);
    final autoStation = autoEngine.state.nextStation!;
    autoEngine.state.distance = autoStation.worldX - 240.0;
    autoEngine.triggerGoOrTurbo();
    for (int i = 0; i < 400 && autoEngine.state.stopsCompleted < 1; i++) {
      autoEngine.step(0.02);
    }

    expect(autoEngine.state.lastStopStars, 2);
    expect(autoEngine.state.routeStars, 2);
    expect(autoEngine.state.stopsCompleted, 1);
    expect(autoEngine.state.bannerText, contains('★★'));
    expect(autoEngine.state.bannerText, isNot(contains('★★★')));
  });

  test('completing 3 stops triggers Grand Party finale and startNewRoute resets preserving design', () {
    const customDesign = TrainDesign(
      engineIndex: 4,
      carIndex: 2,
      wheelsIndex: 7,
      smokeIndex: 1,
    );
    final engine = ChooChooSimEngine(seed: 505, initialDesign: customDesign);
    expect(engine.state.trainDesign, customDesign);
    engine.cycleBiome();
    final chosenBiome = engine.state.biome;

    // Stop 1 (manual stop = 3 stars).
    var station = engine.state.nextStation!;
    engine.state.distance = station.worldX - 200.0;
    engine.state.speed = 100.0;
    engine.state.speedMode = TrainSpeedMode.cruising;
    engine.triggerStop();
    engine.state.distance = station.worldX - 25.0;
    engine.state.speed = 5.0;
    advance(engine, 1.1);
    expect(engine.state.stopsCompleted, 1);
    expect(engine.state.routeCompleted, isFalse);
    expect(engine.state.routeStars, 3);
    expect(engine.state.routeProgress, closeTo(1 / 3, 0.02));

    // Drive past stop 1 so stop 2 spawns, checking smooth progress toward stop 2.
    engine.state.distance = station.worldX + 500.0;
    advance(engine, 0.04);
    station = engine.state.nextStation!;
    expect(station.boarded, isFalse);
    expect(engine.state.routeProgress, greaterThan(1 / 3));

    // Stop 2 (auto-stop = 2 stars).
    engine.state.distance = station.worldX - 20.0;
    engine.state.speed = 0.0;
    engine.state.speedMode = TrainSpeedMode.stopped;
    advance(engine, 1.1);
    expect(engine.state.stopsCompleted, 2);
    expect(engine.state.routeCompleted, isFalse);
    expect(engine.state.routeStars, 5);
    expect(engine.state.routeProgress, closeTo(2 / 3, 0.02));

    // Drive past stop 2 so stop 3 spawns.
    engine.state.distance = station.worldX + 500.0;
    advance(engine, 0.04);
    station = engine.state.nextStation!;
    expect(station.boarded, isFalse);

    // Stop 3 (manual stop = 3 stars -> total 8 stars).
    engine.state.distance = station.worldX - 260.0;
    engine.state.speed = 120.0;
    engine.state.speedMode = TrainSpeedMode.cruising;
    engine.triggerStop();
    engine.state.distance = station.worldX - 20.0;
    engine.state.speed = 5.0;
    advance(engine, 1.1);

    expect(engine.state.stopsCompleted, 3);
    expect(engine.state.routeCompleted, isTrue);
    expect(engine.state.routesCompleted, 1);
    expect(engine.state.routeStars, 8);
    expect(engine.state.routeProgress, 1.0);
    expect(engine.state.speed, 0.0);
    expect(engine.state.speedMode, TrainSpeedMode.stopped);
    expect(engine.state.bannerText, 'GRAND PARTY STATION! ★★★');
    expect(engine.takeSoundCues(), contains(TrainSoundCue.landingFanfare));

    // Guarded triggerGoOrTurbo() keeps the train halted on the finale card.
    final passengersBeforeReset = List<AnimalFriend>.from(engine.state.passengers);
    engine.triggerGoOrTurbo();
    expect(engine.state.speedMode, TrainSpeedMode.stopped);
    expect(engine.state.speed, 0.0);
    expect(engine.takeSoundCues(), contains(TrainSoundCue.whistle));

    // startNewRoute() resets route counters while preserving design, biome, and passengers.
    final previousDistance = engine.state.distance;
    engine.startNewRoute();
    expect(engine.state.stopsCompleted, 0);
    expect(engine.state.routeCompleted, isFalse);
    expect(engine.state.routeStars, 0);
    expect(engine.state.lastStopStars, 0);
    expect(engine.state.routeProgress, 0.0);
    expect(engine.state.routesCompleted, 1);
    expect(engine.state.trainDesign, customDesign);
    expect(engine.state.biome, chosenBiome);
    expect(engine.state.passengers, passengersBeforeReset);
    expect(engine.state.bannerText, 'ALL ABOARD!');
    expect(
      engine.state.nextStation!.worldX,
      closeTo(previousDistance + ChooChooSimEngine.initialStationDistance, 0.01),
    );
    expect(engine.takeSoundCues(), contains(TrainSoundCue.whistle));
  });

  testWidgets('ChooChooGameScreen renders route bar and finale card cleanly at 400x720', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const savedDesign = TrainDesign(
      engineIndex: 3,
      carIndex: 1,
      wheelsIndex: 4,
      smokeIndex: 2,
    );
    final progress = TinyWorldsProgress(trainDesign: savedDesign);
    final soundManager = SoundManager(enabled: false);
    addTearDown(soundManager.dispose);

    final engine = ChooChooSimEngine(seed: 606, initialDesign: savedDesign);

    await tester.pumpWidget(
      MaterialApp(
        home: ChooChooGameScreen(
          soundManager: soundManager,
          engine: engine,
          progress: progress,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byKey(const Key('train-route-bar')), findsOneWidget);
    expect(find.byKey(const Key('train-finale-card')), findsNothing);
    expect(tester.takeException(), isNull);

    // Put the engine right at the end of stop 3 boarding so the Ticker records completion.
    engine.state.stopsCompleted = 2;
    engine.state.routeStars = 5;
    final station = engine.state.nextStation!;
    station.boarded = true;
    engine.state.boardingAnim = BoardingAnimalAnim(
      animal: station.waitingAnimal,
      startWorldX: station.worldX,
      progress: 0.99,
    );

    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));

    expect(engine.state.routeCompleted, isTrue);
    expect(progress.trainRoutesCompleted, 1);
    expect(progress.totalStars, engine.state.routeStars);

    expect(find.byKey(const Key('train-finale-card')), findsOneWidget);
    expect(find.text('YAY! ROUTE COMPLETE!'), findsOneWidget);
    expect(find.text('★ ${engine.state.routeStars}'), findsOneWidget);
    expect(find.byKey(const Key('btn-train-new-route')), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Verify route bar, banner, finale card, and bottom deck do not overlap.
    final routeBarRect = tester.getRect(find.byKey(const Key('train-route-bar')));
    final bannerRect = tester.getRect(find.text('GRAND PARTY STATION! ★★★'));
    final finaleRect = tester.getRect(find.byKey(const Key('train-finale-card')));
    final deckRect = tester.getRect(find.byKey(const Key('btn-train-stop')));
    expect(routeBarRect.bottom, lessThanOrEqualTo(bannerRect.top));
    expect(bannerRect.bottom, lessThanOrEqualTo(finaleRect.top));
    expect(finaleRect.bottom, lessThanOrEqualTo(deckRect.top));

    // Tap NEW JOURNEY! and verify clean reset preserving trainDesign.
    await tester.tap(find.byKey(const Key('btn-train-new-route')));
    await tester.pump(const Duration(milliseconds: 50));

    expect(engine.state.routeCompleted, isFalse);
    expect(engine.state.stopsCompleted, 0);
    expect(engine.state.routeStars, 0);
    expect(engine.state.trainDesign, savedDesign);
    expect(find.byKey(const Key('train-finale-card')), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
