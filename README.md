# Tiny Worlds 🚀🚂⛵✈️

**Tiny Worlds** is a joyful, toddler-friendly Android multi-game app built with Flutter — designed especially for a **4-year-old** with zero reading required, zero fail states, big bouncy arcade buttons, and 27 warm procedural sound effects!

---

## 🎮 Playable Mini-Games (v0.7.0)

### 1. 🚀 Rocket Adventure — Fly to Space & Build Your Rocket!
- **4-Area Rocket Creator (40 designs):** Mix and match **Nose**, **Body**, **Fins**, and **animated Fire** (10 designs each) with a live preview & Surprise randomizer — designs save automatically!
- **All 9 Solar System Destinations at Once:** Tap any world directly from the **2-row non-scrolling planet grid** in space to Rainbow Warp across **Mercury**, **Venus**, **Earth**, **Moon**, **Mars**, **Jupiter**, **Saturn**, **Uranus**, and **Neptune** and stamp all 9 worlds in your **Planet Passport**.
- **Delivery Missions & Parachute Bullseye:** Carry a pictured cargo gift (`Cake`, `Teddy`, `Pizza`, `Gift`, `Ice Cream`) to the pulsing golden target planet, and tap **PARACHUTE!** inside the glowing emerald Bullseye zone for a **3-Star Perfect Landing**!

### 2. 🚂 Choo-Choo Express — Build & Ride!
- **4-Area Train Builder (40 designs):** Mix and match **Engines**, **Cars**, **Wheels**, and **animated Smoke** (10 each) with live preview & saved designs.
- **3-Stop Journey Bar & Golden Conductor Stop:** Follow your mini engine across 3 station stops to the **Grand Party Station** finale! Long scenic rides feature bridges, tunnels, automatic gentle slowdown at stations, and a **3-Star Golden Conductor** bonus when you tap **STOP** inside the station zone.

### 3. ⛵ Ocean Boats — Sail & Splash!
- **4-Area Boat Builder (40 designs):** Mix and match **Hulls**, **Sails & Cabins**, waving **Captains**, and **Splash/Wake trails** (10 each) with live wave preview & saved designs.
- **3-Item Treasure Map & Aimed Scoop:** Watch the **golden sonar beam** below your boat and tap **SCOOP!** when a treasure aligns underneath (missing reels up a silly **Rubber Boot**, **Giggling Crab**, or **Tin Can**!). Complete all 3 map silhouettes to throw a **Treasure Island Party** with Whale fireworks!

### 4. ✈️ Sky Pilots — Fly & Loop!
- **4-Area Plane Builder (40 designs):** Mix and match **Bodies** (10 — Classic Biplane, Sky Jet, Bumblebee, Unicorn Wing, Shark Jet, Dragon Flyer, Rainbow Glider, Candy Plane, Rescue Plane, Starfighter), **Wings** (10), animated waving **Pilots** (10), and **Skywriting Trails** (10) with live flying preview & saved designs!
- **Active Airshow & Air-Drop Mechanics:**
  - **Fly freely up & down** by tapping/dragging anywhere in the sky or tapping **UP!** / **DOWN!**.
  - **Golden Sky Hoops:** Thread your plane through glowing hoops to build musical **Combo Streaks**!
  - **3-Stop Air-Drop Deliveries (`DROP!`):** Watch the glowing **drop-aim guide arc** below your plane and drop parachute gifts onto pulsing target landmarks (**Red Barn**, **Lighthouse**, **Castle**, **Party Tent**, **Treehouse**) — missing turns the gift into a funny rising balloon to pop! Complete all 3 to launch the **Grand Airshow Finale**!
  - **LOOP!**, **TURBO!**, and **SKY!** (4 skies: **Sunny Skies**, **Sunset Clouds**, **Rainbow Skies**, and **Starry Aurora** with aurora ribbon & plane headlight!).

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

To regenerate the 27 procedural `.wav` sound effects or illustrated launcher icons:
```bash
python3 tools/generate_sounds.py
python3 tools/generate_icon.py
```

---

## ➕ Adding Future Mini-Games

1. Create a new self-contained folder under `lib/games/<game_id>/`.
2. Add a `MiniGameDefinition` entry to `GameRegistry.games` in `lib/core/game_registry.dart` with `isPlayable: true`.
3. It automatically appears on the **Tiny Worlds** launcher hub!
