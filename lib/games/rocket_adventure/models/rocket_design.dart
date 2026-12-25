import 'dart:math' as math;

/// The 4 customizable areas of a child's rocket in the Hangar creator.
enum RocketPartArea {
  nose,
  body,
  fins,
  fire,
}

/// Visual metadata for a single prebuilt rocket part option.
class RocketPartOption {
  const RocketPartOption({
    required this.index,
    required this.name,
    required this.primaryColorArgb,
    required this.secondaryColorArgb,
    required this.accentColorArgb,
  });

  final int index;
  final String name;
  final int primaryColorArgb;
  final int secondaryColorArgb;
  final int accentColorArgb;
}

/// Immutable configuration representing a player's custom-built rocket.
class RocketDesign {
  const RocketDesign({
    required this.noseIndex,
    required this.bodyIndex,
    required this.finsIndex,
    required this.fireIndex,
  });

  const RocketDesign.defaultDesign()
      : noseIndex = 0,
        bodyIndex = 0,
        finsIndex = 0,
        fireIndex = 0;

  final int noseIndex;
  final int bodyIndex;
  final int finsIndex;
  final int fireIndex;

  /// Returns a new [RocketDesign] with provided indices clamped to `0..9`.
  RocketDesign copyWith({
    int? noseIndex,
    int? bodyIndex,
    int? finsIndex,
    int? fireIndex,
  }) {
    return RocketDesign(
      noseIndex: (noseIndex ?? this.noseIndex).clamp(0, 9),
      bodyIndex: (bodyIndex ?? this.bodyIndex).clamp(0, 9),
      finsIndex: (finsIndex ?? this.finsIndex).clamp(0, 9),
      fireIndex: (fireIndex ?? this.fireIndex).clamp(0, 9),
    );
  }

  /// Generates a fun random rocket combination across all 4 areas.
  factory RocketDesign.random(math.Random rng) {
    return RocketDesign(
      noseIndex: rng.nextInt(10),
      bodyIndex: rng.nextInt(10),
      finsIndex: rng.nextInt(10),
      fireIndex: rng.nextInt(10),
    );
  }

  /// Returns the selected option index for [area].
  int indexFor(RocketPartArea area) {
    switch (area) {
      case RocketPartArea.nose:
        return noseIndex;
      case RocketPartArea.body:
        return bodyIndex;
      case RocketPartArea.fins:
        return finsIndex;
      case RocketPartArea.fire:
        return fireIndex;
    }
  }

  /// Returns a copy with [area] updated to [index] (clamped to `0..9`).
  RocketDesign withPart(RocketPartArea area, int index) {
    switch (area) {
      case RocketPartArea.nose:
        return copyWith(noseIndex: index);
      case RocketPartArea.body:
        return copyWith(bodyIndex: index);
      case RocketPartArea.fins:
        return copyWith(finsIndex: index);
      case RocketPartArea.fire:
        return copyWith(fireIndex: index);
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RocketDesign &&
        other.noseIndex == noseIndex &&
        other.bodyIndex == bodyIndex &&
        other.finsIndex == finsIndex &&
        other.fireIndex == fireIndex;
  }

  @override
  int get hashCode => Object.hash(noseIndex, bodyIndex, finsIndex, fireIndex);

  @override
  String toString() =>
      'RocketDesign(nose: $noseIndex, body: $bodyIndex, fins: $finsIndex, fire: $fireIndex)';
}

/// Catalog of exactly 10 cheerful, distinct prebuilt options per rocket area.
class RocketDesignCatalog {
  const RocketDesignCatalog._();

  static const List<RocketPartOption> noseOptions = <RocketPartOption>[
    RocketPartOption(
      index: 0,
      name: 'Classic Coral',
      primaryColorArgb: 0xFFFF594E,
      secondaryColorArgb: 0xFFFF8A7A,
      accentColorArgb: 0xFFFFF6E4,
    ),
    RocketPartOption(
      index: 1,
      name: 'Royal Crown',
      primaryColorArgb: 0xFF7B3FE4,
      secondaryColorArgb: 0xFFFFD63B,
      accentColorArgb: 0xFFFF4D6D,
    ),
    RocketPartOption(
      index: 2,
      name: 'Friendly Shark',
      primaryColorArgb: 0xFF2B82D9,
      secondaryColorArgb: 0xFF74C2FF,
      accentColorArgb: 0xFFFFFFFF,
    ),
    RocketPartOption(
      index: 3,
      name: 'Unicorn Horn',
      primaryColorArgb: 0xFFFF9EE2,
      secondaryColorArgb: 0xFFFFE156,
      accentColorArgb: 0xFF8BE5FF,
    ),
    RocketPartOption(
      index: 4,
      name: 'Dino Spikes',
      primaryColorArgb: 0xFF3CCF6B,
      secondaryColorArgb: 0xFFFF9429,
      accentColorArgb: 0xFFA7F587,
    ),
    RocketPartOption(
      index: 5,
      name: 'Galaxy Antenna',
      primaryColorArgb: 0xFF3C3C9E,
      secondaryColorArgb: 0xFFB8C7E0,
      accentColorArgb: 0xFF64FFD6,
    ),
    RocketPartOption(
      index: 6,
      name: 'Bumblebee Cap',
      primaryColorArgb: 0xFFFFD426,
      secondaryColorArgb: 0xFF2D2832,
      accentColorArgb: 0xFFFFF2A6,
    ),
    RocketPartOption(
      index: 7,
      name: 'Starburst Tip',
      primaryColorArgb: 0xFFE048B8,
      secondaryColorArgb: 0xFFFFDC4A,
      accentColorArgb: 0xFFFFF8C4,
    ),
    RocketPartOption(
      index: 8,
      name: 'Candy Swirl',
      primaryColorArgb: 0xFFFF4F6D,
      secondaryColorArgb: 0xFFFFFFFF,
      accentColorArgb: 0xFFFFB3C1,
    ),
    RocketPartOption(
      index: 9,
      name: 'Star Dome',
      primaryColorArgb: 0xFF2AA7F0,
      secondaryColorArgb: 0xFF9DF2FF,
      accentColorArgb: 0xFFFFE156,
    ),
  ];

