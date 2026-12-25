import 'boat_design.dart';

/// Four cheerful ocean weather and lighting moods.
enum OceanMood { sunnyLagoon, goldenSunset, rainbowShowers, starryGlow }

/// Playful boat speed modes cycled by the big Sail / Turbo button.
enum BoatSpeedMode { bobbing, sailing, turbo }

/// Friendly underwater sea creatures swimming beneath the boat.
enum SeaCreatureKind {
  clownfish,
  turtle,
  octopus,
  pufferfish,
  jellyfish,
  seahorse,
}

/// Shimmering treasures hiding below the waves for the Scoop & tap mechanic.
enum TreasureKind {
  chest,
  pearlClam,
  goldenStarfish,
  rainbowShell,
  rubberDucky,
}

extension TreasureKindLabel on TreasureKind {
  String get displayName {
    switch (this) {
      case TreasureKind.chest:
        return 'TREASURE CHEST';
      case TreasureKind.pearlClam:
        return 'PEARL CLAM';
      case TreasureKind.goldenStarfish:
        return 'GOLD STARFISH';
      case TreasureKind.rainbowShell:
        return 'RAINBOW SHELL';
      case TreasureKind.rubberDucky:
        return 'SUPER DUCKY';
    }
  }
}

/// Playful silly items reeled up when the scoop drops without a treasure below.
enum SillyCatchKind { rubberBoot, gigglingCrab, tinCan }

extension SillyCatchLabels on SillyCatchKind {
  String get displayName {
    switch (this) {
      case SillyCatchKind.rubberBoot:
        return 'SILLY BOOT!';
      case SillyCatchKind.gigglingCrab:
        return 'GIGGLING CRAB!';
      case SillyCatchKind.tinCan:
        return 'SILLY TIN CAN!';
    }
  }
}

/// Cute toys bobbing along the surface waves that bounce when tapped or sprayed.
enum SurfaceToyKind { rubberDucky, beachBall, friendlyBuoy }

/// Abstract sound cues emitted by [BoatSimEngine] and played by the UI layer.
enum BoatSoundCue {
  boatHorn,
  splash,
  waterCannon,
  treasureDing,
  boing,
  starChime,
  colorMagic,
  landingFanfare,
}

/// Color palette and atmosphere flags for an [OceanMood].
class OceanMoodTheme {
  const OceanMoodTheme({
    required this.name,
    required this.shortLabel,
    required this.skyTopArgb,
    required this.skyBottomArgb,
    required this.waterSurfaceArgb,
    required this.waterDeepArgb,
    required this.waveFoamArgb,
    required this.badgeColorArgb,
    this.isNight = false,
    this.hasRainbow = false,
    this.hasRain = false,
    this.isSunset = false,
    this.hasBioluminescence = false,
  });

  final String name;
  final String shortLabel;
  final int skyTopArgb;
  final int skyBottomArgb;
  final int waterSurfaceArgb;
  final int waterDeepArgb;
  final int waveFoamArgb;
  final int badgeColorArgb;
  final bool isNight;
  final bool hasRainbow;
  final bool hasRain;
  final bool isSunset;
  final bool hasBioluminescence;

  static OceanMoodTheme of(OceanMood mood) {
    switch (mood) {
      case OceanMood.sunnyLagoon:
        return const OceanMoodTheme(
          name: 'Sunny Lagoon',
          shortLabel: 'Lagoon',
          skyTopArgb: 0xFF289EF5,
          skyBottomArgb: 0xFFB8EEFF,
          waterSurfaceArgb: 0xFF22C9DB,
          waterDeepArgb: 0xFF0A6194,
          waveFoamArgb: 0xFFF2FDFF,
          badgeColorArgb: 0xFF20B8D8,
        );
      case OceanMood.goldenSunset:
        return const OceanMoodTheme(
          name: 'Golden Sunset',
          shortLabel: 'Sunset',
          skyTopArgb: 0xFF8B4BC9,
          skyBottomArgb: 0xFFFFB266,
          waterSurfaceArgb: 0xFF39A9C9,
          waterDeepArgb: 0xFF15457A,
          waveFoamArgb: 0xFFFFF1D6,
          badgeColorArgb: 0xFFFF8F3C,
          isSunset: true,
        );
      case OceanMood.rainbowShowers:
        return const OceanMoodTheme(
          name: 'Rainbow Showers',
          shortLabel: 'Rainbow',
          skyTopArgb: 0xFF4F9EFF,
          skyBottomArgb: 0xFFC5F4FF,
          waterSurfaceArgb: 0xFF2CD4C7,
          waterDeepArgb: 0xFF0E6887,
          waveFoamArgb: 0xFFFFFFFF,
          badgeColorArgb: 0xFFFF5E9C,
          hasRainbow: true,
          hasRain: true,
        );
      case OceanMood.starryGlow:
        return const OceanMoodTheme(
          name: 'Starry Glow',
          shortLabel: 'Starry',
          skyTopArgb: 0xFF0C1844,
          skyBottomArgb: 0xFF2A428A,
          waterSurfaceArgb: 0xFF125A8A,
          waterDeepArgb: 0xFF072347,
          waveFoamArgb: 0xFF9EFFF0,
          badgeColorArgb: 0xFF5D5CFF,
          isNight: true,
          hasBioluminescence: true,
        );
    }
  }
}

