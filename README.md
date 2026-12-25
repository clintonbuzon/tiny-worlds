# Tiny Worlds 🚀

**Tiny Worlds** is a joyful, toddler-friendly Android multi-game app built with Flutter, starting with **Rocket Adventure**!

Designed especially for a **4-year-old**:
- **Zero reading required & zero fail states** — no crashes, no explosions, no game overs.
- **Big bouncy tactile arcade buttons** with soft glow pulses, spring animations, haptics, and 15 cheerful procedural sound effects.
- **4 playable planets** (**Earth**, **Moon**, **Mars**, and **Saturn**) with rainbow warp travel and a **Planet Passport**!
- **4-Area Rocket Creator (40 prebuilt designs!)** — mix and match **Nose**, **Body**, **Fins**, and **animated Fire** (10 cute designs each) before every launch!
- **Built for the long term** — modular `lib/games/<game_id>/` architecture registered in `lib/core/game_registry.dart` so future mini-games (Ocean Sub, Dino Dig, Choo-Choo Train, and more) slot right in.

---

## 🎮 Rocket Adventure Features (v0.2.0)

1. **Build Your Rocket (`🛠 BUILD`)**:
   - **Nose (10 designs):** Classic Coral, Royal Crown, Friendly Shark, Unicorn Horn, Dino Spikes, Galaxy Antenna, Bumblebee Cap, Starburst Tip, Candy Swirl, Star Dome.
   - **Body (10 designs):** Sunny Classic, Rainbow Stripes, Polka Party, Starry Galaxy, Dino Scales, Berry Hearts, Bumblebee Stripes, Ocean Waves, Checker Racer, Golden Robot.
   - **Fins (10 designs):** Classic Swept, Twin Jet Pods, Butterfly Wings, Dragon Wings, Lightning Bolts, Airplane Wings, Star Fins, Space Ring, Springy Legs, Rainbow Plumes.
   - **Animated Fire (10 designs):** Classic Flame, Rainbow Blast, Star Shower, Bubble Jet, Cotton Candy, Electric Bolts, Heart Sparks, Dragon Emerald, Galaxy Plasma, Confetti Jet.
   - Includes a **Surprise Randomize** button and live animated rocket preview!
2. **Launch & Countdown (`onPad` → `countdown`)**: Play with **BUILD**, **HONK**, or **POP** fireworks right on the pad, then smash **LAUNCH!** (tap again during 3-2-1 to blast off right away!).
3. **6 Playful In-Flight Buttons (`ascending` / `spaceFloat`)**:
   - **🔥 BOOST:** Rainbow turbo flames, star sparks, extra speed, and extra time in space.
   - **🌀 SPIN:** Joyful 360° barrel-roll flip with star confetti.
   - **🎺 HONK:** Silly cartoon double-toot, floating rainbow bubbles, and surprises nearby birds/satellites/UFO.
   - **🎆 POP:** Launches bursts of sparkling star fireworks anywhere in the sky!
   - **✨ MAGIC:** Cycles shimmering bubble-shield glow auras with sparkle bursts.
   - **🎵 DANCE:** Starts a Space Disco Party with a bouncing xylophone jingle, floating music notes, rocket dance sway, and **golden star-sunglasses** on the astronaut!
4. **Travel to Other Planets (`spaceFloat` → `warping` → new world)**:
   - Pick **Earth**, **Moon**, **Mars**, or **Saturn** from the glowing **Planet Destination Strip** (or tap directly on the neighbor planets floating in space!).
   - Zoom through a dazzling **Rainbow Warp Tunnel** and burst out over your new planet:
     - **🌍 Earth:** Sunny meadow, daisies, clouds, birds, hot-air balloons.
     - **🌙 Moon:** Starry night sky with Earth hanging overhead, silver cratered hills, golden star-flag.
     - **🔴 Mars:** Warm peach sunset, terracotta mesas, purple space crystals, and a cute **smiling Mars Rover**.
     - **🪐 Saturn:** Dreamy pastel cotton-candy sky with giant arching golden rings and a **floating rainbow sky-dock pad**.
5. **Safe Parachute Landing & Planet Passport (`descending` → `parachuteGlide` → `landed`)**:
   - Smash **PARACHUTE!** to pop a rainbow canopy (or let the automatic helper parachute deploy near the ground so it **never crashes**).
   - Collect **Planet Passport** stamps for every world you land on and blast off straight from your new planet with **FLY AGAIN!**!

---

## 📲 Install the APK on Android

1. Open the [**Releases**](https://github.com/clintonbuzon/tiny-worlds/releases) page and download the latest `tiny-worlds-v*.apk` on your Android phone or tablet.
2. Open the downloaded `.apk` and allow installing from your browser/files app if prompted.
3. Launch **Tiny Worlds** from your home screen!

---

## 🛠 Local Development

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

To regenerate the procedural `.wav` sound effects or illustrated launcher icons:
```bash
python3 tools/generate_sounds.py
python3 tools/generate_icon.py
```

---

## ➕ Adding Future Mini-Games

1. Create a new self-contained folder under `lib/games/<game_id>/`.
2. Add a `MiniGameDefinition` entry to `GameRegistry.games` in `lib/core/game_registry.dart` with `isPlayable: true`.
3. It automatically appears on the **Tiny Worlds** launcher hub!