  static const List<RocketPartOption> bodyOptions = <RocketPartOption>[
    RocketPartOption(
      index: 0,
      name: 'Sunny Classic',
      primaryColorArgb: 0xFFFFF6E4,
      secondaryColorArgb: 0xFFFFD63B,
      accentColorArgb: 0xFFE4DCC8,
    ),
    RocketPartOption(
      index: 1,
      name: 'Rainbow Stripes',
      primaryColorArgb: 0xFFFF595E,
      secondaryColorArgb: 0xFFFFCA3A,
      accentColorArgb: 0xFF1982C4,
    ),
    RocketPartOption(
      index: 2,
      name: 'Polka Party',
      primaryColorArgb: 0xFFBDE8FF,
      secondaryColorArgb: 0xFFFF6B9D,
      accentColorArgb: 0xFFFFD63B,
    ),
    RocketPartOption(
      index: 3,
      name: 'Starry Galaxy',
      primaryColorArgb: 0xFF2A2468,
      secondaryColorArgb: 0xFF6B3FD9,
      accentColorArgb: 0xFFFFE156,
    ),
    RocketPartOption(
      index: 4,
      name: 'Dino Scales',
      primaryColorArgb: 0xFF2ECC71,
      secondaryColorArgb: 0xFF1F9D55,
      accentColorArgb: 0xFFA3F78E,
    ),
    RocketPartOption(
      index: 5,
      name: 'Berry Hearts',
      primaryColorArgb: 0xFFFF8EC4,
      secondaryColorArgb: 0xFFFF3E7F,
      accentColorArgb: 0xFFFFE5F1,
    ),
    RocketPartOption(
      index: 6,
      name: 'Bumblebee Stripes',
      primaryColorArgb: 0xFFFFD63B,
      secondaryColorArgb: 0xFF2D2832,
      accentColorArgb: 0xFFFFF2A6,
    ),
    RocketPartOption(
      index: 7,
      name: 'Ocean Waves',
      primaryColorArgb: 0xFF2EC4E6,
      secondaryColorArgb: 0xFF1477B5,
      accentColorArgb: 0xFFE0FAFF,
    ),
    RocketPartOption(
      index: 8,
      name: 'Checker Racer',
      primaryColorArgb: 0xFFFF4B4B,
      secondaryColorArgb: 0xFFFFFFFF,
      accentColorArgb: 0xFF232B3A,
    ),
    RocketPartOption(
      index: 9,
      name: 'Golden Robot',
      primaryColorArgb: 0xFFFFC947,
      secondaryColorArgb: 0xFFD9951A,
      accentColorArgb: 0xFF64FFD6,
    ),
  ];

