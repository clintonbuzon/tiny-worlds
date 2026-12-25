import 'dart:math' as math;

/// The four customizable areas of a Tiny Worlds ocean boat.
enum BoatPartArea { hull, sail, captain, wake }

/// Metadata for a single prebuilt design option inside the Boat Builder.
class BoatPartOption {
  const BoatPartOption({
    required this.id,
    required this.name,
    required this.primaryColorArgb,
    required this.accentColorArgb,
  });

  final String id;
  final String name;
  final int primaryColorArgb;
  final int accentColorArgb;
}

/// Immutable customization choice across all 4 boat areas (each clamped 0..9).
class BoatDesign {
  const BoatDesign({
    int hullIndex = 0,
    int sailIndex = 0,
    int captainIndex = 0,
    int wakeIndex = 0,
  })  : hullIndex = hullIndex < 0 ? 0 : (hullIndex > 9 ? 9 : hullIndex),
        sailIndex = sailIndex < 0 ? 0 : (sailIndex > 9 ? 9 : sailIndex),
        captainIndex =
            captainIndex < 0 ? 0 : (captainIndex > 9 ? 9 : captainIndex),
        wakeIndex = wakeIndex < 0 ? 0 : (wakeIndex > 9 ? 9 : wakeIndex);

  /// Cheerful default tugboat design shown when Ocean Boats opens.
  const BoatDesign.defaultDesign()
      : hullIndex = 0,
        sailIndex = 0,
        captainIndex = 0,
        wakeIndex = 0;

  final int hullIndex;
  final int sailIndex;
  final int captainIndex;
  final int wakeIndex;

  BoatDesign copyWith({
    int? hullIndex,
    int? sailIndex,
    int? captainIndex,
    int? wakeIndex,
  }) {
    return BoatDesign(
      hullIndex: hullIndex ?? this.hullIndex,
      sailIndex: sailIndex ?? this.sailIndex,
      captainIndex: captainIndex ?? this.captainIndex,
      wakeIndex: wakeIndex ?? this.wakeIndex,
    );
  }

  /// Generates a fun surprise boat combination across all 4 areas.
  factory BoatDesign.random(math.Random rng) {
    return BoatDesign(
      hullIndex: rng.nextInt(BoatDesignCatalog.optionsPerArea),
      sailIndex: rng.nextInt(BoatDesignCatalog.optionsPerArea),
      captainIndex: rng.nextInt(BoatDesignCatalog.optionsPerArea),
      wakeIndex: rng.nextInt(BoatDesignCatalog.optionsPerArea),
    );
  }

  int indexFor(BoatPartArea area) {
    switch (area) {
      case BoatPartArea.hull:
        return hullIndex;
      case BoatPartArea.sail:
        return sailIndex;
      case BoatPartArea.captain:
        return captainIndex;
      case BoatPartArea.wake:
        return wakeIndex;
    }
  }

  BoatDesign withPart(BoatPartArea area, int index) {
    final clamped = index.clamp(0, BoatDesignCatalog.optionsPerArea - 1);
    switch (area) {
      case BoatPartArea.hull:
        return copyWith(hullIndex: clamped);
      case BoatPartArea.sail:
        return copyWith(sailIndex: clamped);
      case BoatPartArea.captain:
        return copyWith(captainIndex: clamped);
      case BoatPartArea.wake:
        return copyWith(wakeIndex: clamped);
    }
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is BoatDesign &&
            other.hullIndex == hullIndex &&
            other.sailIndex == sailIndex &&
            other.captainIndex == captainIndex &&
            other.wakeIndex == wakeIndex;
  }

  @override
  int get hashCode =>
      Object.hash(hullIndex, sailIndex, captainIndex, wakeIndex);

  @override
  String toString() =>
      'BoatDesign(hull: $hullIndex, sail: $sailIndex, captain: $captainIndex, wake: $wakeIndex)';
}

/// Catalog of exactly 10 prebuilt designs per area (40 total boat options).
class BoatDesignCatalog {
  BoatDesignCatalog._();

  static const int optionsPerArea = 10;

