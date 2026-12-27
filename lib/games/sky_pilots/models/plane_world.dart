import 'plane_design.dart';

/// Four cheerful sky climates in Sky Pilots.
enum SkyMood { sunnySkies, sunsetClouds, rainbowStorm, starryAurora }

/// Picture-based delivery buildings scrolling along the valley below.
enum DropTargetKind { redBarn, lighthouse, castleTower, circusTent, treehouse }

extension DropTargetLabels on DropTargetKind {
  String get displayName {
    switch (this) {
      case DropTargetKind.redBarn:
        return 'RED BARN';
      case DropTargetKind.lighthouse:
        return 'LIGHTHOUSE';
      case DropTargetKind.castleTower:
        return 'CASTLE';
      case DropTargetKind.circusTent:
        return 'PARTY TENT';
      case DropTargetKind.treehouse:
        return 'TREEHOUSE';
    }
  }
}

/// Abstract sound cues emitted by [PlaneSimEngine] and played by the UI layer.
enum PlaneSoundCue {
  whoosh,
  loop,
  ringChime,
  dropParcel,
  boing,
  starChime,
  fireworkPop,
  colorMagic,
  landingFanfare,
}

/// Color palette and atmosphere flags for a [SkyMood].
class SkyMoodTheme {
  const SkyMoodTheme({
    required this.name,
    required this.shortLabel,
    required this.skyTopArgb,
    required this.skyMidArgb,
    required this.skyBottomArgb,
    required this.farHillArgb,
    required this.nearHillArgb,
    required this.groundArgb,
    required this.badgeColorArgb,
    this.isNight = false,
    this.hasRainbow = false,
    this.hasRain = false,
    this.isSunset = false,
    this.hasAurora = false,
  });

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
  final bool hasRainbow;
  final bool hasRain;
  final bool isSunset;
  final bool hasAurora;

  static SkyMoodTheme of(SkyMood mood) {
    switch (mood) {
      case SkyMood.sunnySkies:
        return const SkyMoodTheme(
          name: 'Sunny Skies',
          shortLabel: 'Sunny',
          skyTopArgb: 0xFF1F8EF5,
          skyMidArgb: 0xFF63C6FF,
          skyBottomArgb: 0xFFC5F2FF,
          farHillArgb: 0xFF6CD17A,
          nearHillArgb: 0xFF4BB85D,
          groundArgb: 0xFF399E4B,
          badgeColorArgb: 0xFF28A9F5,
        );
      case SkyMood.sunsetClouds:
        return const SkyMoodTheme(
          name: 'Sunset Clouds',
          shortLabel: 'Sunset',
          skyTopArgb: 0xFF7D48C8,
          skyMidArgb: 0xFFFF8878,
          skyBottomArgb: 0xFFFFD891,
          farHillArgb: 0xFF9C69A8,
          nearHillArgb: 0xFF76528C,
          groundArgb: 0xFF563E70,
          badgeColorArgb: 0xFFFF8B42,
          isSunset: true,
        );
      case SkyMood.rainbowStorm:
        return const SkyMoodTheme(
          name: 'Rainbow Skies',
          shortLabel: 'Rainbow',
          skyTopArgb: 0xFF4C92FF,
          skyMidArgb: 0xFF8ED6FF,
          skyBottomArgb: 0xFFD9F7FF,
          farHillArgb: 0xFF58CA8E,
          nearHillArgb: 0xFF3AAF72,
          groundArgb: 0xFF2D8F5E,
          badgeColorArgb: 0xFFFF5E9C,
          hasRainbow: true,
          hasRain: true,
        );
      case SkyMood.starryAurora:
        return const SkyMoodTheme(
          name: 'Starry Aurora',
          shortLabel: 'Aurora',
          skyTopArgb: 0xFF0A143E,
          skyMidArgb: 0xFF1D2F73,
          skyBottomArgb: 0xFF33529E,
          farHillArgb: 0xFF283A6E,
          nearHillArgb: 0xFF1A2954,
          groundArgb: 0xFF121E40,
          badgeColorArgb: 0xFF6C5CFF,
          isNight: true,
          hasAurora: true,
        );
    }
  }
}

/// Glowing golden airshow hoop hovering in the sky for players to fly through!
class SkyHoop {
  SkyHoop({
    required this.id,
    required this.worldX,
    required this.altitudeFrac,
    required this.colorArgb,
    required this.phase,
    this.cleared = false,
  });

  int id;
  double worldX;

  /// Normalized vertical screen position in `[0.18, 0.66]`.
  double altitudeFrac;
  int colorArgb;
  double phase;
  bool cleared;
}

/// Scrolling landmark below the plane that wants a parachute air-drop gift!
class DropTargetHouse {
  DropTargetHouse({
    required this.id,
    required this.kind,
    required this.worldX,
    this.delivered = false,
    this.bounceTimer = 0.0,
  });

  int id;
  DropTargetKind kind;
  double worldX;
  bool delivered;
  double bounceTimer;
}

/// Falling gift box released by `DROP!`; lands on target or turns into a funny balloon!
class ParachuteParcel {
  ParachuteParcel({
    required this.id,
    required this.worldX,
    required this.screenYFrac,
    required this.vx,
    required this.vy,
    required this.colorArgb,
    this.swayPhase = 0.0,
    this.turnedIntoBalloon = false,
    this.popped = false,
  });

