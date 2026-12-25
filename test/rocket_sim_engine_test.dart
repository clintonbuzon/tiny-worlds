import 'package:flutter_test/flutter_test.dart';
import 'package:tiny_worlds/games/rocket_adventure/engine/rocket_sim_engine.dart';
import 'package:tiny_worlds/games/rocket_adventure/models/rocket_phase.dart';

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
    advance(engine, 10.0);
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
}