  static const List<BoatPartOption> hullOptions = <BoatPartOption>[
    BoatPartOption(
      id: 'classic_tug',
      name: 'Classic Tug',
      primaryColorArgb: 0xFFE6483B,
      accentColorArgb: 0xFFFFF5E1,
    ),
    BoatPartOption(
      id: 'pirate_ship',
      name: 'Pirate Ship',
      primaryColorArgb: 0xFF8C532A,
      accentColorArgb: 0xFFFFCA3A,
    ),
    BoatPartOption(
      id: 'rubber_ducky',
      name: 'Rubber Ducky',
      primaryColorArgb: 0xFFFFD93D,
      accentColorArgb: 0xFFFF8C24,
    ),
    BoatPartOption(
      id: 'shark_boat',
      name: 'Shark Boat',
      primaryColorArgb: 0xFF2B7DC4,
      accentColorArgb: 0xFFEFF8FF,
    ),
    BoatPartOption(
      id: 'unicorn_swan',
      name: 'Unicorn Swan',
      primaryColorArgb: 0xFFFFF8FF,
      accentColorArgb: 0xFFFF85C8,
    ),
    BoatPartOption(
      id: 'viking_dragon',
      name: 'Viking Dragon',
      primaryColorArgb: 0xFF249E6B,
      accentColorArgb: 0xFFFFC93C,
    ),
    BoatPartOption(
      id: 'rainbow_ferry',
      name: 'Rainbow Ferry',
      primaryColorArgb: 0xFFFF6E6E,
      accentColorArgb: 0xFF4CC9F0,
    ),
    BoatPartOption(
      id: 'dino_raft',
      name: 'Dino Raft',
      primaryColorArgb: 0xFF4CAF50,
      accentColorArgb: 0xFFA7E85B,
    ),
    BoatPartOption(
      id: 'ice_cream_boat',
      name: 'Ice Cream Boat',
      primaryColorArgb: 0xFFE2A86B,
      accentColorArgb: 0xFFFF8AC2,
    ),
    BoatPartOption(
      id: 'rescue_boat',
      name: 'Rescue Boat',
      primaryColorArgb: 0xFFFF6F26,
      accentColorArgb: 0xFFFFFFFF,
    ),
  ];

  static const List<BoatPartOption> sailOptions = <BoatPartOption>[
    BoatPartOption(
      id: 'striped_sail',
      name: 'Striped Sail',
      primaryColorArgb: 0xFFFF594E,
      accentColorArgb: 0xFFFFFFFF,
    ),
    BoatPartOption(
      id: 'pirate_sail',
      name: 'Pirate Sail',
      primaryColorArgb: 0xFF2B3144,
      accentColorArgb: 0xFFFFDE59,
    ),
    BoatPartOption(
      id: 'tug_cabin',
      name: 'Tug Cabin',
      primaryColorArgb: 0xFFFFF5E1,
      accentColorArgb: 0xFFE6483B,
    ),
    BoatPartOption(
      id: 'rainbow_sail',
      name: 'Rainbow Sail',
      primaryColorArgb: 0xFFFF6392,
      accentColorArgb: 0xFF39D0FF,
    ),
    BoatPartOption(
      id: 'castle_tower',
      name: 'Castle Tower',
      primaryColorArgb: 0xFF9C72FF,
      accentColorArgb: 0xFFFFD54F,
    ),
    BoatPartOption(
      id: 'beach_canopy',
      name: 'Beach Canopy',
      primaryColorArgb: 0xFF26C6DA,
      accentColorArgb: 0xFFFFD54F,
    ),
    BoatPartOption(
      id: 'butterfly_sail',
      name: 'Butterfly Sail',
      primaryColorArgb: 0xFFFF7CE5,
      accentColorArgb: 0xFF7AE8FF,
    ),
    BoatPartOption(
      id: 'radar_dome',
      name: 'Radar Dome',
      primaryColorArgb: 0xFFECF4FF,
      accentColorArgb: 0xFF2FA4F2,
    ),
    BoatPartOption(
      id: 'palm_tree',
      name: 'Palm Tree',
      primaryColorArgb: 0xFF3CC466,
      accentColorArgb: 0xFF9C6644,
    ),
    BoatPartOption(
      id: 'cupcake_cabin',
      name: 'Cupcake Cabin',
      primaryColorArgb: 0xFFFF8EC7,
      accentColorArgb: 0xFFFF3E55,
    ),
  ];