  int id;
  double worldX;
  double screenYFrac;
  double vx;
  double vy;
  int colorArgb;
  double swayPhase;

  /// When a drop misses a target house, it playfully turns into a floating balloon!
  bool turnedIntoBalloon;
  bool popped;
}

/// Fluffy interactive cloud that puffs into sparkles when flown through or tapped.
class SkyCloud {
  SkyCloud({
    required this.worldX,
    required this.altitudeFrac,
    required this.scale,
    this.puffTimer = 0.0,
  });

  double worldX;
  double altitudeFrac;
  double scale;
  double puffTimer;
}

/// Cheerful floating hot-air balloon that pops into confetti on tap or loop!
class SkyBalloon {
  SkyBalloon({
    required this.id,
    required this.worldX,
    required this.altitudeFrac,
    required this.primaryColorArgb,
    required this.stripeColorArgb,
    required this.bobPhase,
    this.popped = false,
  });

  int id;
  double worldX;
  double altitudeFrac;
  int primaryColorArgb;
  int stripeColorArgb;
  double bobPhase;
  bool popped;
}

/// Skywriting / exhaust particle trailing behind the airplane.
class SkyTrailParticle {
  SkyTrailParticle({
    required this.worldX,
    required this.screenYFrac,
    required this.vx,
    required this.vy,
    required this.maxAge,
    required this.size,
    required this.seedAngle,
    required this.trailIndex,
    required this.colorArgb,
    this.age = 0.0,
  });

  double worldX;
  double screenYFrac;
  double vx;
  double vy;
  double age;
  double maxAge;
  double size;
  double seedAngle;
  int trailIndex;
  int colorArgb;
}

/// Joyful screen-space star/confetti burst particle.
class PlanePopParticle {
  PlanePopParticle({
    required this.normX,
    required this.normY,
    required this.vx,
    required this.vy,
    required this.maxAge,
    required this.size,
    required this.colorArgb,
    this.isStar = true,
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

/// Complete mutable world state consumed by [PlaneWorldPainter] and [PlaneHud].
class PlaneState {
  PlaneState({
    this.planeDesign = const PlaneDesign.defaultDesign(),
    this.mood = SkyMood.sunnySkies,
    this.speed = 165.0,
    this.distance = 0.0,
    this.altitudeFrac = 0.40,
    this.targetAltitudeFrac = 0.40,
    this.pitchAngle = 0.0,
    this.propellerAngle = 0.0,
    this.isLooping = false,
    this.loopProgress = 0.0,
    this.turboTimer = 0.0,
    this.honkTimer = 0.0,
    this.headlightAmount = 0.0,
    this.ringsCleared = 0,
    this.ringCombo = 0,
    this.deliveriesCount = 0,
    this.flightStars = 0,
    this.flightsCompletedCount = 0,
    this.flightCompleted = false,
    this.dropAlignedBelow = false,
    this.sillyBalloonsCount = 0,
    this.bannerText,
    this.bannerTimer = 0.0,
    this.moodFlashTimer = 0.0,
    List<DropTargetKind>? missionTargets,
    List<bool>? missionFound,
    List<SkyHoop>? hoops,
    List<DropTargetHouse>? houses,
    List<ParachuteParcel>? parcels,
    List<SkyCloud>? clouds,
    List<SkyBalloon>? balloons,
    List<SkyTrailParticle>? trailParticles,
    List<PlanePopParticle>? popParticles,
    List<PlaneSoundCue>? pendingSoundCues,
    this.elapsedTime = 0.0,
  })  : missionTargets = missionTargets ?? <DropTargetKind>[],
        missionFound = missionFound ?? <bool>[false, false, false],
        hoops = hoops ?? <SkyHoop>[],
        houses = houses ?? <DropTargetHouse>[],
        parcels = parcels ?? <ParachuteParcel>[],
        clouds = clouds ?? <SkyCloud>[],
        balloons = balloons ?? <SkyBalloon>[],
        trailParticles = trailParticles ?? <SkyTrailParticle>[],
        popParticles = popParticles ?? <PlanePopParticle>[],
        pendingSoundCues = pendingSoundCues ?? <PlaneSoundCue>[];

  PlaneDesign planeDesign;
  SkyMood mood;
  double speed;
  double distance;

  /// Airplane vertical position as fraction of viewport height (`0.18..0.68`).
  double altitudeFrac;
  double targetAltitudeFrac;
  double pitchAngle;
  double propellerAngle;

  bool isLooping;
  double loopProgress;
  double turboTimer;
  double honkTimer;
  double headlightAmount;

  int ringsCleared;
  int ringCombo;
  int deliveriesCount;
  int flightStars;
  int flightsCompletedCount;
  bool flightCompleted;
  bool dropAlignedBelow;
  int sillyBalloonsCount;

  String? bannerText;
  double bannerTimer;
  double moodFlashTimer;

  List<DropTargetKind> missionTargets;
  List<bool> missionFound;

  List<SkyHoop> hoops;
  List<DropTargetHouse> houses;
  List<ParachuteParcel> parcels;
  List<SkyCloud> clouds;
  List<SkyBalloon> balloons;
  List<SkyTrailParticle> trailParticles;
  List<PlanePopParticle> popParticles;
  List<PlaneSoundCue> pendingSoundCues;
  double elapsedTime;

  bool get isTurbo => turboTimer > 0.0;
}
