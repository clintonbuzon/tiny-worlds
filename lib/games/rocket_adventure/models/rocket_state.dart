import 'rocket_phase.dart';
import 'world_objects.dart';

/// Complete mutable state owned by [RocketSimEngine] and read by painters/HUD.
class RocketState {
  RocketState({
    required this.clouds,
    required this.birds,
    required this.balloons,
    required this.satellites,
    required this.ufo,
    required this.collectibleStars,
    required this.starfield,
  });

  RocketPhase phase = RocketPhase.onPad;

  /// Vertical altitude in world units: 0 (ground pad) .. 1000 (outer space).
  double altitude = 0.0;
  double verticalVelocity = 0.0;

  /// Horizontal offset in [-0.78, 0.78] where 0 is center of screen.
  double horizontalOffset = 0.0;
  double steerTarget = 0.0;
  double tiltAngle = 0.0;

  /// Active 360° barrel roll angle in radians.
  double spinAngle = 0.0;
  double spinProgress = 0.0;
  bool isSpinning = false;

  /// Squash-and-stretch scale factors.
  double squashX = 1.0;
  double squashY = 1.0;

  /// Turbo boost state.
  double boostTimer = 0.0;
  bool isBoostHeld = false;
  double boostSoundCooldown = 0.0;

  /// Horn wiggle timer.
  double hornTimer = 0.0;

  /// Countdown state (3 -> 2 -> 1 -> liftoff).
  double countdownTimer = 0.0;
  int countdownValue = 3;

  /// Time spent floating in outer space before auto-returning gently to Earth.
  double spaceFloatTimer = 0.0;
  double spaceTotalTime = 0.0;

  /// Parachute state.
  double parachuteOpenAmount = 0.0;
  double parachuteSwayPhase = 0.0;
  bool autoParachuteTriggered = false;
  double parachuteDetachedOffsetY = 0.0;
  double parachuteDetachedOffsetX = 0.0;
  bool parachuteDetached = false;

  /// Gentle landing celebration state.
  double landedTimer = 0.0;
  int starsCollected = 0;
  double starBadgeBounce = 0.0;

  /// Screen shake amplitude in logical pixels.
  double screenShake = 0.0;

  /// Total elapsed simulation time.
  double elapsedTime = 0.0;

  /// Current astronaut expression.
  AstronautMood astronautMood = AstronautMood.happy;

  /// World entities.
  final List<CloudItem> clouds;
  final List<BirdItem> birds;
  final List<BalloonItem> balloons;
  final List<SatelliteItem> satellites;
  final UfoItem ufo;
  final List<CollectibleStar> collectibleStars;
  final List<StarfieldDot> starfield;

  /// Dynamic particles.
  final List<FlameParticle> flameParticles = <FlameParticle>[];
  final List<BubbleParticle> bubbles = <BubbleParticle>[];
  final List<SoundRing> soundRings = <SoundRing>[];
  final List<ConfettiPiece> confetti = <ConfettiPiece>[];
  final List<ShootingStar> shootingStars = <ShootingStar>[];

  /// Pending audio cues popped by the widget ticker loop.
  final List<SoundCue> pendingSoundCues = <SoundCue>[];

  bool get isBoosting => boostTimer > 0.0 || isBoostHeld;

  /// Convenience helper for mapping rocket altitude to its vertical anchor on
  /// screen (fraction of viewport height).
  static double rocketScreenYFraction(double altitude) {
    if (altitude <= 180) {
      final t = (altitude / 180.0).clamp(0.0, 1.0);
      return 0.62 - t * 0.14; // 0.62 on pad -> 0.48 mid-flight
    }
    if (altitude >= 740) {
      final t = ((altitude - 740) / 140.0).clamp(0.0, 1.0);
      return 0.48 - t * 0.06; // 0.48 -> 0.42 in space so curved Earth shines below
    }
    return 0.48;
  }

  /// Vertical pixel distance per altitude world unit relative to viewport height.
  static double worldToScreenY({
    required double objectAltitude,
    required double cameraAltitude,
    required double viewportHeight,
  }) {
    final anchorY = viewportHeight * rocketScreenYFraction(cameraAltitude);
    final pxPerUnit = viewportHeight * 0.0044;
    return anchorY - (objectAltitude - cameraAltitude) * pxPerUnit;
  }
}