  static const List<BoatPartOption> captainOptions = <BoatPartOption>[
    BoatPartOption(
      id: 'sailor_bear',
      name: 'Sailor Bear',
      primaryColorArgb: 0xFF9C6644,
      accentColorArgb: 0xFFFFFFFF,
    ),
    BoatPartOption(
      id: 'pirate_kitty',
      name: 'Pirate Kitty',
      primaryColorArgb: 0xFFFFB76B,
      accentColorArgb: 0xFFE53935,
    ),
    BoatPartOption(
      id: 'captain_duck',
      name: 'Captain Duck',
      primaryColorArgb: 0xFFFFDE3B,
      accentColorArgb: 0xFF1E88E5,
    ),
    BoatPartOption(
      id: 'surfer_pup',
      name: 'Surfer Pup',
      primaryColorArgb: 0xFFC68A55,
      accentColorArgb: 0xFF26C6DA,
    ),
    BoatPartOption(
      id: 'captain_penguin',
      name: 'Captain Penguin',
      primaryColorArgb: 0xFF2E3A54,
      accentColorArgb: 0xFFFF8A2A,
    ),
    BoatPartOption(
      id: 'baby_dino',
      name: 'Baby Dino',
      primaryColorArgb: 0xFF4CD168,
      accentColorArgb: 0xFFFFC93C,
    ),
    BoatPartOption(
      id: 'space_bunny',
      name: 'Space Bunny',
      primaryColorArgb: 0xFFFCEEFF,
      accentColorArgb: 0xFF7B61FF,
    ),
    BoatPartOption(
      id: 'friendly_octopus',
      name: 'Friendly Octopus',
      primaryColorArgb: 0xFFA264FF,
      accentColorArgb: 0xFFFF9DE2,
    ),
    BoatPartOption(
      id: 'royal_frog',
      name: 'Royal Frog',
      primaryColorArgb: 0xFF63D458,
      accentColorArgb: 0xFFFFD54F,
    ),
    BoatPartOption(
      id: 'panda_explorer',
      name: 'Panda Explorer',
      primaryColorArgb: 0xFFFFFFFF,
      accentColorArgb: 0xFF333B4D,
    ),
  ];

  static const List<BoatPartOption> wakeOptions = <BoatPartOption>[
    BoatPartOption(
      id: 'foamy_waves',
      name: 'Foamy Waves',
      primaryColorArgb: 0xFFEAFBFF,
      accentColorArgb: 0xFF7CE8FF,
    ),
    BoatPartOption(
      id: 'rainbow_wake',
      name: 'Rainbow Wake',
      primaryColorArgb: 0xFFFF6E91,
      accentColorArgb: 0xFFFFE04A,
    ),
    BoatPartOption(
      id: 'giant_bubbles',
      name: 'Giant Bubbles',
      primaryColorArgb: 0xFFB0F2FF,
      accentColorArgb: 0xFFFFFFFF,
    ),
    BoatPartOption(
      id: 'golden_stars',
      name: 'Golden Stars',
      primaryColorArgb: 0xFFFFDC3C,
      accentColorArgb: 0xFFFF9E2C,
    ),
    BoatPartOption(
      id: 'pink_hearts',
      name: 'Pink Hearts',
      primaryColorArgb: 0xFFFF6EA8,
      accentColorArgb: 0xFFFFC2DC,
    ),
    BoatPartOption(
      id: 'jumping_fish',
      name: 'Jumping Fish',
      primaryColorArgb: 0xFFFF8A3D,
      accentColorArgb: 0xFF42D6FF,
    ),
    BoatPartOption(
      id: 'sea_glow',
      name: 'Sea Glow',
      primaryColorArgb: 0xFF4CFFD8,
      accentColorArgb: 0xFF38A3FF,
    ),
    BoatPartOption(
      id: 'mini_duckies',
      name: 'Mini Duckies',
      primaryColorArgb: 0xFFFFDF38,
      accentColorArgb: 0xFFFF8C24,
    ),
    BoatPartOption(
      id: 'flower_petals',
      name: 'Flower Petals',
      primaryColorArgb: 0xFFFF7DC4,
      accentColorArgb: 0xFFFFE15A,
    ),
    BoatPartOption(
      id: 'party_confetti',
      name: 'Party Confetti',
      primaryColorArgb: 0xFF9C5CFF,
      accentColorArgb: 0xFFFFD54F,
    ),
  ];

  static List<BoatPartOption> optionsFor(BoatPartArea area) {
    switch (area) {
      case BoatPartArea.hull:
        return hullOptions;
      case BoatPartArea.sail:
        return sailOptions;
      case BoatPartArea.captain:
        return captainOptions;
      case BoatPartArea.wake:
        return wakeOptions;
    }
  }

  static BoatPartOption optionAt(BoatPartArea area, int index) {
    final list = optionsFor(area);
    final safeIndex = index.clamp(0, list.length - 1);
    return list[safeIndex];
  }
}