/// Arcing spray droplet shot by the boat's water cannon or wave splashdown.
class WaterDroplet {
  WaterDroplet({
    required this.normX,
    required this.normY,
    required this.vx,
    required this.vy,
    required this.maxAge,
    required this.radius,
    required this.colorArgb,
    this.age = 0.0,
  });

  double normX;
  double normY;
  double vx;
  double vy;
  double age;
  double maxAge;
  double radius;
  int colorArgb;
}

/// Wake/splash particle trailing behind the boat stern in its custom style.
class WakeParticle {
  WakeParticle({
    required this.worldX,
    required this.yOffset,
    required this.vx,
    required this.vy,
    required this.maxAge,
    required this.size,
    required this.seedAngle,
    required this.wakeIndex,
    required this.colorArgb,
    this.age = 0.0,
  });

  double worldX;
  double yOffset;
  double vx;
  double vy;
  double age;
  double maxAge;
  double size;
  double seedAngle;
  int wakeIndex;
  int colorArgb;
}

/// Friendly swimming creature visible beneath the rolling ocean surface.
class SeaCreature {
  SeaCreature({
    required this.id,
    required this.kind,
    required this.worldX,
    required this.depthFrac,
    required this.speed,
    required this.movingRight,
    required this.phase,
    required this.size,
    this.spinTimer = 0.0,
  });

  int id;
  SeaCreatureKind kind;
  double worldX;
  double depthFrac;
  double speed;
  bool movingRight;
  double phase;
  double spinTimer;
  double size;
}

/// Shimmering underwater treasure collectible by Scoop or direct tap.
class UnderwaterTreasure {
  UnderwaterTreasure({
    required this.id,
    required this.kind,
    required this.worldX,
    required this.depthFrac,
    required this.bobPhase,
    required this.shimmerPhase,
    this.collected = false,
  });

  int id;
  TreasureKind kind;
  double worldX;
  double depthFrac;
  bool collected;
  double bobPhase;
  double shimmerPhase;
}

/// Toy floating on top of the waves that bounces happily when tapped/sprayed.
class SurfaceToy {
  SurfaceToy({
    required this.id,
    required this.kind,
    required this.worldX,
    this.bounceOffset = 0.0,
    this.bounceVel = 0.0,
    this.spinPhase = 0.0,
  });

  int id;
  SurfaceToyKind kind;
  double worldX;
  double bounceOffset;
  double bounceVel;
  double spinPhase;
}

/// Distant scrolling tropical island with swaying palms or a friendly lighthouse.
class IslandLandmark {
  IslandLandmark({
    required this.id,
    required this.worldX,
    required this.width,
    required this.height,
    required this.hasLighthouse,
    required this.palmCount,
    required this.seed,
  });

  int id;
  double worldX;
  double width;
  double height;
  bool hasLighthouse;
  int palmCount;
  int seed;
}

/// Flapping seagull gliding playfully across the sky.
class Seagull {
  Seagull({
    required this.normX,
    required this.normY,
    required this.speed,
    required this.wingPhase,
    this.bobTimer = 0.0,
  });

  double normX;
  double normY;
  double speed;
  double wingPhase;
  double bobTimer;
}

/// Giant smiling Blue Whale breaching event triggered by the WHALE button.
class WhaleEvent {
  WhaleEvent({
    this.active = false,
    this.progress = 0.0,
    this.normX = 0.56,
    this.facingRight = true,
    this.spoutPhase = 0.0,
  });

  bool active;
  double progress;
  double normX;
  bool facingRight;
  double spoutPhase;
}

/// Playful dolphin leaping in an arc across the horizon.
class DolphinLeap {
  DolphinLeap({
    required this.startNormX,
    required this.direction,
    required this.arcHeight,
    this.progress = 0.0,
  });

  double progress;
  double startNormX;
  double direction;
  double arcHeight;
}

/// Animated golden bubble-claw scoop dropping below the boat to grab treasure.
class ScoopLineState {
  ScoopLineState({
    this.active = false,
    this.progress = 0.0,
    this.depthProgress = 0.0,
    this.caughtKind,
    this.caughtSilly,
    this.targetWorldX = 0.0,
    this.targetDepthFrac = 0.6,
    this.hasGrabbed = false,
  });

