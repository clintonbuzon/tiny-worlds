import 'train_design.dart';

/// Scenic worlds the Choo-Choo Express can ride through.
enum TrainBiome {
  sunnyMeadow,
  beachBoardwalk,
  snowyMountain,
  starryNight,
}

/// Conductor throttle states.
enum TrainSpeedMode {
  stopped,
  cruising,
  turbo,
}

/// Cute animal friends waiting at stations who hop aboard the carriages!
enum AnimalFriend {
  bear,
  bunny,
  fox,
  panda,
  lion,
  frog,
  penguin,
  kitty,
}

extension AnimalFriendLabels on AnimalFriend {
  String get displayName {
    switch (this) {
      case AnimalFriend.bear:
        return 'Benny Bear';
      case AnimalFriend.bunny:
        return 'Bouncy Bunny';
      case AnimalFriend.fox:
        return 'Foxy';
      case AnimalFriend.panda:
        return 'Panda';
      case AnimalFriend.lion:
        return 'Leo Lion';
      case AnimalFriend.frog:
        return 'Froggy';
      case AnimalFriend.penguin:
        return 'Pip Penguin';
      case AnimalFriend.kitty:
        return 'Kitty';
    }
  }
}

/// Sound effect cues emitted by the Choo-Choo simulation engine.
enum TrainSoundCue {
  whistle,
  chug,
  boing,
  stationBell,
  starChime,
  fireworkPop,
  colorMagic,
  landingFanfare,
}

/// Types of charming interactive trackside props.
enum TrackPropKind {
  tree,
  windmill,
  palm,
  lighthouse,
  pine,
  snowman,
  lollipop,
  lamp,
  flowerPatch,
}

/// Palette and theme metadata for each [TrainBiome].
class TrainBiomeTheme {
  const TrainBiomeTheme({
    required this.biome,
    required this.name,
    required this.shortLabel,
    required this.skyTopArgb,
    required this.skyMidArgb,
    required this.skyBottomArgb,
    required this.farHillArgb,
    required this.nearHillArgb,
    required this.groundArgb,
    required this.badgeColorArgb,
    required this.isNight,
    required this.hasSnow,
  });

  final TrainBiome biome;
  final String name;
  final String shortLabel;
  final int skyTopArgb;
  final int skyMidArgb;
  final int skyBottomArgb;
  final int farHillArgb;
  final int nearHillArgb;
  final int groundArgb;
  final int badgeColorArgb;
  final bool isNight;
  final bool hasSnow;

  static const List<TrainBiomeTheme> all = <TrainBiomeTheme>[
    sunnyMeadow,
    beachBoardwalk,
    snowyMountain,
    starryNight,
  ];

  static const TrainBiomeTheme sunnyMeadow = TrainBiomeTheme(
    biome: TrainBiome.sunnyMeadow,
    name: 'Sunny Meadow',
    shortLabel: 'MEADOW',
    skyTopArgb: 0xFF339BFF,
    skyMidArgb: 0xFF7FD2FF,
    skyBottomArgb: 0xFFC7F3FF,
    farHillArgb: 0xFF66CE73,
    nearHillArgb: 0xFF4AB858,
    groundArgb: 0xFF73C45B,
    badgeColorArgb: 0xFF4BB858,
    isNight: false,
    hasSnow: false,
  );

  static const TrainBiomeTheme beachBoardwalk = TrainBiomeTheme(
    biome: TrainBiome.beachBoardwalk,
    name: 'Beach Boardwalk',
    shortLabel: 'BEACH',
    skyTopArgb: 0xFF289EF2,
    skyMidArgb: 0xFF7EE0FF,
    skyBottomArgb: 0xFFFFEAB5,
    farHillArgb: 0xFF28B5D6,
    nearHillArgb: 0xFF38C9E0,
    groundArgb: 0xFFFFDC87,
    badgeColorArgb: 0xFF28B5D6,
    isNight: false,
    hasSnow: false,
  );

  static const TrainBiomeTheme snowyMountain = TrainBiomeTheme(
    biome: TrainBiome.snowyMountain,
    name: 'Snowy Mountain',
    shortLabel: 'SNOW',
    skyTopArgb: 0xFF5E9BE6,
    skyMidArgb: 0xFF9ED0FF,
    skyBottomArgb: 0xFFEAF6FF,
    farHillArgb: 0xFFB8D4EB,
    nearHillArgb: 0xFFE3F2FF,
    groundArgb: 0xFFF2F9FF,
    badgeColorArgb: 0xFF6BB3F0,
    isNight: false,
    hasSnow: true,
  );

  static const TrainBiomeTheme starryNight = TrainBiomeTheme(
    biome: TrainBiome.starryNight,
    name: 'Starry Night',
    shortLabel: 'NIGHT',
    skyTopArgb: 0xFF0A1238,
    skyMidArgb: 0xFF212B6B,
    skyBottomArgb: 0xFF4C3A85,
    farHillArgb: 0xFF3D3478,
    nearHillArgb: 0xFF292459,
    groundArgb: 0xFF36306B,
    badgeColorArgb: 0xFF7B57E8,
    isNight: true,
    hasSnow: false,
  );

  static TrainBiomeTheme of(TrainBiome biome) {
    switch (biome) {
      case TrainBiome.sunnyMeadow:
        return sunnyMeadow;
      case TrainBiome.beachBoardwalk:
        return beachBoardwalk;
      case TrainBiome.snowyMountain:
        return snowyMountain;
      case TrainBiome.starryNight:
        return starryNight;
    }
  }
}

