import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tiny_worlds/core/audio/sound_manager.dart';
import 'package:tiny_worlds/games/choo_choo/models/train_design.dart';
import 'package:tiny_worlds/games/choo_choo/models/train_world.dart';
import 'package:tiny_worlds/games/choo_choo/painters/custom_train_renderer.dart';
import 'package:tiny_worlds/games/choo_choo/ui/choo_choo_creator_screen.dart';

void main() {
  group('TrainDesign & TrainDesignCatalog unit tests', () {
    test('catalog has exactly 10 distinct named options for every area', () {
      const expectedNames = <TrainPartArea, List<String>>{
        TrainPartArea.engine: <String>[
          'Classic Steam',
          'Sunny Express',
          'Blue Bullet',
          'Dino Engine',
          'Unicorn Royal',
          'Rainbow Circus',
          'Ocean Shark',
          'Bumblebee',
          'Galaxy Star',
          'Candy Mint',
        ],
        TrainPartArea.cars: <String>[
          'Cozy Coach',
          'Safari Zoo',
          'Circus Wagon',
          'Ice Cream',
          'Dino Nest',
          'Rainbow Caboose',
          'Fish Tank',
          'Toy Blocks',
          'Royal Carriage',
          'Cupcake Car',
        ],
        TrainPartArea.wheels: <String>[
          'Brass Spokes',
          'Golden Stars',
          'Rainbow Spin',
          'Peppermint',
          'Daisy Flowers',
          'Monster Tires',
          'Neon Rings',
          'Soap Bubbles',
          'Pink Hearts',
          'Smiley Suns',
        ],
        TrainPartArea.smoke: <String>[
          'Fluffy Clouds',
          'Rainbow Puffs',
          'Soap Bubbles',
          'Golden Stars',
          'Pink Hearts',
          'Music Notes',
          'Mini Fireworks',
          'Butterflies',
          'Cotton Candy',
          'Party Confetti',
        ],
      };

      for (final area in TrainPartArea.values) {
        final options = TrainDesignCatalog.optionsFor(area);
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
      const design = TrainDesign.defaultDesign();
      expect(design.engineIndex, 0);
      expect(design.carIndex, 0);
      expect(design.wheelsIndex, 0);
      expect(design.smokeIndex, 0);
    });

    test('copyWith clamps all indices to 0..9 and supports partial updates', () {
      const base = TrainDesign(
        engineIndex: 2,
        carIndex: 4,
        wheelsIndex: 6,
        smokeIndex: 8,
      );

      final clampedHigh = base.copyWith(
        engineIndex: 99,
        carIndex: 10,
        wheelsIndex: 15,
        smokeIndex: 100,
      );
      expect(
        clampedHigh,
        const TrainDesign(
          engineIndex: 9,
          carIndex: 9,
          wheelsIndex: 9,
          smokeIndex: 9,
        ),
      );

      final clampedLow = base.copyWith(
        engineIndex: -1,
        carIndex: -50,
        wheelsIndex: -3,
        smokeIndex: -9,
      );
      expect(clampedLow, const TrainDesign.defaultDesign());

      final partial = base.copyWith(smokeIndex: 3);
      expect(
        partial,
        const TrainDesign(
          engineIndex: 2,
          carIndex: 4,
          wheelsIndex: 6,
          smokeIndex: 3,
        ),
      );

      expect(
        base.withPart(TrainPartArea.engine, 7),
        const TrainDesign(
          engineIndex: 7,
          carIndex: 4,
          wheelsIndex: 6,
          smokeIndex: 8,
        ),
      );
      expect(base.indexFor(TrainPartArea.cars), 4);
    });

    test('TrainDesign.random always produces indices within 0..9', () {
      final rng = math.Random(42);
      final seen = <TrainDesign>{};
      for (int i = 0; i < 200; i++) {
        final d = TrainDesign.random(rng);
        expect(d.engineIndex, inInclusiveRange(0, 9));
        expect(d.carIndex, inInclusiveRange(0, 9));
        expect(d.wheelsIndex, inInclusiveRange(0, 9));
        expect(d.smokeIndex, inInclusiveRange(0, 9));
        seen.add(d);
      }
      expect(seen.length, greaterThan(50));
    });

    test('operator == and hashCode match value equality', () {
      const a = TrainDesign(
        engineIndex: 1,
        carIndex: 3,
        wheelsIndex: 5,
        smokeIndex: 9,
      );
      const b = TrainDesign(
        engineIndex: 1,
        carIndex: 3,
        wheelsIndex: 5,
        smokeIndex: 9,
      );
      const c = TrainDesign(
        engineIndex: 1,
        carIndex: 3,
        wheelsIndex: 5,
        smokeIndex: 7,
      );

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
    });

    test('CustomTrainRenderer paints all 40 options, 8 animals, and 10 smoke styles', () {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);

      for (int i = 0; i < 10; i++) {
        CustomTrainRenderer.paintTrain(
          canvas,
          design: TrainDesign(
            engineIndex: i,
            carIndex: i,
            wheelsIndex: i,
            smokeIndex: i,
          ),
          wheelAngle: i * 0.65,
          elapsedTime: i * 0.35 + 0.1,
          passengers: AnimalFriend.values.take((i % 6) + 1).toList(),
          carHopOffsets: <double>[i.isEven ? 2.5 : 0.0, i.isOdd ? 3.5 : 0.0],
          engineHopOffset: i.isEven ? 4.0 : 1.0,
          whistleSquash: i == 3 ? 0.5 : 0.0,
          headlightOn: i.isEven,
          showSmokePreview: i.isOdd,
        );

        for (final area in TrainPartArea.values) {
          CustomTrainRenderer.paintPartThumbnail(
            canvas,
            const Size(64, 64),
            area: area,
            index: i,
            elapsedTime: i * 0.25,
          );
        }

        final smokeOpt = TrainDesignCatalog.optionAt(TrainPartArea.smoke, i);
        for (final progress in const <double>[0.05, 0.45, 0.90]) {
          CustomTrainRenderer.paintSmokeParticle(
            canvas,
            Offset(i * 18.0, progress * 40.0),
            smokeIndex: i,
            progress: progress,
            size: 20.0,
            colorArgb: smokeOpt.primaryColorArgb,
            seedAngle: i * 0.9,
          );
        }
      }

      for (int a = 0; a < AnimalFriend.values.length; a++) {
        CustomTrainRenderer.paintAnimalFace(
          canvas,
          Offset(a * 28.0, 12.0),
          animal: AnimalFriend.values[a],
          radius: 12.0,
          wavePhase: a * 0.8 + 0.4,
        );
      }

      final picture = recorder.endRecording();
      picture.dispose();
    });
  });

  group('ChooChooCreatorScreen widget tests', () {
    testWidgets(
      'tabs, selects options including smoke 7, randomizes, taps train, and returns design at 430x880',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(430, 880);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final soundManager = SoundManager(enabled: false);
        addTearDown(soundManager.dispose);

        TrainDesign? poppedDesign;

        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    key: const ValueKey('open-train-creator'),
                    onPressed: () async {
                      poppedDesign =
                          await Navigator.of(context).push<TrainDesign>(
                        MaterialPageRoute<TrainDesign>(
                          builder: (_) => ChooChooCreatorScreen(
                            initialDesign: const TrainDesign.defaultDesign(),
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

        await tester.tap(find.byKey(const ValueKey('open-train-creator')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.text('Build Train'), findsOneWidget);
        expect(find.byKey(const ValueKey('btn-random-train')), findsOneWidget);
        expect(find.byKey(const ValueKey('btn-ride-custom-train')), findsOneWidget);
        expect(find.byKey(const ValueKey('btn-back-train-creator')), findsOneWidget);
        expect(find.text('Classic Steam'), findsOneWidget);

        // Tap randomize button first to verify Surprise works cleanly.
        await tester.tap(find.byKey(const ValueKey('btn-random-train')));
        await tester.pump(const Duration(milliseconds: 120));

        // Tap the live train stage to toot whistle & hop.
        await tester.tapAt(const Offset(215, 290));
        await tester.pump(const Duration(milliseconds: 120));

        // Now explicitly select options in all 4 tabs (including smoke 7).
        await tester.tap(find.byKey(const ValueKey('tab-train-engine')));
        await tester.pump(const Duration(milliseconds: 100));
        for (int i = 0; i < 10; i++) {
          expect(find.byKey(ValueKey('option-train-engine-$i')), findsOneWidget);
        }
        await tester.tap(find.byKey(const ValueKey('option-train-engine-4')));
        await tester.pump(const Duration(milliseconds: 120));
        expect(find.text('Unicorn Royal'), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('tab-train-cars')));
        await tester.pump(const Duration(milliseconds: 100));
        for (int i = 0; i < 10; i++) {
          expect(find.byKey(ValueKey('option-train-cars-$i')), findsOneWidget);
        }
        await tester.tap(find.byKey(const ValueKey('option-train-cars-6')));
        await tester.pump(const Duration(milliseconds: 120));
        expect(find.text('Fish Tank'), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('tab-train-wheels')));
        await tester.pump(const Duration(milliseconds: 100));
        for (int i = 0; i < 10; i++) {
          expect(find.byKey(ValueKey('option-train-wheels-$i')), findsOneWidget);
        }
        await tester.tap(find.byKey(const ValueKey('option-train-wheels-2')));
        await tester.pump(const Duration(milliseconds: 120));
        expect(find.text('Rainbow Spin'), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('tab-train-smoke')));
        await tester.pump(const Duration(milliseconds: 100));
        for (int i = 0; i < 10; i++) {
          expect(find.byKey(ValueKey('option-train-smoke-$i')), findsOneWidget);
        }
        await tester.tap(find.byKey(const ValueKey('option-train-smoke-7')));
        await tester.pump(const Duration(milliseconds: 120));
        expect(find.text('Butterflies'), findsOneWidget);

        // Ride My Train pops the exact selected design!
        await tester.tap(find.byKey(const ValueKey('btn-ride-custom-train')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(
          poppedDesign,
          const TrainDesign(
            engineIndex: 4,
            carIndex: 6,
            wheelsIndex: 2,
            smokeIndex: 7,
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

      TrainDesign? returnedDesign;
      const initial = TrainDesign(
        engineIndex: 9,
        carIndex: 3,
        wheelsIndex: 8,
        smokeIndex: 5,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  key: const ValueKey('open-compact-train'),
                  onPressed: () async {
                    returnedDesign =
                        await Navigator.of(context).push<TrainDesign>(
                      MaterialPageRoute<TrainDesign>(
                        builder: (_) => ChooChooCreatorScreen(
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

      await tester.tap(find.byKey(const ValueKey('open-compact-train')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      // All 4 tabs & all 10 tiles are visible without scrolling on 400x720.
      for (final area in TrainPartArea.values) {
        expect(find.byKey(ValueKey('tab-train-${area.name}')), findsOneWidget);
      }
      for (int i = 0; i < 10; i++) {
        expect(find.byKey(ValueKey('option-train-engine-$i')), findsOneWidget);
      }
      expect(find.text('Candy Mint'), findsOneWidget);

      // Back button returns current design intact.
      await tester.tap(find.byKey(const ValueKey('btn-back-train-creator')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(returnedDesign, initial);
      expect(tester.takeException(), isNull);
    });
  });
}
