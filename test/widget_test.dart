import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tiny_worlds/app/app.dart';
import 'package:tiny_worlds/core/audio/sound_manager.dart';

void main() {
  testWidgets('Hub launches Rocket Adventure, starts flight, toggles mute, and returns home',
      (WidgetTester tester) async {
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

    // On pad: Launch button should be visible.
    expect(find.byKey(const ValueKey('btn-launch')), findsOneWidget);

    // Toggle sound mute pill and confirm it is anchored near the top edge.
    expect(soundManager.isMuted.value, isFalse);
    final muteFinder = find.bySemanticsLabel('Mute sound');
    expect(tester.getTopLeft(muteFinder).dy, lessThan(80));
    await tester.tap(muteFinder);
    await tester.pump();
    expect(soundManager.isMuted.value, isTrue);

    final homeFinder = find.bySemanticsLabel('Home');
    expect(tester.getTopLeft(homeFinder).dy, lessThan(80));

    // Tap Launch to begin countdown!
    await tester.tap(find.byKey(const ValueKey('btn-launch')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const ValueKey('btn-blastoff-skip')), findsOneWidget);

    // Tap GO! to skip countdown into ascent immediately.
    await tester.tap(find.byKey(const ValueKey('btn-blastoff-skip')));
    await tester.pump(const Duration(milliseconds: 150));

    // In-flight arcade buttons should be visible.
    expect(find.byKey(const ValueKey('btn-boost')), findsOneWidget);
    expect(find.byKey(const ValueKey('btn-spin')), findsOneWidget);
    expect(find.byKey(const ValueKey('btn-honk')), findsOneWidget);

    // Return home via Home button.
    await tester.tap(find.bySemanticsLabel('Home'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('Rocket Adventure'), findsOneWidget);
  });
}