  bool active;
  double progress;
  double depthProgress;
  TreasureKind? caughtKind;
  SillyCatchKind? caughtSilly;
  double targetWorldX;
  double targetDepthFrac;
  bool hasGrabbed;
}

/// Joyful screen-space confetti/star sparkle burst.
class BoatPopParticle {
  BoatPopParticle({
    required this.normX,
    required this.normY,
    required this.vx,
    required this.vy,
    required this.maxAge,
    required this.size,
    required this.colorArgb,
    this.isStar = false,
    this.age = 0.0,
  });

  double normX;
  double normY;
  double vx;
  double vy;
  double age;
  double maxAge;
  double size;
  int colorArgb;
  bool isStar;
}

/// Complete mutable world state consumed by [BoatWorldPainter] and [BoatHud].
class BoatState {
  BoatState({
    this.boatDesign = const BoatDesign.defaultDesign(),
    this.mood = OceanMood.sunnyLagoon,
    this.speedMode = BoatSpeedMode.sailing,
    this.speed = 115.0,
    this.distance = 0.0,
    this.boatScreenXFrac = 0.42,
    this.targetScreenXFrac = 0.42,
    this.facingRight = true,
    this.boatSurfOffset = 0.0,
    this.waveRockAngle = 0.0,
    this.hornTimer = 0.0,
    this.cannonTimer = 0.0,
    this.bigWaveTimer = 0.0,
    this.bigWaveProgress = 0.0,
    this.bigWaveActive = false,
    this.lanternAmount = 0.0,
    this.treasuresCollected = 0,
    this.splashesCount = 0,
    List<TreasureKind>? questTargets,
    List<bool>? questFound,
    this.questCompleted = false,
    this.questsCompletedCount = 0,
    this.treasureAlignedBelow = false,
    this.sillyCatchesCount = 0,
    this.bannerText,
    this.bannerTimer = 0.0,
    this.moodFlashTimer = 0.0,
    ScoopLineState? scoopLine,
    WhaleEvent? whaleEvent,
    List<DolphinLeap>? dolphins,
    List<SeaCreature>? creatures,
    List<UnderwaterTreasure>? treasures,
    List<SurfaceToy>? surfaceToys,
    List<IslandLandmark>? islands,
    List<Seagull>? seagulls,
    List<WaterDroplet>? waterDroplets,
    List<WakeParticle>? wakeParticles,
    List<BoatPopParticle>? popParticles,
    List<BoatSoundCue>? pendingSoundCues,
    this.elapsedTime = 0.0,
  })  : questTargets = questTargets ?? <TreasureKind>[],
        questFound = questFound ?? <bool>[false, false, false],
        scoopLine = scoopLine ?? ScoopLineState(),
        whaleEvent = whaleEvent ?? WhaleEvent(),
        dolphins = dolphins ?? <DolphinLeap>[],
        creatures = creatures ?? <SeaCreature>[],
        treasures = treasures ?? <UnderwaterTreasure>[],
        surfaceToys = surfaceToys ?? <SurfaceToy>[],
        islands = islands ?? <IslandLandmark>[],
        seagulls = seagulls ?? <Seagull>[],
        waterDroplets = waterDroplets ?? <WaterDroplet>[],
        wakeParticles = wakeParticles ?? <WakeParticle>[],
        popParticles = popParticles ?? <BoatPopParticle>[],
        pendingSoundCues = pendingSoundCues ?? <BoatSoundCue>[];

  BoatDesign boatDesign;
  OceanMood mood;
  BoatSpeedMode speedMode;
  double speed;
  double distance;
  double boatScreenXFrac;
  double targetScreenXFrac;
  bool facingRight;
  double boatSurfOffset;
  double waveRockAngle;
  double hornTimer;
  double cannonTimer;
  double bigWaveTimer;
  double bigWaveProgress;
  bool bigWaveActive;
  double lanternAmount;
  int treasuresCollected;
  int splashesCount;
  List<TreasureKind> questTargets;
  List<bool> questFound;
  bool questCompleted;
  int questsCompletedCount;
  bool treasureAlignedBelow;
  int sillyCatchesCount;
  String? bannerText;
  double bannerTimer;
  double moodFlashTimer;
  ScoopLineState scoopLine;
  WhaleEvent whaleEvent;
  List<DolphinLeap> dolphins;
  List<SeaCreature> creatures;
  List<UnderwaterTreasure> treasures;
  List<SurfaceToy> surfaceToys;
  List<IslandLandmark> islands;
  List<Seagull> seagulls;
  List<WaterDroplet> waterDroplets;
  List<WakeParticle> wakeParticles;
  List<BoatPopParticle> popParticles;
  List<BoatSoundCue> pendingSoundCues;
  double elapsedTime;

  bool get isMoving => speed > 22.0;
}
