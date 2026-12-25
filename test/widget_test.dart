import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tiny_worlds/app/app.dart';
import 'package:tiny_worlds/core/audio/sound_manager.dart';

void main() {
  testWidgets(
      'Hub opens Rocket Adventure, builds custom rocket, launches with all 6 toy buttons, and returns home',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(430, 880);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final soundManager = SoundManager(enabled: false);
    addTearDown(soundManager.dispose);

    await tester.pumpWidget(TinyWorldsApp(soundManager: soundManager));
    await tester.pump(const Duration(milliseconds: 200));

    // Verify hub title and hero Rocket Adventure card are displayed.
    expect(find.text('Tiny Worlds'), findsOneWidget);
    expect(find.text('Rocket Adventure'), findsOneWidget);
    expect(find.text('More Worlds Coming Soon'), findsOneWidget);

    // Tap the hero Rocket Adventure card.
    await tester.tap(find.text('Rocket Adventure'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));

    // On pad: toy strip + Launch button should be visible.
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

    // Tap Launch to begin countdown!
    await tester.tap(find.byKey(const ValueKey('btn-launch')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const ValueKey('btn-blastoff-skip')), findsOneWidget);

    // Tap GO! to skip countdown into ascent immediately.
    await tester.tap(find.byKey(const ValueKey('btn-blastoff-skip')));
    await tester.pump(const Duration(milliseconds: 150));

    // All 6 in-flight toy buttons should be visible!
    expect(find.byKey(const ValueKey('btn-boost')), findsOneWidget);
    expect(find.byKey(const ValueKey('btn-spin')), findsOneWidget);
    expect(find.byKey(const ValueKey('btn-honk')), findsOneWidget);
    expect(find.byKey(const ValueKey('btn-fireworks')), findsOneWidget);
    expect(find.byKey(const ValueKey('btn-paint')), findsOneWidget);
    expect(find.byKey(const ValueKey('btn-dance')), findsOneWidget);

    // Tap Dance, Fireworks, and Magic Glow quickly to ensure zero errors.
    await tester.tap(find.byKey(const ValueKey('btn-fireworks')));
    await tester.tap(find.byKey(const ValueKey('btn-paint')));
    await tester.tap(find.byKey(const ValueKey('btn-dance')));
    await tester.pump(const Duration(milliseconds: 150));

    // Return home via Home button.
    await tester.tap(find.bySemanticsLabel('Home'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('Rocket Adventure'), findsOneWidget);
  });
}
