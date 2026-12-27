import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tiny_worlds/core/audio/sound_manager.dart';
import 'package:tiny_worlds/games/sky_pilots/models/plane_design.dart';
import 'package:tiny_worlds/games/sky_pilots/painters/custom_plane_renderer.dart';
import 'package:tiny_worlds/games/sky_pilots/ui/plane_creator_screen.dart';

void main() {
  group('PlaneDesign & PlaneDesignCatalog unit tests', () {
    test('catalog has exactly 10 distinct named options per area (40 total)', () {
      const expectedNames = <PlanePartArea, List<String>>{
        PlanePartArea.body: <String>[
          'Classic Biplane',
          'Sky Jet',
          'Bumblebee',
          'Unicorn Wing',
          'Shark Jet',
          'Dragon Flyer',
          'Rainbow Glider',
          'Candy Plane',
          'Rescue Plane',
          'Starfighter',
        ],
        PlanePartArea.wings: <String>[
          'Classic Wings',
          'Double Biplane',
          'Swept Jet',
          'Rainbow Wings',
          'Butterfly Wings',
          'Star Wings',
          'Rocket Boosters',
          'Feather Wings',
          'Turbo Props',
          'Heart Wings',
        ],
        PlanePartArea.pilot: <String>[
          'Aviator Bear',
          'Ace Kitty',
          'Captain Duck',
          'Sky Pup',
          'Pilot Penguin',
          'Dino Flyer',
          'Bunny Ace',
          'Super Frog',
          'Panda Pilot',
          'Astro Fox',
        ],
        PlanePartArea.trail: <String>[
          'Fluffy Contrail',
          'Rainbow Ribbon',
          'Golden Stars',
          'Pink Hearts',
          'Soap Bubbles',
          'Music Notes',
          'Sky Sparks',
          'Butterflies',
          'Candy Swirls',
          'Party Confetti',
        ],
      };

      int totalCount = 0;
      for (final area in PlanePartArea.values) {
        final options = PlaneDesignCatalog.optionsFor(area);
        expect(options.length, 10, reason: '$area must have exactly 10 options');
        expect(options.map((o) => o.name).toList(), expectedNames[area]);
        expect(options.map((o) => o.id).toSet().length, 10);
        totalCount += options.length;
      }
      expect(totalCount, 40);
    });

    test('defaultDesign starts at index 0 for every area', () {
      const design = PlaneDesign.defaultDesign();
      expect(design.bodyIndex, 0);
      expect(design.wingsIndex, 0);
      expect(design.pilotIndex, 0);
      expect(design.trailIndex, 0);
    });

    test('constructor, copyWith, and withPart clamp indices to 0..9', () {
      const clampedHigh = PlaneDesign(
        bodyIndex: 99,
        wingsIndex: 10,
        pilotIndex: 15,
        trailIndex: 100,
      );
      expect(
        clampedHigh,
        const PlaneDesign(
          bodyIndex: 9,
          wingsIndex: 9,
          pilotIndex: 9,
          trailIndex: 9,
        ),
      );

      const clampedLow = PlaneDesign(
        bodyIndex: -1,
        wingsIndex: -50,
        pilotIndex: -3,
        trailIndex: -9,
      );
      expect(clampedLow, const PlaneDesign.defaultDesign());

      const base = PlaneDesign(
        bodyIndex: 2,
        wingsIndex: 4,
        pilotIndex: 6,
        trailIndex: 8,
      );
      expect(base.indexFor(PlanePartArea.body), 2);
      expect(base.indexFor(PlanePartArea.wings), 4);
      expect(base.indexFor(PlanePartArea.pilot), 6);
      expect(base.indexFor(PlanePartArea.trail), 8);

      expect(
        base.withPart(PlanePartArea.wings, 7),
        const PlaneDesign(
          bodyIndex: 2,
          wingsIndex: 7,
          pilotIndex: 6,
          trailIndex: 8,
        ),
      );
      expect(
        base.withPart(PlanePartArea.pilot, 42).pilotIndex,
        9,
      );
      expect(
        base.withPart(PlanePartArea.trail, -7).trailIndex,
        0,
      );
      expect(
        base.copyWith(bodyIndex: 5, trailIndex: 1),
        const PlaneDesign(
          bodyIndex: 5,
          wingsIndex: 4,
          pilotIndex: 6,
          trailIndex: 1,
        ),
      );
    });

    test('PlaneDesign.random always stays within 0..9 and produces variety', () {
      final rng = math.Random(202612);
      final seen = <PlaneDesign>{};
      for (int i = 0; i < 200; i++) {
        final d = PlaneDesign.random(rng);
        expect(d.bodyIndex, inInclusiveRange(0, 9));
        expect(d.wingsIndex, inInclusiveRange(0, 9));
        expect(d.pilotIndex, inInclusiveRange(0, 9));
        expect(d.trailIndex, inInclusiveRange(0, 9));
        seen.add(d);
      }
      expect(seen.length, greaterThan(50));
    });

    test('operator == and hashCode match value equality', () {
      const a = PlaneDesign(
        bodyIndex: 1,
        wingsIndex: 3,
        pilotIndex: 5,
        trailIndex: 9,
      );
      const b = PlaneDesign(
        bodyIndex: 1,
        wingsIndex: 3,
        pilotIndex: 5,
        trailIndex: 9,
      );
      const c = PlaneDesign(
        bodyIndex: 1,
        wingsIndex: 3,
        pilotIndex: 5,
        trailIndex: 4,
      );

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
      expect(a.toString(), contains('body: 1'));
    });

    test(
      'CustomPlaneRenderer paints all 10 bodies, wings, pilots, trails, turbo, headlight, honk, and 40 thumbnails',
      () {
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder);

        for (int i = 0; i < 10; i++) {
          CustomPlaneRenderer.paintPlane(
            canvas,
            design: PlaneDesign(
              bodyIndex: i,
              wingsIndex: i,
              pilotIndex: i,
              trailIndex: i,
            ),
            elapsedTime: i * 0.35 + 0.15,
            pitchAngle: (i - 5) * 0.03,
            propellerAngle: i * 1.15,
            honkSquash: 0.8,
            isTurbo: true,
            headlightOn: true,
            showTrailPreview: true,
          );

          for (final area in PlanePartArea.values) {
            CustomPlaneRenderer.paintPartThumbnail(
              canvas,
              const Size(64, 64),
              area: area,
              index: i,
              elapsedTime: i * 0.25,
            );
          }

          final trailOpt = PlaneDesignCatalog.optionAt(PlanePartArea.trail, i);
          for (final progress in const <double>[0.0, 0.05, 0.45, 0.90, 1.0]) {
            CustomPlaneRenderer.paintTrailParticle(
              canvas,
              Offset(i * 18.0, progress * 40.0),
              trailIndex: i,
              progress: progress,
              size: 18.0,
              colorArgb: trailOpt.primaryColorArgb,
              seedAngle: i * 0.85,
            );
          }
        }

        // Edge-case checks: zero-size thumbnail & default neutral flags.
        CustomPlaneRenderer.paintPartThumbnail(
          canvas,
          Size.zero,
          area: PlanePartArea.body,
          index: 0,
          elapsedTime: 0.0,
        );
        CustomPlaneRenderer.paintPlane(
          canvas,
          design: const PlaneDesign(
            bodyIndex: 3,
            wingsIndex: 4,
            pilotIndex: 9,
            trailIndex: 7,
          ),
          elapsedTime: 1.5,
          isTurbo: false,
          headlightOn: false,
          showTrailPreview: false,
        );

        final picture = recorder.endRecording();
        picture.dispose();
      },
    );
  });

  group('PlaneCreatorScreen widget tests', () {
    testWidgets(
      'tabs, selects options across all 4 areas, randomizes, taps stage, and flies returning updated PlaneDesign at 430x880',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(430, 880);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final soundManager = SoundManager(enabled: false);
        addTearDown(soundManager.dispose);

        PlaneDesign? poppedDesign;

        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    key: const ValueKey('open-plane-creator'),
                    onPressed: () async {
                      poppedDesign =
                          await Navigator.of(context).push<PlaneDesign>(
                        MaterialPageRoute<PlaneDesign>(
                          builder: (_) => PlaneCreatorScreen(
                            initialDesign: const PlaneDesign.defaultDesign(),
                            soundManager: soundManager,
                          ),
                        ),
                      );
                    },
                    child: const Text('Open'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.byKey(const ValueKey('open-plane-creator')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.text('Build Plane'), findsOneWidget);
        expect(find.byKey(const Key('btn-random-plane')), findsOneWidget);
        expect(find.byKey(const Key('btn-fly-custom-plane')), findsOneWidget);
        expect(find.byKey(const Key('btn-back-plane-creator')), findsOneWidget);
        expect(find.text('Classic Biplane'), findsOneWidget);

        // Tap Surprise randomizer.
        await tester.tap(find.byKey(const Key('btn-random-plane')));
        await tester.pump(const Duration(milliseconds: 120));

        // Tap live flying stage to trigger honk bounce & sparkles.
        await tester.tapAt(const Offset(215, 270));
        await tester.pump(const Duration(milliseconds: 120));

        // Select options across all 4 tabs explicitly.
        await tester.tap(find.byKey(const Key('tab-plane-body')));
        await tester.pump(const Duration(milliseconds: 100));
        for (int i = 0; i < 10; i++) {
          expect(find.byKey(ValueKey('option-plane-body-$i')), findsOneWidget);
        }
        await tester.tap(find.byKey(const ValueKey('option-plane-body-3')));
        await tester.pump(const Duration(milliseconds: 120));
        expect(find.text('Unicorn Wing'), findsOneWidget);

        await tester.tap(find.byKey(const Key('tab-plane-wings')));
        await tester.pump(const Duration(milliseconds: 100));
        for (int i = 0; i < 10; i++) {
          expect(find.byKey(ValueKey('option-plane-wings-$i')), findsOneWidget);
        }
        await tester.tap(find.byKey(const ValueKey('option-plane-wings-6')));
        await tester.pump(const Duration(milliseconds: 120));
        expect(find.text('Rocket Boosters'), findsOneWidget);

        await tester.tap(find.byKey(const Key('tab-plane-pilot')));
        await tester.pump(const Duration(milliseconds: 100));
        for (int i = 0; i < 10; i++) {
          expect(find.byKey(ValueKey('option-plane-pilot-$i')), findsOneWidget);
        }
        await tester.tap(find.byKey(const ValueKey('option-plane-pilot-9')));
        await tester.pump(const Duration(milliseconds: 120));
        expect(find.text('Astro Fox'), findsOneWidget);

        await tester.tap(find.byKey(const Key('tab-plane-trail')));
        await tester.pump(const Duration(milliseconds: 100));
        for (int i = 0; i < 10; i++) {
          expect(find.byKey(ValueKey('option-plane-trail-$i')), findsOneWidget);
        }
        await tester.tap(find.byKey(const ValueKey('option-plane-trail-7')));
        await tester.pump(const Duration(milliseconds: 120));
        expect(find.text('Butterflies'), findsOneWidget);

        // FLY MY PLANE! pops the updated PlaneDesign.
        await tester.tap(find.byKey(const Key('btn-fly-custom-plane')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(
          poppedDesign,
          const PlaneDesign(
            bodyIndex: 3,
            wingsIndex: 6,
            pilotIndex: 9,
            trailIndex: 7,
          ),
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'renders cleanly with zero overflow at compact 400x720 and Back pops null',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(400, 720);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final soundManager = SoundManager(enabled: false);
        addTearDown(soundManager.dispose);

        // Sentinel so we verify pop returned null rather than never running.
        PlaneDesign? returnedDesign = const PlaneDesign(bodyIndex: 4);

        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    key: const ValueKey('open-compact-plane'),
                    onPressed: () async {
                      returnedDesign =
                          await Navigator.of(context).push<PlaneDesign>(
                        MaterialPageRoute<PlaneDesign>(
                          builder: (_) => PlaneCreatorScreen(
                            initialDesign: const PlaneDesign(
                              bodyIndex: 7,
                              wingsIndex: 4,
                              pilotIndex: 2,
                              trailIndex: 8,
                            ),
                            soundManager: soundManager,
                          ),
                        ),
                      );
                    },
                    child: const Text('Open'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.byKey(const ValueKey('open-compact-plane')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        // All 4 tabs and all 10 tiles are visible without scrolling at 400x720.
        for (final area in PlanePartArea.values) {
          expect(find.byKey(Key('tab-plane-${area.name}')), findsOneWidget);
        }
        for (int i = 0; i < 10; i++) {
          expect(find.byKey(ValueKey('option-plane-body-$i')), findsOneWidget);
        }
        expect(find.text('Candy Plane'), findsOneWidget);

        // Tap Surprise & stage at compact viewport to verify zero overflow.
        await tester.tap(find.byKey(const Key('btn-random-plane')));
        await tester.pump(const Duration(milliseconds: 100));
        await tester.tapAt(const Offset(200, 210));
        await tester.pump(const Duration(milliseconds: 100));

        // Verify switching through every tab renders zero overflow at 400x720.
        await tester.tap(find.byKey(const Key('tab-plane-wings')));
        await tester.pump(const Duration(milliseconds: 100));
        await tester.tap(find.byKey(const Key('option-plane-wings-1')));
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.text('Double Biplane'), findsOneWidget);

        await tester.tap(find.byKey(const Key('tab-plane-pilot')));
        await tester.pump(const Duration(milliseconds: 100));
        await tester.tap(find.byKey(const Key('option-plane-pilot-2')));
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.text('Captain Duck'), findsOneWidget);

        await tester.tap(find.byKey(const Key('tab-plane-trail')));
        await tester.pump(const Duration(milliseconds: 100));
        await tester.tap(find.byKey(const Key('option-plane-trail-8')));
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.text('Candy Swirls'), findsOneWidget);

        // Back button pops null.
        await tester.tap(find.byKey(const Key('btn-back-plane-creator')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(returnedDesign, isNull);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