  static const List<RocketPartOption> finsOptions = <RocketPartOption>[
    RocketPartOption(
      index: 0,
      name: 'Classic Swept',
      primaryColorArgb: 0xFFFF594E,
      secondaryColorArgb: 0xFFE6453C,
      accentColorArgb: 0xFFFF9A8B,
    ),
    RocketPartOption(
      index: 1,
      name: 'Twin Jet Pods',
      primaryColorArgb: 0xFF326AD6,
      secondaryColorArgb: 0xFFB8C7E0,
      accentColorArgb: 0xFFFF9800,
    ),
    RocketPartOption(
      index: 2,
      name: 'Butterfly Wings',
      primaryColorArgb: 0xFFFF7EB6,
      secondaryColorArgb: 0xFFFFA94D,
      accentColorArgb: 0xFFFFF0A6,
    ),
    RocketPartOption(
      index: 3,
      name: 'Dragon Wings',
      primaryColorArgb: 0xFFD93848,
      secondaryColorArgb: 0xFF28B463,
      accentColorArgb: 0xFFFFD63B,
    ),
    RocketPartOption(
      index: 4,
      name: 'Lightning Bolts',
      primaryColorArgb: 0xFFFFE13B,
      secondaryColorArgb: 0xFF42C5FF,
      accentColorArgb: 0xFFFFFFFF,
    ),
    RocketPartOption(
      index: 5,
      name: 'Airplane Wings',
      primaryColorArgb: 0xFF3DA5F5,
      secondaryColorArgb: 0xFFEAF6FF,
      accentColorArgb: 0xFFFF595E,
    ),
    RocketPartOption(
      index: 6,
      name: 'Star Fins',
      primaryColorArgb: 0xFFFFD63B,
      secondaryColorArgb: 0xFFFF8F24,
      accentColorArgb: 0xFFFFF8C4,
    ),
    RocketPartOption(
      index: 7,
      name: 'Space Ring',
      primaryColorArgb: 0xFFAEC2DE,
      secondaryColorArgb: 0xFF64E3FF,
      accentColorArgb: 0xFFFFE156,
    ),
    RocketPartOption(
      index: 8,
      name: 'Springy Legs',
      primaryColorArgb: 0xFF4A7FE0,
      secondaryColorArgb: 0xFFFF6B5B,
      accentColorArgb: 0xFFD6E6FF,
    ),
    RocketPartOption(
      index: 9,
      name: 'Rainbow Plumes',
      primaryColorArgb: 0xFFFF595E,
      secondaryColorArgb: 0xFF8AC926,
      accentColorArgb: 0xFF9B5DE5,
    ),
  ];

  static const List<RocketPartOption> fireOptions = <RocketPartOption>[
    RocketPartOption(
      index: 0,
      name: 'Classic Flame',
      primaryColorArgb: 0xFFFF6D2E,
      secondaryColorArgb: 0xFFFFCE3B,
      accentColorArgb: 0xFFFFFCE0,
    ),
    RocketPartOption(
      index: 1,
      name: 'Rainbow Blast',
      primaryColorArgb: 0xFFFF595E,
      secondaryColorArgb: 0xFF3CC8FF,
      accentColorArgb: 0xFFFFE156,
    ),
    RocketPartOption(
      index: 2,
      name: 'Star Shower',
      primaryColorArgb: 0xFFFFD63B,
      secondaryColorArgb: 0xFFFFF8C4,
      accentColorArgb: 0xFFFF9800,
    ),
    RocketPartOption(
      index: 3,
      name: 'Bubble Jet',
      primaryColorArgb: 0xFF64D8FF,
      secondaryColorArgb: 0xFFFF9EE2,
      accentColorArgb: 0xFFFFFFFF,
    ),
    RocketPartOption(
      index: 4,
      name: 'Cotton Candy',
      primaryColorArgb: 0xFFFF9CE0,
      secondaryColorArgb: 0xFF8FE3FF,
      accentColorArgb: 0xFFFFFFFF,
    ),
    RocketPartOption(
      index: 5,
      name: 'Electric Bolts',
      primaryColorArgb: 0xFF3CE8FF,
      secondaryColorArgb: 0xFFFFEC42,
      accentColorArgb: 0xFFFFFFFF,
    ),
    RocketPartOption(
      index: 6,
      name: 'Heart Sparks',
      primaryColorArgb: 0xFFFF4D82,
      secondaryColorArgb: 0xFFFFA3C2,
      accentColorArgb: 0xFFFFE8F0,
    ),
    RocketPartOption(
      index: 7,
      name: 'Dragon Emerald',
      primaryColorArgb: 0xFF00D676,
      secondaryColorArgb: 0xFF9BFF64,
      accentColorArgb: 0xFFFFDF4A,
    ),
    RocketPartOption(
      index: 8,
      name: 'Galaxy Plasma',
      primaryColorArgb: 0xFF8F45FF,
      secondaryColorArgb: 0xFFFF5CE1,
      accentColorArgb: 0xFF5CF2FF,
    ),
    RocketPartOption(
      index: 9,
      name: 'Confetti Jet',
      primaryColorArgb: 0xFFFF595E,
      secondaryColorArgb: 0xFF42E2B8,
      accentColorArgb: 0xFFFFCA3A,
    ),
  ];

  /// Returns all 10 prebuilt part options for the specified [area].
  static List<RocketPartOption> optionsFor(RocketPartArea area) {
    switch (area) {
      case RocketPartArea.nose:
        return noseOptions;
      case RocketPartArea.body:
        return bodyOptions;
      case RocketPartArea.fins:
        return finsOptions;
      case RocketPartArea.fire:
        return fireOptions;
    }
  }

  /// Safely returns the part option at [index] (clamped to `0..9`) for [area].
  static RocketPartOption optionAt(RocketPartArea area, int index) {
    final list = optionsFor(area);
    return list[index.clamp(0, list.length - 1)];
  }
}
