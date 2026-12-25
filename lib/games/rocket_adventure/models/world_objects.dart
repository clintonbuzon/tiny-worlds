/// World objects and particle models for Rocket Adventure.
///
/// Uses plain numeric fields and ARGB int colors so the simulation engine stays
/// pure Dart and easily unit-testable.
library;

class CloudItem {
  CloudItem({
    required this.x,
    required this.altitude,
    required this.scale,
    required this.speed,
    this.puffTimer = 0,
  });

  /// Normalized horizontal coordinate in [-1.2, 1.2].
  double x;
  double altitude;
  double scale;
  double speed;
  double puffTimer;
}

class BirdItem {
  BirdItem({
    required this.x,
    required this.altitude,
    required this.speed,
    required this.wingPhase,
    required this.colorArgb,
    this.wiggleTimer = 0,
  });

  double x;
  double altitude;
  double speed;
  double wingPhase;
  int colorArgb;
  double wiggleTimer;
}

class BalloonItem {
  BalloonItem({
    required this.x,
    required this.altitude,
    required this.bobPhase,
    required this.primaryColorArgb,
    required this.stripeColorArgb,
    this.wiggleTimer = 0,
  });

  double x;
  double altitude;
  double bobPhase;
  int primaryColorArgb;
  int stripeColorArgb;
  double wiggleTimer;
}

class SatelliteItem {
  SatelliteItem({
    required this.x,
    required this.altitude,
    required this.speed,
    required this.phase,
    this.flashTimer = 0,
  });

  double x;
  double altitude;
  double speed;
  double phase;
  double flashTimer;
}

class UfoItem {
  UfoItem({
    required this.x,
    required this.altitude,
    required this.speed,
    required this.bobPhase,
    this.spinTimer = 0,
    this.beamTimer = 0,
  });

  double x;
  double altitude;
  double speed;
  double bobPhase;
  double spinTimer;
  double beamTimer;
}

class CollectibleStar {
  CollectibleStar({
    required this.x,
    required this.altitude,
    required this.twinklePhase,
    this.collected = false,
    this.collectAnim = 0,
  });

  double x;
  double altitude;
  double twinklePhase;
  bool collected;
  double collectAnim;
}

class FlameParticle {
  FlameParticle({
    required this.x,
    required this.altitude,
    required this.vx,
    required this.vAltitude,
    required this.size,
    required this.age,
    required this.lifetime,
    required this.colorArgb,
    this.isSmoke = false,
    this.isSpark = false,
  });

  double x;
  double altitude;
  double vx;
  double vAltitude;
  double size;
  double age;
  double lifetime;
  int colorArgb;
  bool isSmoke;
  bool isSpark;

  double get progress => (age / lifetime).clamp(0.0, 1.0);
  bool get isExpired => age >= lifetime;
}

class BubbleParticle {
  BubbleParticle({
    required this.x,
    required this.altitude,
    required this.vx,
    required this.vAltitude,
    required this.radius,
    required this.age,
    required this.lifetime,
    required this.colorArgb,
  });

  double x;
  double altitude;
  double vx;
  double vAltitude;
  double radius;
  double age;
  double lifetime;
  int colorArgb;

  double get progress => (age / lifetime).clamp(0.0, 1.0);
  bool get isExpired => age >= lifetime;
}

class SoundRing {
  SoundRing({
    required this.x,
    required this.altitude,
    required this.age,
    required this.lifetime,
    required this.colorArgb,
  });

  double x;
  double altitude;
  double age;
  double lifetime;
  int colorArgb;

  double get progress => (age / lifetime).clamp(0.0, 1.0);
  bool get isExpired => age >= lifetime;
}

class ConfettiPiece {
  ConfettiPiece({
    required this.x,
    required this.yFraction,
    required this.vx,
    required this.vy,
    required this.rotation,
    required this.spinSpeed,
    required this.width,
    required this.height,
    required this.colorArgb,
    required this.age,
    required this.lifetime,
    this.isStar = false,
  });

  /// Normalized X in [-1, 1].
  double x;

  /// Normalized screen Y in [0, 1.2].
  double yFraction;
  double vx;
  double vy;
  double rotation;
  double spinSpeed;
  double width;
  double height;
  int colorArgb;
  double age;
  double lifetime;
  bool isStar;

  double get progress => (age / lifetime).clamp(0.0, 1.0);
  bool get isExpired => age >= lifetime;
}

class ShootingStar {
  ShootingStar({
    required this.x,
    required this.yFraction,
    required this.vx,
    required this.vy,
    required this.age,
    required this.lifetime,
  });

  double x;
  double yFraction;
  double vx;
  double vy;
  double age;
  double lifetime;

  double get progress => (age / lifetime).clamp(0.0, 1.0);
  bool get isExpired => age >= lifetime;
}

class StarfieldDot {
  const StarfieldDot({
    required this.xFraction,
    required this.yFraction,
    required this.radius,
    required this.phase,
    required this.colorArgb,
  });

  final double xFraction;
  final double yFraction;
  final double radius;
  final double phase;
  final int colorArgb;
}

class FireworkParticle {
  FireworkParticle({
    required this.x,
    required this.yFraction,
    required this.vx,
    required this.vy,
    required this.size,
    required this.colorArgb,
    required this.age,
    required this.lifetime,
    this.isStar = false,
  });

  /// Normalized screen X in [-1, 1].
  double x;

  /// Normalized screen Y fraction in [0, 1].
  double yFraction;
  double vx;
  double vy;
  double size;
  int colorArgb;
  double age;
  double lifetime;
  bool isStar;

  double get progress => (age / lifetime).clamp(0.0, 1.0);
  bool get isExpired => age >= lifetime;
}

class MusicNoteParticle {
  MusicNoteParticle({
    required this.x,
    required this.yFraction,
    required this.vx,
    required this.vy,
    required this.wavePhase,
    required this.colorArgb,
    required this.age,
    required this.lifetime,
    this.doubleNote = false,
  });

  double x;
  double yFraction;
  double vx;
  double vy;
  double wavePhase;
  int colorArgb;
  double age;
  double lifetime;
  bool doubleNote;

  double get progress => (age / lifetime).clamp(0.0, 1.0);
  bool get isExpired => age >= lifetime;
}

class WarpStreak {
  WarpStreak({
    required this.x,
    required this.yFraction,
    required this.speed,
    required this.length,
    required this.width,
    required this.colorArgb,
  });

  double x;
  double yFraction;
  double speed;
  double length;
  double width;
  int colorArgb;
}
