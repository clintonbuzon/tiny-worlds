# Tiny Worlds 🚀

**Tiny Worlds** is a joyful, toddler-friendly Android multi-game app built with Flutter, starting with its very first playable mini-game: **Rocket Adventure**!

Designed especially for a **4-year-old**:
- **Zero reading required & zero fail states** — no crashes, no explosions, no game overs.
- **Big bouncy tactile arcade buttons** with soft glow pulses, spring animations, haptics, and cheerful procedural sound effects.
- **Storybook illustrated graphics** featuring a cute smiling astronaut, glowing curved Earth from outer space, smiling Moon, ringed Saturn, Mars, and a waving green alien UFO.
- **Built for the long term** — modular `lib/games/<game_id>/` architecture registered in `lib/core/game_registry.dart` so future mini-games (Ocean Sub, Dino Dig, Choo-Choo Train, and more) slot right in.

---

## 🎮 Rocket Adventure Features (v0.1.0 Demo)

1. **Launchpad (`onPad` → `countdown`)**: Press the giant **LAUNCH!** button (tap again to skip countdown and blast off right away!).
2. **Climb into Outer Space (`ascending` → `spaceFloat`)**:
   - **BOOST**: Rainbow turbo flame burst, extra speed, and more time floating in space!
   - **SPIN**: Playful 360° barrel-roll flip with star confetti!
   - **HONK**: Silly cartoon double-toot, floating rainbow bubbles, and surprises nearby birds/satellites/UFO!
   - Tap clouds to puff them, tap stars to chime & collect, tap the UFO for a rainbow tractor beam and alien giggle, or drag anywhere in the sky to steer left & right.
   - See the **curved glowing Earth below**, smiling cratered Moon, ringed Saturn, and orange Mars!
3. **Return & Parachute (`descending` → `parachuteGlide`)**:
   - Tap **GO HOME** in space (or wait ~9 seconds for an automatic gentle return).
   - Smash the giant **PARACHUTE!** button to pop open a colorful striped rainbow parachute.
   - Toddler safety net: if the parachute isn't pressed in time, a friendly helper parachute opens automatically before the ground so the rocket **always lands safely**.
4. **Happy Landing (`landed`)**: Dual confetti cannons, stars collected count, and instant **FLY AGAIN!**.

---

## 📲 Install the Demo APK on Android

1. Open the [**Releases**](https://github.com/clintonbuzon/tiny-worlds/releases) page and download `tiny-worlds-v0.1.0-demo.apk` on your Android phone or tablet.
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
