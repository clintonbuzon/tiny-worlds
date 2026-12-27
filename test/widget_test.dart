import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tiny_worlds/app/app.dart';
import 'package:tiny_worlds/core/audio/sound_manager.dart';
import 'package:tiny_worlds/core/storage/progress_store.dart';
import 'package:tiny_worlds/games/rocket_adventure/models/planet_world.dart';
import 'package:tiny_worlds/games/sky_pilots/engine/plane_sim_engine.dart';
import 'package:tiny_worlds/games/sky_pilots/ui/plane_game_screen.dart';

void main() {
  testWidgets(
      'Hub opens Rocket Adventure, builds custom rocket, shows all 9 planets at once without scrolling, and returns home',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(430, 880);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final soundManager = SoundManager(enabled: false);
    final progress = TinyWorldsProgress.inMemory();
    addTearDown(soundManager.dispose);
    addTearDown(progress.dispose);

    await tester.pumpWidget(
      TinyWorldsApp(soundManager: soundManager, progress: progress),
    );
    await tester.pump(const Duration(milliseconds: 200));

    // Verify hub title, progress badge, ALL FOUR playable game cards, and Dino Dig teaser.
    expect(find.text('Tiny Worlds'), findsOneWidget);
    expect(find.byKey(const ValueKey('hub-progress-badge')), findsOneWidget);
    expect(find.text('Rocket Adventure'), findsOneWidget);
    expect(find.text('Choo-Choo Express'), findsOneWidget);
    expect(find.text('Ocean Boats'), findsOneWidget);
    expect(find.text('Sky Pilots'), findsOneWidget);
    expect(find.text('Dino Dig'), findsOneWidget);
    expect(find.text('More Worlds Coming Soon'), findsOneWidget);

    // Tap the Rocket Adventure card.
    await tester.tap(find.text('Rocket Adventure'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));

    // On pad: mission pill, toy strip + Launch button should be visible.
    expect(find.byKey(const ValueKey('rocket-mission-pill')), findsOneWidget);
    expect(find.byKey(const ValueKey('btn-build-rocket')), findsOneWidget);
    expect(find.byKey(const ValueKey('btn-fireworks')), findsOneWidget);
    expect(find.byKey(const ValueKey('btn-launch')), findsOneWidget);

    // Top bar buttons remain anchored near top edge.
    expect(soundManager.isMuted.value, isFalse);
    final muteFinder = find.bySemanticsLabel('Mute sound');
    expect(tester.getTopLeft(muteFinder).dy, lessThan(80));
    await tester.tap(muteFinder);
    await tester.pump();
    expect(soundManager.isMuted.value, isTrue);

    final homeFinder = find.bySemanticsLabel('Home');
    expect(tester.getTopLeft(homeFinder).dy, lessThan(80));

    // Open Rocket Creator from pad, customize fire, and return!
    await tester.tap(find.byKey(const ValueKey('btn-build-rocket')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const ValueKey('btn-fly-custom-rocket')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('tab-area-fire')));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byKey(const ValueKey('option-fire-2')));
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.byKey(const ValueKey('btn-fly-custom-rocket')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const ValueKey('btn-launch')), findsOneWidget);
    expect(progress.rocketDesign.fireIndex, 2);

    // Tap Launch -> GO!
    await tester.tap(find.byKey(const ValueKey('btn-launch')));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byKey(const ValueKey('btn-blastoff-skip')));
    await tester.pump(const Duration(milliseconds: 150));

    // All 6 in-flight toy buttons should be visible!
    expect(find.byKey(const ValueKey('btn-boost')), findsOneWidget);
    expect(find.byKey(const ValueKey('btn-spin')), findsOneWidget);
    expect(find.byKey(const ValueKey('btn-honk')), findsOneWidget);
    expect(find.byKey(const ValueKey('btn-fireworks')), findsOneWidget);
    expect(find.byKey(const ValueKey('btn-paint')), findsOneWidget);
    expect(find.byKey(const ValueKey('btn-dance')), findsOneWidget);

    // Boost briefly into spaceFloat so the non-scrolling 9-planet grid appears.
    // Ticker clamps dt <= 0.05s per frame, so pump in 50ms increments.
    await tester.tap(find.byKey(const ValueKey('btn-boost')));
    for (int i = 0; i < 240; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      if (find.byKey(const ValueKey('planet-destination-grid')).evaluate().isNotEmpty) {
        break;
      }
      if (i % 20 == 0) {
        await tester.tap(find.byKey(const ValueKey('btn-boost')));
      }
    }
    expect(find.byKey(const ValueKey('planet-destination-grid')), findsOneWidget);

    // Verify ALL 9 solar system planets are visible simultaneously inside the
    // viewport bounds WITHOUT scrolling!
    for (final planet in PlanetId.values) {
      final planetFinder = find.byKey(ValueKey('btn-planet-${planet.name}'));
      expect(planetFinder, findsOneWidget);
      final rect = tester.getRect(planetFinder);
      expect(rect.left, greaterThanOrEqualTo(0));
      expect(rect.right, lessThanOrEqualTo(430));
      expect(rect.top, greaterThanOrEqualTo(0));
      expect(rect.bottom, lessThanOrEqualTo(880));
    }

    // Tap Jupiter directly without ensureVisible/scrolling!
    await tester.tap(find.byKey(const ValueKey('btn-planet-jupiter')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.textContaining('JUPITER'), findsOneWidget);

    // Return home.
    await tester.tap(find.bySemanticsLabel('Home'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('Choo-Choo Express'), findsOneWidget);
  });

  testWidgets(
      'Hub opens Choo-Choo Express, builds custom train, tests all 6 conductor buttons, and returns home',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(430, 880);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final soundManager = SoundManager(enabled: false);
    final progress = TinyWorldsProgress.inMemory();
    addTearDown(soundManager.dispose);
    addTearDown(progress.dispose);

    await tester.pumpWidget(
      TinyWorldsApp(soundManager: soundManager, progress: progress),
    );
    await tester.pump(const Duration(milliseconds: 200));

    // Tap Choo-Choo Express card.
    await tester.tap(find.text('Choo-Choo Express'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));

    // Top bar, route bar & 2x3 deck should be visible and anchored near top.
    final buildFinder = find.byKey(const ValueKey('btn-build-train'));
    expect(buildFinder, findsOneWidget);
    expect(tester.getTopLeft(buildFinder).dy, lessThan(80));
    expect(find.byKey(const ValueKey('train-route-bar')), findsOneWidget);
    expect(find.byKey(const ValueKey('btn-train-stop')), findsOneWidget);
    expect(find.byKey(const ValueKey('btn-train-go')), findsOneWidget);
    expect(find.byKey(const ValueKey('btn-train-jump')), findsOneWidget);
    expect(find.byKey(const ValueKey('btn-train-whistle')), findsOneWidget);
    expect(find.byKey(const ValueKey('btn-train-balloons')), findsOneWidget);
    expect(find.byKey(const ValueKey('btn-train-biome')), findsOneWidget);

    // Open Train Builder, pick Dino Engine + Butterflies Smoke, return!
    await tester.tap(buildFinder);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const ValueKey('btn-ride-custom-train')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('option-train-engine-3')));
    await tester.tap(find.byKey(const ValueKey('tab-train-smoke')));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byKey(const ValueKey('option-train-smoke-7')));
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.byKey(const ValueKey('btn-ride-custom-train')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(progress.trainDesign.engineIndex, 3);
    expect(progress.trainDesign.smokeIndex, 7);

    // Tap all fun conductor buttons without errors!
    await tester.tap(find.byKey(const ValueKey('btn-train-go')));
    await tester.tap(find.byKey(const ValueKey('btn-train-jump')));
    await tester.tap(find.byKey(const ValueKey('btn-train-whistle')));
    await tester.tap(find.byKey(const ValueKey('btn-train-balloons')));
    await tester.tap(find.byKey(const ValueKey('btn-train-biome')));
    await tester.pump(const Duration(milliseconds: 250));

    // Return home.
    await tester.tap(find.bySemanticsLabel('Home'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('Rocket Adventure'), findsOneWidget);
  });

  testWidgets(
      'Hub opens Ocean Boats, builds custom boat, tests all 6 captain buttons, and returns home',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(430, 880);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final soundManager = SoundManager(enabled: false);
    final progress = TinyWorldsProgress.inMemory();
    addTearDown(soundManager.dispose);
    addTearDown(progress.dispose);

    await tester.pumpWidget(
      TinyWorldsApp(soundManager: soundManager, progress: progress),
    );
    await tester.pump(const Duration(milliseconds: 200));

    // Tap Ocean Boats card.
    await tester.tap(find.text('Ocean Boats'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));

    // Top bar, treasure map strip & 2x3 deck should be visible.
    final buildFinder = find.byKey(const ValueKey('btn-build-boat'));
    expect(buildFinder, findsOneWidget);
    expect(tester.getTopLeft(buildFinder).dy, lessThan(80));
    expect(find.byKey(const ValueKey('boat-quest-strip')), findsOneWidget);
    expect(find.byKey(const ValueKey('btn-boat-sail')), findsOneWidget);
    expect(find.byKey(const ValueKey('btn-boat-cannon')), findsOneWidget);
    expect(find.byKey(const ValueKey('btn-boat-scoop')), findsOneWidget);
    expect(find.byKey(const ValueKey('btn-boat-whale')), findsOneWidget);
    expect(find.byKey(const ValueKey('btn-boat-wave')), findsOneWidget);
    expect(find.byKey(const ValueKey('btn-boat-sea')), findsOneWidget);

    // Open Boat Builder, pick Rubber Ducky hull, Rainbow Sail, Pirate Kitty, Mini Duckies splash!
    await tester.tap(buildFinder);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const ValueKey('btn-sail-custom-boat')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('option-boat-hull-2')));
    await tester.tap(find.byKey(const ValueKey('tab-boat-sail')));
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tap(find.byKey(const ValueKey('option-boat-sail-3')));
    await tester.tap(find.byKey(const ValueKey('tab-boat-captain')));
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tap(find.byKey(const ValueKey('option-boat-captain-1')));
    await tester.tap(find.byKey(const ValueKey('tab-boat-wake')));
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tap(find.byKey(const ValueKey('option-boat-wake-7')));
    await tester.pump(const Duration(milliseconds: 80));

    await tester.tap(find.byKey(const ValueKey('btn-sail-custom-boat')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(progress.boatDesign.hullIndex, 2);
    expect(progress.boatDesign.sailIndex, 3);
    expect(progress.boatDesign.captainIndex, 1);
    expect(progress.boatDesign.wakeIndex, 7);

    // Tap all 6 captain buttons and underwater world canvas without errors!
    await tester.tap(find.byKey(const ValueKey('btn-boat-sail')));
    await tester.tap(find.byKey(const ValueKey('btn-boat-cannon')));
    await tester.tap(find.byKey(const ValueKey('btn-boat-scoop')));
    await tester.tap(find.byKey(const ValueKey('btn-boat-whale')));
    await tester.tap(find.byKey(const ValueKey('btn-boat-wave')));
    await tester.tap(find.byKey(const ValueKey('btn-boat-sea')));
    await tester.tapAt(const Offset(240, 560));
    await tester.pump(const Duration(milliseconds: 300));

    // Return home.
    await tester.tap(find.bySemanticsLabel('Home'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('Ocean Boats'), findsOneWidget);
  });

  testWidgets(
      'Hub opens Sky Pilots, builds custom plane across all 4 tabs, tests all 6 pilot controls, and returns home',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(430, 880);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final soundManager = SoundManager(enabled: false);
    final progress = TinyWorldsProgress.inMemory();
    addTearDown(soundManager.dispose);
    addTearDown(progress.dispose);

    await tester.pumpWidget(
      TinyWorldsApp(soundManager: soundManager, progress: progress),
    );
    await tester.pump(const Duration(milliseconds: 200));

    // Scroll to Sky Pilots card if needed and open it.
    final skyPilotsCard = find.text('Sky Pilots');
    await tester.ensureVisible(skyPilotsCard);
    await tester.pump();
    await tester.tap(skyPilotsCard);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));

    // Top bar, mission checklist & 2x3 pilot deck should be visible.
    final buildFinder = find.byKey(const ValueKey('btn-build-plane'));
    expect(buildFinder, findsOneWidget);
    expect(tester.getTopLeft(buildFinder).dy, lessThan(80));
    expect(find.byKey(const ValueKey('plane-mission-strip')), findsOneWidget);
    expect(find.byKey(const ValueKey('btn-plane-up')), findsOneWidget);
    expect(find.byKey(const ValueKey('btn-plane-down')), findsOneWidget);
    expect(find.byKey(const ValueKey('btn-plane-drop')), findsOneWidget);
    expect(find.byKey(const ValueKey('btn-plane-loop')), findsOneWidget);
    expect(find.byKey(const ValueKey('btn-plane-turbo')), findsOneWidget);
    expect(find.byKey(const ValueKey('btn-plane-sky')), findsOneWidget);

    // Open Plane Builder and customize all 4 areas.
    await tester.tap(buildFinder);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const ValueKey('btn-fly-custom-plane')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('option-plane-body-3')));
    await tester.tap(find.byKey(const ValueKey('tab-plane-wings')));
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tap(find.byKey(const ValueKey('option-plane-wings-4')));
    await tester.tap(find.byKey(const ValueKey('tab-plane-pilot')));
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tap(find.byKey(const ValueKey('option-plane-pilot-6')));
    await tester.tap(find.byKey(const ValueKey('tab-plane-trail')));
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tap(find.byKey(const ValueKey('option-plane-trail-1')));
    await tester.pump(const Duration(milliseconds: 80));

    await tester.tap(find.byKey(const ValueKey('btn-fly-custom-plane')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(progress.planeDesign.bodyIndex, 3);
    expect(progress.planeDesign.wingsIndex, 4);
    expect(progress.planeDesign.pilotIndex, 6);
    expect(progress.planeDesign.trailIndex, 1);

    // Exercise all 6 pilot buttons and tap canvas without errors!
    await tester.tap(find.byKey(const ValueKey('btn-plane-up')));
    await tester.tap(find.byKey(const ValueKey('btn-plane-down')));
    await tester.tap(find.byKey(const ValueKey('btn-plane-drop')));
    await tester.tap(find.byKey(const ValueKey('btn-plane-loop')));
    await tester.tap(find.byKey(const ValueKey('btn-plane-turbo')));
    await tester.tap(find.byKey(const ValueKey('btn-plane-sky')));
    await tester.tapAt(const Offset(260, 320));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);

    // Return home.
    await tester.tap(find.bySemanticsLabel('Home'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('Sky Pilots'), findsOneWidget);
  });

  testWidgets(
      'PlaneGameScreen renders mission strip and Grand Airshow finale with zero overflow at compact 400x720',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final soundManager = SoundManager(enabled: false);
    final progress = TinyWorldsProgress.inMemory();
    final engine = PlaneSimEngine();
    addTearDown(soundManager.dispose);
    addTearDown(progress.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: PlaneGameScreen(
          soundManager: soundManager,
          progress: progress,
          engine: engine,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const ValueKey('plane-mission-strip')), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Complete all 3 air-drop deliveries via the engine to verify the finale card.
    for (int i = 0; i < engine.state.missionFound.length; i++) {
      engine.state.missionFound[i] = true;
    }
    for (final house in engine.state.houses) {
      house.delivered = true;
    }
    engine.state.deliveriesCount = engine.state.missionTargets.length;
    engine.state.flightCompleted = true;
    engine.state.bannerText = 'AIRSHOW FINALE!';
    engine.state.bannerTimer = 4.0;
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byKey(const ValueKey('plane-finale-card')), findsOneWidget);
    expect(find.byKey(const ValueKey('btn-plane-new-flight')), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Tap FLY AGAIN! and verify the flight resets cleanly.
    await tester.tap(find.byKey(const ValueKey('btn-plane-new-flight')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(engine.state.flightCompleted, isFalse);
    expect(engine.state.deliveriesCount, 0);
    expect(find.byKey(const ValueKey('plane-finale-card')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Hub renders progress badge with zero overflow at compact 400x720',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final soundManager = SoundManager(enabled: false);
    final progress = TinyWorldsProgress.inMemory()
      ..addStars(42)
      ..recordRocketMissionComplete(bonusStars: 3)
      ..recordTrainRouteComplete(bonusStars: 3);
    addTearDown(soundManager.dispose);
    addTearDown(progress.dispose);

    await tester.pumpWidget(
      TinyWorldsApp(soundManager: soundManager, progress: progress),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byKey(const ValueKey('hub-progress-badge')), findsOneWidget);
    expect(find.text('48'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

