/// Playable planetary destinations in Rocket Adventure.
enum PlanetId {
  earth,
  moon,
  mars,
  saturn,
}

/// Visual theme metadata for a planet (pure Dart ARGB ints so the simulation
/// engine stays decoupled from Flutter UI).
class PlanetTheme {
  const PlanetTheme({
    required this.id,
    required this.name,
    required this.shortLabel,
    required this.landingTitle,
    required this.badgeColorArgb,
    required this.skyTopArgb,
    required this.skyMidArgb,
    required this.skyBottomArgb,
    required this.farHillArgb,
    required this.nearHillTopArgb,
    required this.nearHillBottomArgb,
    required this.globeHighlightArgb,
    required this.globeMidArgb,
    required this.globeDarkArgb,
    required this.glowHaloArgb,
    required this.rimHighlightArgb,
    required this.towerColorArgb,
    required this.towerBraceArgb,
    required this.hasDaySky,
    required this.hasClouds,
    required this.hasBirds,
    required this.hasRings,
    required this.hasEarthInSky,
    required this.hasMarsRover,
    required this.hasFloatingPad,
  });

  final PlanetId id;
  final String name;
  final String shortLabel;
  final String landingTitle;
  final int badgeColorArgb;
  final int skyTopArgb;
  final int skyMidArgb;
  final int skyBottomArgb;
  final int farHillArgb;
  final int nearHillTopArgb;
  final int nearHillBottomArgb;
  final int globeHighlightArgb;
  final int globeMidArgb;
  final int globeDarkArgb;
  final int glowHaloArgb;
  final int rimHighlightArgb;
  final int towerColorArgb;
  final int towerBraceArgb;
  final bool hasDaySky;
  final bool hasClouds;
  final bool hasBirds;
  final bool hasRings;
  final bool hasEarthInSky;
  final bool hasMarsRover;
  final bool hasFloatingPad;

  static const List<PlanetTheme> all = <PlanetTheme>[
    earth,
    moon,
    mars,
    saturn,
  ];

  static const PlanetTheme earth = PlanetTheme(
    id: PlanetId.earth,
    name: 'Earth',
    shortLabel: 'EARTH',
    landingTitle: 'HOME ON EARTH!',
    badgeColorArgb: 0xFF2FA4F2,
    skyTopArgb: 0xFF288CE8,
    skyMidArgb: 0xFF69C2FF,
    skyBottomArgb: 0xFFB5ECFF,
    farHillArgb: 0xFF5CCB6B,
    nearHillTopArgb: 0xFF50C45F,
    nearHillBottomArgb: 0xFF319A45,
    globeHighlightArgb: 0xFF42C2FF,
    globeMidArgb: 0xFF1F87E5,
    globeDarkArgb: 0xFF0E4A9E,
    glowHaloArgb: 0xFF5CE1FF,
    rimHighlightArgb: 0xFFB5F4FF,
    towerColorArgb: 0xFFE55B4D,
    towerBraceArgb: 0xFFFF8F82,
    hasDaySky: true,
    hasClouds: true,
    hasBirds: true,
    hasRings: false,
    hasEarthInSky: false,
    hasMarsRover: false,
    hasFloatingPad: false,
  );

  static const PlanetTheme moon = PlanetTheme(
    id: PlanetId.moon,
    name: 'Moon',
    shortLabel: 'MOON',
    landingTitle: 'LANDED ON THE MOON!',
    badgeColorArgb: 0xFFE6DCA8,
    skyTopArgb: 0xFF070D28,
    skyMidArgb: 0xFF142152,
    skyBottomArgb: 0xFF2C3E7A,
    farHillArgb: 0xFFD9D5C3,
    nearHillTopArgb: 0xFFECE8D8,
    nearHillBottomArgb: 0xFFB8B29D,
    globeHighlightArgb: 0xFFFFFCEB,
    globeMidArgb: 0xFFE3D9B5,
    globeDarkArgb: 0xFFAFA482,
    glowHaloArgb: 0xFFFFF4BA,
    rimHighlightArgb: 0xFFFFFFFF,
    towerColorArgb: 0xFF9FB2CC,
    towerBraceArgb: 0xFFD5E1F0,
    hasDaySky: false,
    hasClouds: false,
    hasBirds: false,
    hasRings: false,
    hasEarthInSky: true,
    hasMarsRover: false,
    hasFloatingPad: false,
  );

  static const PlanetTheme mars = PlanetTheme(
    id: PlanetId.mars,
    name: 'Mars',
    shortLabel: 'MARS',
    landingTitle: 'LANDED ON MARS!',
    badgeColorArgb: 0xFFFF7A52,
    skyTopArgb: 0xFFB35742,
    skyMidArgb: 0xFFEB9062,
    skyBottomArgb: 0xFFFFD09E,
    farHillArgb: 0xFFD16843,
    nearHillTopArgb: 0xFFE67F53,
    nearHillBottomArgb: 0xFFAD4729,
    globeHighlightArgb: 0xFFFFA575,
    globeMidArgb: 0xFFE0643D,
    globeDarkArgb: 0xFF9E341C,
    glowHaloArgb: 0xFFFFAD7A,
    rimHighlightArgb: 0xFFFFDEC2,
    towerColorArgb: 0xFF5D7694,
    towerBraceArgb: 0xFF9BB4CF,
    hasDaySky: true,
    hasClouds: true,
    hasBirds: false,
    hasRings: false,
    hasEarthInSky: false,
    hasMarsRover: true,
    hasFloatingPad: false,
  );

