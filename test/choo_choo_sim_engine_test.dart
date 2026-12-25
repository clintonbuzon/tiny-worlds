import 'package:flutter_test/flutter_test.dart';
import 'package:tiny_worlds/games/choo_choo/engine/choo_choo_sim_engine.dart';
import 'package:tiny_worlds/games/choo_choo/models/train_design.dart';
import 'package:tiny_worlds/games/choo_choo/models/train_world.dart';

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
}