class SmokePuff {
  SmokePuff({
    required this.xOffset,
    required this.yOffset,
    required this.vx,
    required this.vy,
    required this.size,
    required this.age,
    required this.lifetime,
    required this.smokeIndex,
    required this.colorArgb,
    required this.seedAngle,
  });

  /// Horizontal offset relative to train center in logical train units.
  double xOffset;

  /// Vertical offset above rail line (positive = upward).
  double yOffset;
  double vx;
  double vy;
  double size;
  double age;
  double lifetime;
  int smokeIndex;
  int colorArgb;
  double seedAngle;

  double get progress => (age / lifetime).clamp(0.0, 1.0);
  bool get isExpired => age >= lifetime;
}

class TrackBalloon {
  TrackBalloon({
    required this.worldX,
    required this.heightAboveRail,
    required this.colorArgb,
    required this.bobPhase,
    this.popped = false,
    this.isStar = false,
  });

  double worldX;
  double heightAboveRail;
  int colorArgb;
  double bobPhase;
  bool popped;
  bool isStar;
}

class TrackProp {
  TrackProp({
    required this.kind,
    required this.worldX,
    required this.scale,
    this.wiggleTimer = 0.0,
  });

  TrackPropKind kind;
  double worldX;
  double scale;
  double wiggleTimer;
}

class TrainStation {
  TrainStation({
    required this.worldX,
    required this.waitingAnimal,
    required this.roofColorArgb,
    this.boarded = false,
    this.bellRung = false,
  });

  double worldX;
  AnimalFriend waitingAnimal;
  int roofColorArgb;
  bool boarded;
  bool bellRung;
}

class BoardingAnimalAnim {
  BoardingAnimalAnim({
    required this.animal,
    required this.startWorldX,
    required this.progress,
  });

  final AnimalFriend animal;
  final double startWorldX;

  /// Animation progress in [0, 1].
  double progress;
}

class TrainPopParticle {
  TrainPopParticle({
    required this.screenXFrac,
    required this.screenYFrac,
    required this.vx,
    required this.vy,
    required this.size,
    required this.rotation,
    required this.spinSpeed,
    required this.colorArgb,
    required this.age,
    required this.lifetime,
    this.isStar = false,
  });

  /// Normalized screen X in [0, 1].
  double screenXFrac;

  /// Normalized screen Y in [0, 1].
  double screenYFrac;
  double vx;
  double vy;
  double size;
  double rotation;
  double spinSpeed;
  int colorArgb;
  double age;
  double lifetime;
  bool isStar;

  double get progress => (age / lifetime).clamp(0.0, 1.0);
  bool get isExpired => age >= lifetime;
}

class TunnelSegment {
  TunnelSegment({required this.startX, required this.endX});

  double startX;
  double endX;
}

class BridgeSegment {
  BridgeSegment({required this.startX, required this.endX});

  double startX;
  double endX;
}

/// Complete mutable state owned by the Choo-Choo simulation engine.
class TrainState {
  TrainState({
    required this.smokePuffs,
    required this.balloons,
    required this.props,
    required this.popParticles,
    required this.tunnels,
    required this.bridges,
    this.nextStation,
  });

  TrainDesign trainDesign = const TrainDesign.defaultDesign();
  TrainBiome biome = TrainBiome.sunnyMeadow;
  TrainSpeedMode speedMode = TrainSpeedMode.stopped;

  /// World speed in units per second (0 .. 340+).
  double speed = 0.0;

  /// Cumulative track distance traveled in world units.
  double distance = 0.0;

  /// Spinning wheel angle in radians.
  double wheelAngle = 0.0;

  /// Vertical bounce height above the rail line for engine and 2 carriages.
  double engineHopOffset = 0.0;
  final List<double> carHopOffsets = <double>[0.0, 0.0];

  /// Visual feedback timers.
  double whistleTimer = 0.0;
  double headlightAmount = 0.0;
  bool inTunnel = false;
  bool isStationSlowdown = false;
  double turboGlowTimer = 0.0;

  /// Passengers currently riding in the train (up to 6).
  final List<AnimalFriend> passengers = <AnimalFriend>[
    AnimalFriend.bear,
    AnimalFriend.bunny,
  ];
  int balloonsPopped = 0;

  /// 3-stop route journey progress and Golden Conductor Stop star rewards.
  int stopsCompleted = 0;
  int routesCompleted = 0;
  bool routeCompleted = false;
  int routeStars = 0;
  int lastStopStars = 0;
  double routeProgress = 0.0;

  /// Celebratory notification banner.
  String? bannerText;
  double bannerTimer = 0.0;
  double biomeFlashTimer = 0.0;

  /// Active boarding hop animation.
  BoardingAnimalAnim? boardingAnim;
  TrainStation? nextStation;

  /// World entities & particles.
  final List<SmokePuff> smokePuffs;
  final List<TrackBalloon> balloons;
  final List<TrackProp> props;
  final List<TrainPopParticle> popParticles;
  final List<TunnelSegment> tunnels;
  final List<BridgeSegment> bridges;

  /// Pending sound cues consumed by the host screen.
  final List<TrainSoundCue> pendingSoundCues = <TrainSoundCue>[];

  double elapsedTime = 0.0;

  bool get isMoving => speed > 8.0;
  bool get isTurbo => speedMode == TrainSpeedMode.turbo;
}
