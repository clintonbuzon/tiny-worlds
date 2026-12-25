import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tiny_worlds/core/audio/sound_manager.dart';
import 'package:tiny_worlds/games/rocket_adventure/models/rocket_design.dart';
import 'package:tiny_worlds/games/rocket_adventure/models/rocket_phase.dart';
import 'package:tiny_worlds/games/rocket_adventure/painters/custom_rocket_renderer.dart';
import 'package:tiny_worlds/games/rocket_adventure/ui/rocket_creator_screen.dart';

void main() {
  group('RocketDesign & RocketDesignCatalog unit tests', () {
    test('catalog has exactly 10 distinct named options for every area', () {
      const expectedNames = <RocketPartArea, List<String>>{
        RocketPartArea.nose: <String>[
          'Classic Coral',
          'Royal Crown',
          'Friendly Shark',
          'Unicorn Horn',
          'Dino Spikes',
          'Galaxy Antenna',
          'Bumblebee Cap',
          'Starburst Tip',
          'Candy Swirl',
          'Star Dome',
        ],
        RocketPartArea.body: <String>[
          'Sunny Classic',
          'Rainbow Stripes',
          'Polka Party',
          'Starry Galaxy',
          'Dino Scales',
          'Berry Hearts',
          'Bumblebee Stripes',
          'Ocean Waves',
          'Checker Racer',
          'Golden Robot',
        ],
        RocketPartArea.fins: <String>[
          'Classic Swept',
          'Twin Jet Pods',
          'Butterfly Wings',
          'Dragon Wings',
          'Lightning Bolts',
          'Airplane Wings',
          'Star Fins',
          'Space Ring',
          'Springy Legs',
          'Rainbow Plumes',
        ],
        RocketPartArea.fire: <String>[
          'Classic Flame',
          'Rainbow Blast',
          'Star Shower',
          'Bubble Jet',
          'Cotton Candy',
          'Electric Bolts',
          'Heart Sparks',
          'Dragon Emerald',
          'Galaxy Plasma',
          'Confetti Jet',
        ],
      };

      for (final area in RocketPartArea.values) {
        final options = RocketDesignCatalog.optionsFor(area);
        expect(options.length, 10, reason: '$area must have exactly 10 options');
        expect(
          options.map((o) => o.index).toList(),
          List<int>.generate(10, (i) => i),
        );
        expect(options.map((o) => o.name).toList(), expectedNames[area]);
        expect(options.map((o) => o.name).toSet().length, 10);
      }
    });

    test('defaultDesign starts at index 0 for every area', () {
      const design = RocketDesign.defaultDesign();
      expect(design.noseIndex, 0);
      expect(design.bodyIndex, 0);
      expect(design.finsIndex, 0);
      expect(design.fireIndex, 0);
    });

    test('copyWith clamps all indices to 0..9', () {
      const base = RocketDesign(
        noseIndex: 2,
        bodyIndex: 4,
        finsIndex: 6,
        fireIndex: 8,
      );

      final clampedHigh = base.copyWith(
        noseIndex: 99,
        bodyIndex: 10,
        finsIndex: 15,
        fireIndex: 100,
      );
      expect(
        clampedHigh,
        const RocketDesign(
          noseIndex: 9,
          bodyIndex: 9,
          finsIndex: 9,
          fireIndex: 9,
        ),
      );

      final clampedLow = base.copyWith(
        noseIndex: -1,
        bodyIndex: -50,
        finsIndex: -3,
        fireIndex: -9,
      );
      expect(clampedLow, const RocketDesign.defaultDesign());

      final partial = base.copyWith(fireIndex: 3);
      expect(
        partial,
        const RocketDesign(
          noseIndex: 2,
          bodyIndex: 4,
          finsIndex: 6,
          fireIndex: 3,
        ),
      );
    });

    test('RocketDesign.random always produces indices within 0..9', () {
      final rng = math.Random(42);
      final seen = <RocketDesign>{};
      for (int i = 0; i < 200; i++) {
        final d = RocketDesign.random(rng);
        expect(d.noseIndex, inInclusiveRange(0, 9));
        expect(d.bodyIndex, inInclusiveRange(0, 9));
        expect(d.finsIndex, inInclusiveRange(0, 9));
        expect(d.fireIndex, inInclusiveRange(0, 9));
        seen.add(d);
      }
      expect(seen.length, greaterThan(50));
    });

    test('operator == and hashCode match value equality', () {
      const a = RocketDesign(
        noseIndex: 1,
        bodyIndex: 3,
        finsIndex: 5,
        fireIndex: 9,
      );
      const b = RocketDesign(
        noseIndex: 1,
        bodyIndex: 3,
        finsIndex: 5,
        fireIndex: 9,
      );
      const c = RocketDesign(
        noseIndex: 1,
        bodyIndex: 3,
        finsIndex: 5,
        fireIndex: 8,
      );

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
    });

    test('CustomRocketRenderer paints all 40 parts and all 6 moods cleanly', () {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);

      for (int i = 0; i < 10; i++) {
        final mood = AstronautMood.values[i % AstronautMood.values.length];
        CustomRocketRenderer.paintRocket(
          canvas,
          design: RocketDesign(
            noseIndex: i,
            bodyIndex: i,
            finsIndex: i,
            fireIndex: i,
          ),
          mood: mood,
          elapsedTime: i * 0.35 + 0.1,
          showFlame: true,
          turbo: i.isEven,
          gentleFlame: i == 5,
          magicAuraIndex: (i % 5) + 1,
          colorFlashTimer: i.isOdd ? 0.25 : 0.0,
        );

        for (final area in RocketPartArea.values) {
          CustomRocketRenderer.paintPartThumbnail(
            canvas,
            const Size(64, 64),
            area: area,
            index: i,
            elapsedTime: i * 0.2,
          );
        }
      }

      // Explicitly verify dancing mood too.
      CustomRocketRenderer.paintRocket(
        canvas,
        design: const RocketDesign.defaultDesign(),
        mood: AstronautMood.dancing,
        elapsedTime: 1.25,
      );

      final picture = recorder.endRecording();
      picture.dispose();
    });
  });

  group('RocketCreatorScreen widget tests', () {
    testWidgets(
      'tabs, selects options including fire 9, randomizes, and returns design at 430x880',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(430, 880);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final soundManager = SoundManager(enabled: false);
        addTearDown(soundManager.dispose);

        RocketDesign? poppedDesign;

        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    key: const ValueKey('open-creator'),
                    onPressed: () async {
                      poppedDesign =
                          await Navigator.of(context).push<RocketDesign>(
                        MaterialPageRoute<RocketDesign>(
                          builder: (_) => RocketCreatorScreen(
                            initialDesign: const RocketDesign.defaultDesign(),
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

        await tester.tap(find.byKey(const ValueKey('open-creator')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.text('Build Rocket'), findsOneWidget);
        expect(find.byKey(const ValueKey('btn-random-rocket')), findsOneWidget);
        expect(find.byKey(const ValueKey('btn-fly-custom-rocket')), findsOneWidget);
        expect(find.text('Classic Coral'), findsOneWidget);

        // Tap randomize button first to verify Surprise works cleanly.
        await tester.tap(find.byKey(const ValueKey('btn-random-rocket')));
        await tester.pump(const Duration(milliseconds: 120));

        // Now explicitly select options in all 4 tabs.
        await tester.tap(find.byKey(const ValueKey('tab-area-nose')));
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.byKey(const ValueKey('option-nose-0')), findsOneWidget);
        expect(find.byKey(const ValueKey('option-nose-9')), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('option-nose-3')));
        await tester.pump(const Duration(milliseconds: 120));
        expect(find.text('Unicorn Horn'), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('tab-area-body')));
        await tester.pump(const Duration(milliseconds: 100));
        await tester.tap(find.byKey(const ValueKey('option-body-5')));
        await tester.pump(const Duration(milliseconds: 120));
        expect(find.text('Berry Hearts'), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('tab-area-fins')));
        await tester.pump(const Duration(milliseconds: 100));
        await tester.tap(find.byKey(const ValueKey('option-fins-7')));
        await tester.pump(const Duration(milliseconds: 120));
        expect(find.text('Space Ring'), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('tab-area-fire')));
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.byKey(const ValueKey('option-fire-9')), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('option-fire-9')));
        await tester.pump(const Duration(milliseconds: 120));
        expect(find.text('Confetti Jet'), findsOneWidget);

        // Fly My Rocket pops the exact selected design!
        await tester.tap(find.byKey(const ValueKey('btn-fly-custom-rocket')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(
          poppedDesign,
          const RocketDesign(
            noseIndex: 3,
            bodyIndex: 5,
            finsIndex: 7,
            fireIndex: 9,
          ),
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('renders cleanly with zero overflow at compact 400x720', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(400, 720);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final soundManager = SoundManager(enabled: false);
      addTearDown(soundManager.dispose);

      RocketDesign? returnedDesign;
      const initial = RocketDesign(
        noseIndex: 9,
        bodyIndex: 1,
        finsIndex: 3,
        fireIndex: 8,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  key: const ValueKey('open-compact'),
                  onPressed: () async {
                    returnedDesign =
                        await Navigator.of(context).push<RocketDesign>(
                      MaterialPageRoute<RocketDesign>(
                        builder: (_) => RocketCreatorScreen(
                          initialDesign: initial,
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

      await tester.tap(find.byKey(const ValueKey('open-compact')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      // All 4 tabs & 10 tiles are visible without scrolling on 400x720.
      for (final area in RocketPartArea.values) {
        expect(find.byKey(ValueKey('tab-area-${area.name}')), findsOneWidget);
      }
      for (int i = 0; i < 10; i++) {
        expect(find.byKey(ValueKey('option-nose-$i')), findsOneWidget);
      }

      // Back button returns current design intact.
      await tester.tap(find.byKey(const ValueKey('btn-back-creator')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(returnedDesign, initial);
      expect(tester.takeException(), isNull);
    });
  });
}
