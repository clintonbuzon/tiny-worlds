/// Flight lifecycle phases for Rocket Adventure.
enum RocketPhase {
  onPad,
  countdown,
  ascending,
  spaceFloat,
  warping,
  descending,
  parachuteGlide,
  landed,
}

/// Sound effect cues emitted by the simulation engine and consumed by the UI layer.
enum SoundCue {
  countdownBeep,
  launchBlast,
  boostWhoosh,
  spinWhee,
  hornToot,
  starChime,
  parachutePop,
  ufoGiggle,
  landingFanfare,
  warpZoom,
  fireworkPop,
  colorMagic,
  musicJingle,
}

/// Expression shown on the friendly little astronaut inside the rocket porthole.
enum AstronautMood {
  happy,
  excited,
  starryEyed,
  giggling,
  waving,
  dancing,
}
