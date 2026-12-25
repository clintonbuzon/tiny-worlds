import 'dart:math' as math;

/// The four customizable areas of the Choo-Choo Express train.
enum TrainPartArea {
  engine,
  cars,
  wheels,
  smoke,
}

/// Visual metadata describing one prebuilt train part option.
class TrainPartOption {
  const TrainPartOption({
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

/// Immutable customization choice for all four areas of the train.
class TrainDesign {
  const TrainDesign({
    required this.engineIndex,
    required this.carIndex,
    required this.wheelsIndex,
    required this.smokeIndex,
  });

  const TrainDesign.defaultDesign()
      : engineIndex = 0,
        carIndex = 0,
        wheelsIndex = 0,
        smokeIndex = 0;

  final int engineIndex;
  final int carIndex;
  final int wheelsIndex;
  final int smokeIndex;

  static int _clamp(int value) => value.clamp(0, 9);

  TrainDesign copyWith({
    int? engineIndex,
    int? carIndex,
    int? wheelsIndex,
    int? smokeIndex,
  }) {
    return TrainDesign(
      engineIndex: _clamp(engineIndex ?? this.engineIndex),
      carIndex: _clamp(carIndex ?? this.carIndex),
      wheelsIndex: _clamp(wheelsIndex ?? this.wheelsIndex),
      smokeIndex: _clamp(smokeIndex ?? this.smokeIndex),
    );
  }

  factory TrainDesign.random(math.Random rng) {
    return TrainDesign(
      engineIndex: rng.nextInt(10),
      carIndex: rng.nextInt(10),
      wheelsIndex: rng.nextInt(10),
      smokeIndex: rng.nextInt(10),
    );
  }

  int indexFor(TrainPartArea area) {
    switch (area) {
      case TrainPartArea.engine:
        return engineIndex;
      case TrainPartArea.cars:
        return carIndex;
      case TrainPartArea.wheels:
        return wheelsIndex;
      case TrainPartArea.smoke:
        return smokeIndex;
    }
  }

  TrainDesign withPart(TrainPartArea area, int index) {
    switch (area) {
      case TrainPartArea.engine:
        return copyWith(engineIndex: index);
      case TrainPartArea.cars:
        return copyWith(carIndex: index);
      case TrainPartArea.wheels:
        return copyWith(wheelsIndex: index);
      case TrainPartArea.smoke:
        return copyWith(smokeIndex: index);
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TrainDesign &&
        other.engineIndex == engineIndex &&
        other.carIndex == carIndex &&
        other.wheelsIndex == wheelsIndex &&
        other.smokeIndex == smokeIndex;
  }

  @override
  int get hashCode =>
      Object.hash(engineIndex, carIndex, wheelsIndex, smokeIndex);

  @override
  String toString() =>
      'TrainDesign(engine: $engineIndex, car: $carIndex, wheels: $wheelsIndex, smoke: $smokeIndex)';
}

/// Catalog of 10 prebuilt designs for each of the 4 train areas (40 total).
class TrainDesignCatalog {
  TrainDesignCatalog._();

  static const List<TrainPartOption> engineOptions = <TrainPartOption>[
    TrainPartOption(
      index: 0,
      name: 'Classic Steam',
      primaryColorArgb: 0xFFE6483B,
      secondaryColorArgb: 0xFF2F3E5C,
      accentColorArgb: 0xFFFFD54F,
    ),
    TrainPartOption(
      index: 1,
      name: 'Sunny Express',
      primaryColorArgb: 0xFFFFB72B,
      secondaryColorArgb: 0xFFFF7A2F,
      accentColorArgb: 0xFFFFF59D,
    ),
    TrainPartOption(
      index: 2,
      name: 'Blue Bullet',
      primaryColorArgb: 0xFF2896F0,
      secondaryColorArgb: 0xFF144E94,
      accentColorArgb: 0xFF7BE8FF,
    ),
    TrainPartOption(
      index: 3,
      name: 'Dino Engine',
      primaryColorArgb: 0xFF42C462,
      secondaryColorArgb: 0xFF1D783B,
      accentColorArgb: 0xFFFFCA3A,
    ),
    TrainPartOption(
      index: 4,
      name: 'Unicorn Royal',
      primaryColorArgb: 0xFFFF85C8,
      secondaryColorArgb: 0xFF9C5CFF,
      accentColorArgb: 0xFFFFE156,
    ),
    TrainPartOption(
      index: 5,
      name: 'Rainbow Circus',
      primaryColorArgb: 0xFFFF595E,
      secondaryColorArgb: 0xFF1982C4,
      accentColorArgb: 0xFF8AC926,
    ),
    TrainPartOption(
      index: 6,
      name: 'Ocean Shark',
      primaryColorArgb: 0xFF4B89B8,
      secondaryColorArgb: 0xFF2B5170,
      accentColorArgb: 0xFFEBF6FF,
    ),
    TrainPartOption(
      index: 7,
      name: 'Bumblebee',
      primaryColorArgb: 0xFFFFD53B,
      secondaryColorArgb: 0xFF2A3244,
      accentColorArgb: 0xFFFFF6C2,
    ),
    TrainPartOption(
      index: 8,
      name: 'Galaxy Star',
      primaryColorArgb: 0xFF4B37A8,
      secondaryColorArgb: 0xFF191C4F,
      accentColorArgb: 0xFFFFDE59,
    ),
    TrainPartOption(
      index: 9,
      name: 'Candy Mint',
      primaryColorArgb: 0xFF39D2B4,
      secondaryColorArgb: 0xFFFF6E9E,
      accentColorArgb: 0xFFFFFFFF,
    ),
  ];

  static const List<TrainPartOption> carOptions = <TrainPartOption>[
    TrainPartOption(
      index: 0,
      name: 'Cozy Coach',
      primaryColorArgb: 0xFF2FA4F2,
      secondaryColorArgb: 0xFFFFD54F,
      accentColorArgb: 0xFFFFFFFF,
    ),
    TrainPartOption(
      index: 1,
      name: 'Safari Zoo',
      primaryColorArgb: 0xFF80C95A,
      secondaryColorArgb: 0xFFCC9958,
      accentColorArgb: 0xFFFFE156,
    ),
    TrainPartOption(
      index: 2,
      name: 'Circus Wagon',
      primaryColorArgb: 0xFFFF595E,
      secondaryColorArgb: 0xFFFFCA3A,
      accentColorArgb: 0xFF8E44AD,
    ),
    TrainPartOption(
      index: 3,
      name: 'Ice Cream',
      primaryColorArgb: 0xFFFFB2D6,
      secondaryColorArgb: 0xFFFFE5C2,
      accentColorArgb: 0xFF66E2FF,
    ),
    TrainPartOption(
      index: 4,
      name: 'Dino Nest',
      primaryColorArgb: 0xFF57C975,
      secondaryColorArgb: 0xFFA56D3F,
      accentColorArgb: 0xFFFFF4C4,
    ),
    TrainPartOption(
      index: 5,
      name: 'Rainbow Caboose',
      primaryColorArgb: 0xFF9C5CFF,
      secondaryColorArgb: 0xFF56CCF2,
      accentColorArgb: 0xFFFFE156,
    ),
    TrainPartOption(
      index: 6,
      name: 'Fish Tank',
      primaryColorArgb: 0xFF42C2FF,
      secondaryColorArgb: 0xFF1477B8,
      accentColorArgb: 0xFFFF9F43,
    ),
    TrainPartOption(
      index: 7,
      name: 'Toy Blocks',
      primaryColorArgb: 0xFFFF7A45,
      secondaryColorArgb: 0xFF3FA9F5,
      accentColorArgb: 0xFFFFD53B,
    ),
    TrainPartOption(
      index: 8,
      name: 'Royal Carriage',
      primaryColorArgb: 0xFF9E57FF,
      secondaryColorArgb: 0xFFFFD54F,
      accentColorArgb: 0xFFFF80AB,
    ),
    TrainPartOption(
      index: 9,
      name: 'Cupcake Car',
      primaryColorArgb: 0xFFFF70A6,
      secondaryColorArgb: 0xFFFAD2A5,
      accentColorArgb: 0xFF70E4EF,
    ),
  ];

  static const List<TrainPartOption> wheelsOptions = <TrainPartOption>[
    TrainPartOption(
      index: 0,
      name: 'Brass Spokes',
      primaryColorArgb: 0xFF3E4C66,
      secondaryColorArgb: 0xFFFFCA3A,
      accentColorArgb: 0xFFFF7043,
    ),
    TrainPartOption(
      index: 1,
      name: 'Golden Stars',
      primaryColorArgb: 0xFFFFC93C,
      secondaryColorArgb: 0xFFFFF199,
      accentColorArgb: 0xFF424B66,
    ),
    TrainPartOption(
      index: 2,
      name: 'Rainbow Spin',
      primaryColorArgb: 0xFFFF595E,
      secondaryColorArgb: 0xFF1982C4,
      accentColorArgb: 0xFF8AC926,
    ),
    TrainPartOption(
      index: 3,
      name: 'Peppermint',
      primaryColorArgb: 0xFFFF4D5E,
      secondaryColorArgb: 0xFFFFFFFF,
      accentColorArgb: 0xFFFFA3B1,
    ),
    TrainPartOption(
      index: 4,
      name: 'Daisy Flowers',
      primaryColorArgb: 0xFFFFFFFF,
      secondaryColorArgb: 0xFFFFC93C,
      accentColorArgb: 0xFF56C472,
    ),
    TrainPartOption(
      index: 5,
      name: 'Monster Tires',
      primaryColorArgb: 0xFF283044,
      secondaryColorArgb: 0xFF59E877,
      accentColorArgb: 0xFF6B7894,
    ),
    TrainPartOption(
      index: 6,
      name: 'Neon Rings',
      primaryColorArgb: 0xFF2BE3FF,
      secondaryColorArgb: 0xFFFF59D1,
      accentColorArgb: 0xFF1A2242,
    ),
    TrainPartOption(
      index: 7,
      name: 'Soap Bubbles',
      primaryColorArgb: 0xFF91ECFF,
      secondaryColorArgb: 0xFFFFFFFF,
      accentColorArgb: 0xFFFFC4EE,
    ),
    TrainPartOption(
      index: 8,
      name: 'Pink Hearts',
      primaryColorArgb: 0xFFFF5C9D,
      secondaryColorArgb: 0xFFFFB8D6,
      accentColorArgb: 0xFFFFFFFF,
    ),
    TrainPartOption(
      index: 9,
      name: 'Smiley Suns',
      primaryColorArgb: 0xFFFFD83B,
      secondaryColorArgb: 0xFFFF962E,
      accentColorArgb: 0xFF6E3B00,
    ),
  ];

  static const List<TrainPartOption> smokeOptions = <TrainPartOption>[
    TrainPartOption(
      index: 0,
      name: 'Fluffy Clouds',
      primaryColorArgb: 0xFFFFFFFF,
      secondaryColorArgb: 0xFFD9EDFF,
      accentColorArgb: 0xFFAAD6FF,
    ),
    TrainPartOption(
      index: 1,
      name: 'Rainbow Puffs',
      primaryColorArgb: 0xFFFF6B6B,
      secondaryColorArgb: 0xFFFFE156,
      accentColorArgb: 0xFF56CCF2,
    ),
    TrainPartOption(
      index: 2,
      name: 'Soap Bubbles',
      primaryColorArgb: 0xFF8CEEFF,
      secondaryColorArgb: 0xFFFFC9F0,
      accentColorArgb: 0xFFFFFFFF,
    ),
    TrainPartOption(
      index: 3,
      name: 'Golden Stars',
      primaryColorArgb: 0xFFFFDE59,
      secondaryColorArgb: 0xFFFFA938,
      accentColorArgb: 0xFFFFFFFF,
    ),
    TrainPartOption(
      index: 4,
      name: 'Pink Hearts',
      primaryColorArgb: 0xFFFF5C9D,
      secondaryColorArgb: 0xFFFF9EC4,
      accentColorArgb: 0xFFFFFFFF,
    ),
    TrainPartOption(
      index: 5,
      name: 'Music Notes',
      primaryColorArgb: 0xFF9C5CFF,
      secondaryColorArgb: 0xFF28D6C8,
      accentColorArgb: 0xFFFFD54F,
    ),
    TrainPartOption(
      index: 6,
      name: 'Mini Fireworks',
      primaryColorArgb: 0xFFFF4DA6,
      secondaryColorArgb: 0xFFFFE156,
      accentColorArgb: 0xFF56CCF2,
    ),
    TrainPartOption(
      index: 7,
      name: 'Butterflies',
      primaryColorArgb: 0xFFFF8F42,
      secondaryColorArgb: 0xFFB388FF,
      accentColorArgb: 0xFFFFE156,
    ),
    TrainPartOption(
      index: 8,
      name: 'Cotton Candy',
      primaryColorArgb: 0xFFFFA6D6,
      secondaryColorArgb: 0xFF9EE4FF,
      accentColorArgb: 0xFFFFF4FA,
    ),
    TrainPartOption(
      index: 9,
      name: 'Party Confetti',
      primaryColorArgb: 0xFF69F0AE,
      secondaryColorArgb: 0xFFFF6B6B,
      accentColorArgb: 0xFFFFE156,
    ),
  ];

  static List<TrainPartOption> optionsFor(TrainPartArea area) {
    switch (area) {
      case TrainPartArea.engine:
        return engineOptions;
      case TrainPartArea.cars:
        return carOptions;
      case TrainPartArea.wheels:
        return wheelsOptions;
      case TrainPartArea.smoke:
        return smokeOptions;
    }
  }

  static TrainPartOption optionAt(TrainPartArea area, int index) {
    final list = optionsFor(area);
    return list[index.clamp(0, list.length - 1)];
  }
}