  static const PlanetTheme saturn = PlanetTheme(
    id: PlanetId.saturn,
    name: 'Saturn',
    shortLabel: 'SATURN',
    landingTitle: 'LANDED ON SATURN!',
    badgeColorArgb: 0xFFFFC86B,
    skyTopArgb: 0xFF6B53A6,
    skyMidArgb: 0xFFD8979C,
    skyBottomArgb: 0xFFFFDFAA,
    farHillArgb: 0xFFEAB38E,
    nearHillTopArgb: 0xFFF7CE92,
    nearHillBottomArgb: 0xFFC98B6E,
    globeHighlightArgb: 0xFFFFDF9B,
    globeMidArgb: 0xFFF0A259,
    globeDarkArgb: 0xFFB86730,
    glowHaloArgb: 0xFFFFE49E,
    rimHighlightArgb: 0xFFFFF4D1,
    towerColorArgb: 0xFF9F7CE8,
    towerBraceArgb: 0xFFD5C2FF,
    hasDaySky: false,
    hasClouds: true,
    hasBirds: false,
    hasRings: true,
    hasEarthInSky: false,
    hasMarsRover: false,
    hasFloatingPad: true,
  );

  static PlanetTheme of(PlanetId id) {
    switch (id) {
      case PlanetId.earth:
        return earth;
      case PlanetId.moon:
        return moon;
      case PlanetId.mars:
        return mars;
      case PlanetId.saturn:
        return saturn;
    }
  }

  /// Returns the 3 neighbor planets to display around space around [current].
  static List<PlanetId> neighborsOf(PlanetId current) =>
      PlanetId.values.where((id) => id != current).toList(growable: false);
}

/// Cheerful paint themes cycled by the Magic Paint button.
class RocketColorScheme {
  const RocketColorScheme({
    required this.name,
    required this.bodyLightArgb,
    required this.bodyMidArgb,
    required this.bodyShadowArgb,
    required this.accentLightArgb,
    required this.accentMainArgb,
    required this.accentDarkArgb,
    required this.beltArgb,
    required this.portholeRimArgb,
  });

  final String name;
  final int bodyLightArgb;
  final int bodyMidArgb;
  final int bodyShadowArgb;
  final int accentLightArgb;
  final int accentMainArgb;
  final int accentDarkArgb;
  final int beltArgb;
  final int portholeRimArgb;

  static const List<RocketColorScheme> presets = <RocketColorScheme>[
    // 0: Sunny Coral (classic Sunny-1)
    RocketColorScheme(
      name: 'Sunny Coral',
      bodyLightArgb: 0xFFFFFDF7,
      bodyMidArgb: 0xFFFFF6E4,
      bodyShadowArgb: 0xFFE4DCC8,
      accentLightArgb: 0xFFFF7C6E,
      accentMainArgb: 0xFFFF594E,
      accentDarkArgb: 0xFFD93E35,
      beltArgb: 0xFFFFD63B,
      portholeRimArgb: 0xFF326AD6,
    ),
    // 1: Berry Candy
    RocketColorScheme(
      name: 'Berry Candy',
      bodyLightArgb: 0xFFFFF7FC,
      bodyMidArgb: 0xFFFFE6F4,
      bodyShadowArgb: 0xFFE5C4D8,
      accentLightArgb: 0xFFFF88CC,
      accentMainArgb: 0xFFFF4DA6,
      accentDarkArgb: 0xFFCC2B7E,
      beltArgb: 0xFF6EF0E6,
      portholeRimArgb: 0xFF8C52FF,
    ),
    // 2: Ocean Splash
    RocketColorScheme(
      name: 'Ocean Splash',
      bodyLightArgb: 0xFFF2FCFF,
      bodyMidArgb: 0xFFDDF6FF,
      bodyShadowArgb: 0xFFB8DCF0,
      accentLightArgb: 0xFF56CFFF,
      accentMainArgb: 0xFF1FA6EB,
      accentDarkArgb: 0xFF0E74B3,
      beltArgb: 0xFFFFDE59,
      portholeRimArgb: 0xFFFF6D4D,
    ),
    // 3: Dino Lime
    RocketColorScheme(
      name: 'Dino Lime',
      bodyLightArgb: 0xFFF7FFF2,
      bodyMidArgb: 0xFFE3FBD9,
      bodyShadowArgb: 0xFFC1E0B6,
      accentLightArgb: 0xFF7BE86B,
      accentMainArgb: 0xFF39C455,
      accentDarkArgb: 0xFF218F39,
      beltArgb: 0xFFFFB73B,
      portholeRimArgb: 0xFF249EE0,
    ),
    // 4: Galaxy Purple
    RocketColorScheme(
      name: 'Galaxy Purple',
      bodyLightArgb: 0xFFFAF5FF,
      bodyMidArgb: 0xFFEDE0FF,
      bodyShadowArgb: 0xFFD0BEEB,
      accentLightArgb: 0xFFC29BFF,
      accentMainArgb: 0xFF9356FF,
      accentDarkArgb: 0xFF622EC4,
      beltArgb: 0xFFFFE156,
      portholeRimArgb: 0xFF28D6C8,
    ),
    // 5: Bumblebee Gold
    RocketColorScheme(
      name: 'Bumblebee Gold',
      bodyLightArgb: 0xFFFFFEF0,
      bodyMidArgb: 0xFFFFF4BD,
      bodyShadowArgb: 0xFFE8D58A,
      accentLightArgb: 0xFFFFD84D,
      accentMainArgb: 0xFFFFAE19,
      accentDarkArgb: 0xFFC97E00,
      beltArgb: 0xFF2F3E5C,
      portholeRimArgb: 0xFF2F3E5C,
    ),
  ];
}
