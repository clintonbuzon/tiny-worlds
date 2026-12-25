import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tiny_worlds/core/audio/sound_manager.dart';
import 'package:tiny_worlds/games/ocean_boats/models/boat_design.dart';
import 'package:tiny_worlds/games/ocean_boats/painters/custom_boat_renderer.dart';
import 'package:tiny_worlds/games/ocean_boats/ui/boat_creator_screen.dart';

void main() {
  group('BoatDesign & BoatDesignCatalog unit tests', () {
    test('catalog has exactly 10 distinct named options per area (40 total)', () {
      const expectedNames = <BoatPartArea, List<String>>{
        BoatPartArea.hull: <String>[
          'Classic Tug',
          'Pirate Ship',
          'Rubber Ducky',
          'Shark Boat',
          'Unicorn Swan',
          'Viking Dragon',
          'Rainbow Ferry',
          'Dino Raft',
          'Ice Cream Boat',
          'Rescue Boat',
        ],
        BoatPartArea.sail: <String>[
          'Striped Sail',
          'Pirate Sail',
          'Tug Cabin',
          'Rainbow Sail',
          'Castle Tower',
          'Beach Canopy',
          'Butterfly Sail',
          'Radar Dome',
          'Palm Tree',
          'Cupcake Cabin',
        ],
        BoatPartArea.captain: <String>[
          'Sailor Bear',
          'Pirate Kitty',
          'Captain Duck',
          'Surfer Pup',
          'Captain Penguin',
          'Baby Dino',
          'Space Bunny',
          'Friendly Octopus',
          'Royal Frog',
          'Panda Explorer',
        ],
        BoatPartArea.wake: <String>[
          'Foamy Waves',
          'Rainbow Wake',
          'Giant Bubbles',
          'Golden Stars',
          'Pink Hearts',
          'Jumping Fish',
          'Sea Glow',
          'Mini Duckies',
          'Flower Petals',
          'Party Confetti',
        ],
      };

      int totalCount = 0;
      for (final area in BoatPartArea.values) {
        final options = BoatDesignCatalog.optionsFor(area);
        expect(options.length, 10, reason: '$area must have exactly 10 options');
        expect(options.map((o) => o.name).toList(), expectedNames[area]);
        expect(options.map((o) => o.id).toSet().length, 10);
        totalCount += options.length;
      }
      expect(totalCount, 40);
    });

    test('defaultDesign starts at index 0 for every area', () {
      const design = BoatDesign.defaultDesign();
      expect(design.hullIndex, 0);
      expect(design.sailIndex, 0);
      expect(design.captainIndex, 0);
      expect(design.wakeIndex, 0);
    });

    test('constructor, copyWith, and withPart clamp indices to 0..9', () {
      const clampedHigh = BoatDesign(
        hullIndex: 99,
        sailIndex: 10,
        captainIndex: 15,
        wakeIndex: 100,
      );
      expect(
        clampedHigh,
        const BoatDesign(
          hullIndex: 9,
          sailIndex: 9,
          captainIndex: 9,
          wakeIndex: 9,
        ),
      );

      const clampedLow = BoatDesign(
        hullIndex: -1,
        sailIndex: -50,
        captainIndex: -3,
        wakeIndex: -9,
      );
      expect(clampedLow, const BoatDesign.defaultDesign());

      const base = BoatDesign(
        hullIndex: 2,
        sailIndex: 4,
        captainIndex: 6,
        wakeIndex: 8,
      );
      expect(base.indexFor(BoatPartArea.hull), 2);
      expect(base.indexFor(BoatPartArea.sail), 4);
      expect(base.indexFor(BoatPartArea.captain), 6);
      expect(base.indexFor(BoatPartArea.wake), 8);

      expect(
        base.withPart(BoatPartArea.sail, 7),
        const BoatDesign(
          hullIndex: 2,
          sailIndex: 7,
          captainIndex: 6,
          wakeIndex: 8,
        ),
      );
      expect(
        base.withPart(BoatPartArea.captain, 42).captainIndex,
        9,
      );
      expect(
        base.withPart(BoatPartArea.wake, -7).wakeIndex,
        0,
      );
      expect(
        base.copyWith(hullIndex: 5, wakeIndex: 1),
        const BoatDesign(
          hullIndex: 5,
          sailIndex: 4,
          captainIndex: 6,
          wakeIndex: 1,
        ),
      );
    });

    test('BoatDesign.random always stays within 0..9 and produces variety', () {
      final rng = math.Random(12345);
      final seen = <BoatDesign>{};
      for (int i = 0; i < 200; i++) {
        final d = BoatDesign.random(rng);
        expect(d.hullIndex, inInclusiveRange(0, 9));
        expect(d.sailIndex, inInclusiveRange(0, 9));
        expect(d.captainIndex, inInclusiveRange(0, 9));
        expect(d.wakeIndex, inInclusiveRange(0, 9));
        seen.add(d);
      }
      expect(seen.length, greaterThan(50));
    });

    test('operator == and hashCode match value equality', () {
      const a = BoatDesign(
        hullIndex: 1,
        sailIndex: 3,
        captainIndex: 5,
        wakeIndex: 9,
      );
      const b = BoatDesign(
        hullIndex: 1,
        sailIndex: 3,
        captainIndex: 5,
        wakeIndex: 9,
      );
      const c = BoatDesign(
        hullIndex: 1,
        sailIndex: 3,
        captainIndex: 5,
        wakeIndex: 4,
      );

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
    });

    test('CustomBoatRenderer paints all 10 hulls, sails, captains, wakes, flags, and 40 thumbnails', () {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);

      for (int i = 0; i < 10; i++) {
        CustomBoatRenderer.paintBoat(
          canvas,
          design: BoatDesign(
            hullIndex: i,
            sailIndex: i,
            captainIndex: i,
            wakeIndex: i,
          ),
          elapsedTime: i * 0.35 + 0.15,
          waveRockAngle: (i - 5) * 0.02,
          hornSquash: 0.8,
          lanternOn: true,
          showWakePreview: true,
          facingRight: i.isEven,
        );

        for (final area in BoatPartArea.values) {
          CustomBoatRenderer.paintPartThumbnail(
            canvas,
            const Size(64, 64),
            area: area,
            index: i,
            elapsedTime: i * 0.25,
          );
        }

        final wakeOpt = BoatDesignCatalog.optionAt(BoatPartArea.wake, i);
        for (final progress in const <double>[0.05, 0.45, 0.90]) {
          CustomBoatRenderer.paintWakeParticle(
            canvas,
            Offset(i * 18.0, progress * 40.0),
            wakeIndex: i,
            progress: progress,
            size: 18.0,
            colorArgb: wakeOpt.primaryColorArgb,
            seedAngle: i * 0.85,
          );
        }
      }

      // Explicit edge-case check with facingRight: false and lanternOn: true.
      CustomBoatRenderer.paintBoat(
        canvas,
        design: const BoatDesign(
          hullIndex: 4,
          sailIndex: 6,
          captainIndex: 7,
          wakeIndex: 1,
        ),
        elapsedTime: 1.2,
        hornSquash: 0.8,
        lanternOn: true,
        showWakePreview: true,
        facingRight: false,
      );

      final picture = recorder.endRecording();
      picture.dispose();
    });
  });

  group('BoatCreatorScreen widget tests', () {
    testWidgets(
      'tabs, selects options across all 4 areas, randomizes, taps stage, and sails returning updated BoatDesign at 430x880',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(430, 880);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final soundManager = SoundManager(enabled: false);
        addTearDown(soundManager.dispose);

        BoatDesign? poppedDesign;

        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    key: const ValueKey('open-boat-creator'),
                    onPressed: () async {
                      poppedDesign =
                          await Navigator.of(context).push<BoatDesign>(
                        MaterialPageRoute<BoatDesign>(
                          builder: (_) => BoatCreatorScreen(
                            initialDesign: const BoatDesign.defaultDesign(),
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

        await tester.tap(find.byKey(const ValueKey('open-boat-creator')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.text('Build Boat'), findsOneWidget);
        expect(find.byKey(const ValueKey('btn-random-boat')), findsOneWidget);
        expect(find.byKey(const ValueKey('btn-sail-custom-boat')), findsOneWidget);
        expect(find.byKey(const ValueKey('btn-back-boat-creator')), findsOneWidget);
        expect(find.text('Classic Tug'), findsOneWidget);

        // Tap Surprise randomizer.
        await tester.tap(find.byKey(const ValueKey('btn-random-boat')));
        await tester.pump(const Duration(milliseconds: 120));

        // Tap live ocean stage to blast boat horn & pop bubbles.
        await tester.tapAt(const Offset(215, 290));
        await tester.pump(const Duration(milliseconds: 120));

        // Select options across all 4 tabs explicitly.
        await tester.tap(find.byKey(const ValueKey('tab-boat-hull')));
        await tester.pump(const Duration(milliseconds: 100));
        for (int i = 0; i < 10; i++) {
          expect(find.byKey(ValueKey('option-boat-hull-$i')), findsOneWidget);
        }
        await tester.tap(find.byKey(const ValueKey('option-boat-hull-4')));
        await tester.pump(const Duration(milliseconds: 120));
        expect(find.text('Unicorn Swan'), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('tab-boat-sail')));
        await tester.pump(const Duration(milliseconds: 100));
        for (int i = 0; i < 10; i++) {
          expect(find.byKey(ValueKey('option-boat-sail-$i')), findsOneWidget);
        }
        await tester.tap(find.byKey(const ValueKey('option-boat-sail-9')));
        await tester.pump(const Duration(milliseconds: 120));
        expect(find.text('Cupcake Cabin'), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('tab-boat-captain')));
        await tester.pump(const Duration(milliseconds: 100));
        for (int i = 0; i < 10; i++) {
          expect(find.byKey(ValueKey('option-boat-captain-$i')), findsOneWidget);
        }
        await tester.tap(find.byKey(const ValueKey('option-boat-captain-7')));
        await tester.pump(const Duration(milliseconds: 120));
        expect(find.text('Friendly Octopus'), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('tab-boat-wake')));
        await tester.pump(const Duration(milliseconds: 100));
        for (int i = 0; i < 10; i++) {
          expect(find.byKey(ValueKey('option-boat-wake-$i')), findsOneWidget);
        }
        await tester.tap(find.byKey(const ValueKey('option-boat-wake-5')));
        await tester.pump(const Duration(milliseconds: 120));
        expect(find.text('Jumping Fish'), findsOneWidget);

        // SAIL MY BOAT! pops the updated BoatDesign.
        await tester.tap(find.byKey(const ValueKey('btn-sail-custom-boat')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(
          poppedDesign,
          const BoatDesign(
            hullIndex: 4,
            sailIndex: 9,
            captainIndex: 7,
            wakeIndex: 5,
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
        BoatDesign? returnedDesign = const BoatDesign(hullIndex: 3);

        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    key: const ValueKey('open-compact-boat'),
                    onPressed: () async {
                      returnedDesign =
                          await Navigator.of(context).push<BoatDesign>(
                        MaterialPageRoute<BoatDesign>(
                          builder: (_) => BoatCreatorScreen(
                            initialDesign: const BoatDesign(
                              hullIndex: 8,
                              sailIndex: 3,
                              captainIndex: 2,
                              wakeIndex: 7,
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

        await tester.tap(find.byKey(const ValueKey('open-compact-boat')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        // All 4 tabs and all 10 tiles are visible without scrolling at 400x720.
        for (final area in BoatPartArea.values) {
          expect(find.byKey(ValueKey('tab-boat-${area.name}')), findsOneWidget);
        }
        for (int i = 0; i < 10; i++) {
          expect(find.byKey(ValueKey('option-boat-hull-$i')), findsOneWidget);
        }
        expect(find.text('Ice Cream Boat'), findsOneWidget);

        // Verify switching tab labels renders zero overflow at 400px width.
        await tester.tap(find.byKey(const ValueKey('tab-boat-captain')));
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.text('Captain Duck'), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('tab-boat-wake')));
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.text('Mini Duckies'), findsOneWidget);

        // Back button pops null.
        await tester.tap(find.byKey(const ValueKey('btn-back-boat-creator')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(returnedDesign, isNull);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
