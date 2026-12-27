import 'dart:math' as math;

/// The four customizable areas of a Tiny Worlds airplane.
enum PlanePartArea { body, wings, pilot, trail }

/// Metadata for a single prebuilt design option inside the Plane Builder.
class PlanePartOption {
  const PlanePartOption({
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

/// Immutable customization choice across all 4 plane areas (each clamped 0..9).
class PlaneDesign {
  const PlaneDesign({
    int bodyIndex = 0,
    int wingsIndex = 0,
    int pilotIndex = 0,
    int trailIndex = 0,
  })  : bodyIndex = bodyIndex < 0 ? 0 : (bodyIndex > 9 ? 9 : bodyIndex),
        wingsIndex = wingsIndex < 0 ? 0 : (wingsIndex > 9 ? 9 : wingsIndex),
        pilotIndex = pilotIndex < 0 ? 0 : (pilotIndex > 9 ? 9 : pilotIndex),
        trailIndex = trailIndex < 0 ? 0 : (trailIndex > 9 ? 9 : trailIndex);

  /// Cheerful default classic red biplane shown when Sky Pilots opens.
  const PlaneDesign.defaultDesign()
      : bodyIndex = 0,
        wingsIndex = 0,
        pilotIndex = 0,
        trailIndex = 0;

  final int bodyIndex;
  final int wingsIndex;
  final int pilotIndex;
  final int trailIndex;

  PlaneDesign copyWith({
    int? bodyIndex,
    int? wingsIndex,
    int? pilotIndex,
    int? trailIndex,
  }) {
    return PlaneDesign(
      bodyIndex: bodyIndex ?? this.bodyIndex,
      wingsIndex: wingsIndex ?? this.wingsIndex,
      pilotIndex: pilotIndex ?? this.pilotIndex,
      trailIndex: trailIndex ?? this.trailIndex,
    );
  }

  /// Generates a fun surprise airplane combination across all 4 areas.
  factory PlaneDesign.random(math.Random rng) {
    return PlaneDesign(
      bodyIndex: rng.nextInt(PlaneDesignCatalog.optionsPerArea),
      wingsIndex: rng.nextInt(PlaneDesignCatalog.optionsPerArea),
      pilotIndex: rng.nextInt(PlaneDesignCatalog.optionsPerArea),
      trailIndex: rng.nextInt(PlaneDesignCatalog.optionsPerArea),
    );
  }

  int indexFor(PlanePartArea area) {
    switch (area) {
      case PlanePartArea.body:
        return bodyIndex;
      case PlanePartArea.wings:
        return wingsIndex;
      case PlanePartArea.pilot:
        return pilotIndex;
      case PlanePartArea.trail:
        return trailIndex;
    }
  }

  PlaneDesign withPart(PlanePartArea area, int index) {
    final clamped = index.clamp(0, PlaneDesignCatalog.optionsPerArea - 1);
    switch (area) {
      case PlanePartArea.body:
        return copyWith(bodyIndex: clamped);
      case PlanePartArea.wings:
        return copyWith(wingsIndex: clamped);
      case PlanePartArea.pilot:
        return copyWith(pilotIndex: clamped);
      case PlanePartArea.trail:
        return copyWith(trailIndex: clamped);
    }
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is PlaneDesign &&
            other.bodyIndex == bodyIndex &&
            other.wingsIndex == wingsIndex &&
            other.pilotIndex == pilotIndex &&
            other.trailIndex == trailIndex;
  }

  @override
  int get hashCode =>
      Object.hash(bodyIndex, wingsIndex, pilotIndex, trailIndex);

  @override
  String toString() =>
      'PlaneDesign(body: $bodyIndex, wings: $wingsIndex, pilot: $pilotIndex, trail: $trailIndex)';
}

/// Catalog of exactly 10 prebuilt designs per area (40 total plane options).
class PlaneDesignCatalog {
  PlaneDesignCatalog._();

  static const int optionsPerArea = 10;

  static const List<PlanePartOption> bodyOptions = <PlanePartOption>[
    PlanePartOption(
      id: 'classic_biplane',
      name: 'Classic Biplane',
      primaryColorArgb: 0xFFE6483B,
      accentColorArgb: 0xFFFFF5E1,
    ),
    PlanePartOption(
      id: 'sky_jet',
      name: 'Sky Jet',
      primaryColorArgb: 0xFF289EF5,
      accentColorArgb: 0xFFEAF6FF,
    ),
    PlanePartOption(
      id: 'bumblebee_plane',
      name: 'Bumblebee',
      primaryColorArgb: 0xFFFFD93D,
      accentColorArgb: 0xFF2B3144,
    ),
    PlanePartOption(
      id: 'unicorn_wing',
      name: 'Unicorn Wing',
      primaryColorArgb: 0xFFFFF8FF,
      accentColorArgb: 0xFFFF85C8,
    ),
    PlanePartOption(
      id: 'shark_jet',
      name: 'Shark Jet',
      primaryColorArgb: 0xFF247DC4,
      accentColorArgb: 0xFFFFFFFF,
    ),
    PlanePartOption(
      id: 'dragon_flyer',
      name: 'Dragon Flyer',
      primaryColorArgb: 0xFF2BB673,
      accentColorArgb: 0xFFFFCA3A,
    ),
    PlanePartOption(
      id: 'rainbow_glider',
      name: 'Rainbow Glider',
      primaryColorArgb: 0xFFFF6E7F,
      accentColorArgb: 0xFF4CC9F0,
    ),
    PlanePartOption(
      id: 'candy_plane',
      name: 'Candy Plane',
      primaryColorArgb: 0xFFFF8EC7,
      accentColorArgb: 0xFF7CF0D6,
    ),
    PlanePartOption(
      id: 'rescue_plane',
      name: 'Rescue Plane',
      primaryColorArgb: 0xFFFF7A26,
      accentColorArgb: 0xFFFFFFFF,
    ),
    PlanePartOption(
      id: 'starfighter',
      name: 'Starfighter',
      primaryColorArgb: 0xFF7B57E8,
      accentColorArgb: 0xFFFFDE59,
    ),
  ];

  static const List<PlanePartOption> wingsOptions = <PlanePartOption>[
    PlanePartOption(
      id: 'classic_wings',
      name: 'Classic Wings',
      primaryColorArgb: 0xFFFF594E,
      accentColorArgb: 0xFFFFDE59,
    ),
    PlanePartOption(
      id: 'double_biplane',
      name: 'Double Biplane',
      primaryColorArgb: 0xFFE85A4F,
      accentColorArgb: 0xFFFFF3D6,
    ),
    PlanePartOption(
      id: 'swept_jet',
      name: 'Swept Jet',
      primaryColorArgb: 0xFF39B5FF,
      accentColorArgb: 0xFFFFFFFF,
    ),
    PlanePartOption(
      id: 'rainbow_wings',
      name: 'Rainbow Wings',
      primaryColorArgb: 0xFFFF6392,
      accentColorArgb: 0xFF42D6FF,
    ),
    PlanePartOption(
      id: 'butterfly_wings',
      name: 'Butterfly Wings',
      primaryColorArgb: 0xFFFF7CE5,
      accentColorArgb: 0xFF7AE8FF,
    ),
    PlanePartOption(
      id: 'star_wings',
      name: 'Star Wings',
      primaryColorArgb: 0xFF6B4EFF,
      accentColorArgb: 0xFFFFE156,
    ),
    PlanePartOption(
      id: 'rocket_boosters',
      name: 'Rocket Boosters',
      primaryColorArgb: 0xFFFF6F26,
      accentColorArgb: 0xFFFFD54F,
    ),
    PlanePartOption(
      id: 'feather_wings',
      name: 'Feather Wings',
      primaryColorArgb: 0xFFFFFCF5,
      accentColorArgb: 0xFFFFD54F,
    ),
    PlanePartOption(
      id: 'turbo_props',
      name: 'Turbo Props',
      primaryColorArgb: 0xFF26C6DA,
      accentColorArgb: 0xFFFFB72B,
    ),
    PlanePartOption(
      id: 'heart_wings',
      name: 'Heart Wings',
      primaryColorArgb: 0xFFFF5C8A,
      accentColorArgb: 0xFFFFC2DC,
    ),
  ];

  static const List<PlanePartOption> pilotOptions = <PlanePartOption>[
    PlanePartOption(
      id: 'aviator_bear',
      name: 'Aviator Bear',
      primaryColorArgb: 0xFF9C6644,
      accentColorArgb: 0xFFE6483B,
    ),
    PlanePartOption(
      id: 'ace_kitty',
      name: 'Ace Kitty',
      primaryColorArgb: 0xFFFFB76B,
      accentColorArgb: 0xFFFF5E9C,
    ),
    PlanePartOption(
      id: 'captain_duck',
      name: 'Captain Duck',
      primaryColorArgb: 0xFFFFDE3B,
      accentColorArgb: 0xFF289EF5,
    ),
    PlanePartOption(
      id: 'sky_pup',
      name: 'Sky Pup',
      primaryColorArgb: 0xFFC68A55,
      accentColorArgb: 0xFF26C6DA,
    ),
    PlanePartOption(
      id: 'pilot_penguin',
      name: 'Pilot Penguin',
      primaryColorArgb: 0xFF2E3A54,
      accentColorArgb: 0xFF4CC9F0,
    ),
    PlanePartOption(
      id: 'dino_flyer',
      name: 'Dino Flyer',
      primaryColorArgb: 0xFF4CD168,
      accentColorArgb: 0xFFFFC93C,
    ),
    PlanePartOption(
      id: 'bunny_ace',
      name: 'Bunny Ace',
      primaryColorArgb: 0xFFFCEEFF,
      accentColorArgb: 0xFFFF85C0,
    ),
    PlanePartOption(
      id: 'super_frog',
      name: 'Super Frog',
      primaryColorArgb: 0xFF63D458,
      accentColorArgb: 0xFFFFD54F,
    ),
    PlanePartOption(
      id: 'panda_pilot',
      name: 'Panda Pilot',
      primaryColorArgb: 0xFFFFFFFF,
      accentColorArgb: 0xFF333B4D,
    ),
    PlanePartOption(
      id: 'astro_fox',
      name: 'Astro Fox',
      primaryColorArgb: 0xFFFF7A3B,
      accentColorArgb: 0xFF39D0FF,
    ),
  ];

  static const List<PlanePartOption> trailOptions = <PlanePartOption>[
    PlanePartOption(
      id: 'fluffy_contrail',
      name: 'Fluffy Contrail',
      primaryColorArgb: 0xFFFFFFFF,
      accentColorArgb: 0xFFD8F3FF,
    ),
    PlanePartOption(
      id: 'rainbow_ribbon',
      name: 'Rainbow Ribbon',
      primaryColorArgb: 0xFFFF6E91,
      accentColorArgb: 0xFFFFE04A,
    ),
    PlanePartOption(
      id: 'golden_stars',
      name: 'Golden Stars',
      primaryColorArgb: 0xFFFFDC3C,
      accentColorArgb: 0xFFFF9E2C,
    ),
    PlanePartOption(
      id: 'pink_hearts',
      name: 'Pink Hearts',
      primaryColorArgb: 0xFFFF6EA8,
      accentColorArgb: 0xFFFFC2DC,
    ),
    PlanePartOption(
      id: 'soap_bubbles',
      name: 'Soap Bubbles',
      primaryColorArgb: 0xFFB0F2FF,
      accentColorArgb: 0xFFFFFFFF,
    ),
    PlanePartOption(
      id: 'musical_notes',
      name: 'Music Notes',
      primaryColorArgb: 0xFF9C5CFF,
      accentColorArgb: 0xFFFFDE59,
    ),
    PlanePartOption(
      id: 'lightning_sparks',
      name: 'Sky Sparks',
      primaryColorArgb: 0xFF56E6FF,
      accentColorArgb: 0xFFFFF176,
    ),
    PlanePartOption(
      id: 'butterfly_flutter',
      name: 'Butterflies',
      primaryColorArgb: 0xFFFF7CE5,
      accentColorArgb: 0xFF7AE8FF,
    ),
    PlanePartOption(
      id: 'candy_sprinkles',
      name: 'Candy Swirls',
      primaryColorArgb: 0xFFFF8AC2,
      accentColorArgb: 0xFF7CF0D6,
    ),
    PlanePartOption(
      id: 'party_confetti',
      name: 'Party Confetti',
      primaryColorArgb: 0xFFFFB72B,
      accentColorArgb: 0xFF69F0AE,
    ),
  ];

  static List<PlanePartOption> optionsFor(PlanePartArea area) {
    switch (area) {
      case PlanePartArea.body:
        return bodyOptions;
      case PlanePartArea.wings:
        return wingsOptions;
      case PlanePartArea.pilot:
        return pilotOptions;
      case PlanePartArea.trail:
        return trailOptions;
    }
  }

  static PlanePartOption optionAt(PlanePartArea area, int index) {
    final list = optionsFor(area);
    final safeIndex = index.clamp(0, list.length - 1);
    return list[safeIndex];
  }
}
