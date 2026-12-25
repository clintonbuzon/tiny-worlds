# Tiny Worlds 🚀🚂⛵

**Tiny Worlds** is a joyful, toddler-friendly Android multi-game app built with Flutter — designed especially for a **4-year-old** with zero reading required, zero fail states, big bouncy arcade buttons, and 23 warm procedural sound effects!

---

## 🎮 Playable Mini-Games (v0.5.0)

### 1. 🚀 Rocket Adventure — Fly to Space & Build Your Rocket!
- **4-Area Rocket Creator (40 designs):** Mix and match **Nose**, **Body**, **Fins**, and **animated Fire** (10 designs each) with a live preview & Surprise randomizer.
- **All 9 Solar System Destinations:** Swipe the destination strip in space to Rainbow Warp across **Mercury**, **Venus**, **Earth**, **Moon**, **Mars** (with a smiling Mars Rover!), **Jupiter** (with striped clouds & Great Red Spot!), **Saturn** (floating sky-dock pad & glowing rings!), **Uranus** (icy tilted rings!), and **Neptune** (deep sapphire windy skies & diamond sparkles!) and stamp all 9 worlds in your **Planet Passport**.
- **6 In-Flight Toy Buttons:** **BOOST**, **SPIN**, **HONK**, **POP** (fireworks), **MAGIC** (bubble shield glow), and **DANCE** (Space Disco jingle + music notes + golden star-sunglasses!).
- **Safe Parachute Landing:** Big pulsing **PARACHUTE!** button + automatic toddler-proof helper parachute so the rocket always lands safely.

### 2. 🚂 Choo-Choo Express — Build & Ride!
- **4-Area Train Builder (40 designs):** Mix and match **Engines** (10), **Cars** (10), **Wheels** (10), and **animated Smoke** (10 — fluffy clouds, bubbles, stars, hearts, music notes, fireworks, butterflies, cotton candy, confetti!) with a live chugging preview & Surprise randomizer.
- **Fun Side-Scrolling Mechanics:**
  - **STOP** & **GO! / FAST! / TURBO!** throttle controls.
  - **HOP!** makes the train do a hilarious **domino wave-ripple jump** (engine → Car 1 → Car 2!) popping overhead balloons!
  - **TOOT!** blows a warm musical steam-train whistle and blasts a puff of your custom smoke!
  - **POP!** drops colorful floating balloons & star balloons you can tap or jump into!
  - **WORLD!** switches between **Sunny Meadow**, **Beach Boardwalk**, **Snowy Mountain** (falling snow + snowman!), and **Starry Night** (fireflies + glowing headlight cone!).
  - **Longer Scenic Rides & Auto Station Slowdown:** Longer track stretches packed with bridges and tunnels between stops, plus gentle automatic slowdown & stopping at every station so you never miss a waiting animal friend!
  - **Stations & Animal Friends:** Stop at stations (or tap the waving animal!) so Benny Bear, Bouncy Bunny, Foxy, Panda, Leo Lion, Froggy, Pip Penguin, and Kitty hop aboard your train!

### 3. ⛵ Ocean Boats — Sail & Splash!
- **4-Area Boat Builder (40 designs):** Mix and match **Hulls** (10 — Classic Tug, Pirate Ship, Rubber Ducky, Shark Boat, Unicorn Swan, Viking Dragon, Rainbow Ferry, Dino Raft, Ice Cream Boat, Rescue Boat), **Sails & Cabins** (10), **animated waving Captains** (10), and **animated Wake/Splash trails** (10) with a live bobbing wave preview & Surprise randomizer.
- **Fun Split Sky & Underwater Mechanics:**
  - **Tap or drag anywhere** to steer your boat across the rolling waves — or tap sea creatures, bouncing surface toys, sunken treasures, and your boat horn directly!
  - **SAIL! / TURBO! / DRIFT** cycles gentle bobbing, cheerful cruising, and splashing turbo speed.
  - **SPRAY!** fires an arcing aqua-and-rainbow water cannon spray that bounces beach balls and rubber duckies.
  - **SCOOP!** drops a golden bubble-claw beneath the boat to reel up shimmering treasure chests, pearl clams, golden starfish, rainbow shells, and super duckies (guaranteed catch every time!).
  - **WHALE!** blasts a warm tugboat foghorn and calls a giant breaching smiling Blue Whale with leaping dolphins and a rainbow-heart spout.
  - **WAVE!** lifts your boat high over a giant curling surf wave for a thrilling splashdown.
  - **SEA!** cycles between **Sunny Lagoon**, **Golden Sunset**, **Rainbow Showers** (double-bright rainbow & sparkling rain!), and **Starry Glow** (aurora sky, glowing bioluminescence, lighthouse beams & warm boat bow lantern!).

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

To regenerate the 23 procedural `.wav` sound effects or illustrated launcher icons:
```bash
python3 tools/generate_sounds.py
python3 tools/generate_icon.py
```

---

## ➕ Adding Future Mini-Games

1. Create a new self-contained folder under `lib/games/<game_id>/`.
2. Add a `MiniGameDefinition` entry to `GameRegistry.games` in `lib/core/game_registry.dart` with `isPlayable: true`.
3. It automatically appears on the **Tiny Worlds** launcher hub!
