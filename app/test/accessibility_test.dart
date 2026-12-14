import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ritualist/theme.dart';
import 'package:ritualist/widgets/motion.dart';
import 'package:ritualist/widgets/path_node.dart';

void main() {
  testWidgets('PressableCard activates from the keyboard and announces state',
      (WidgetTester tester) async {
    int taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: PressableCard(
              onTap: () => taps++,
              selected: true,
              semanticLabel: 'Option A',
              child: const Padding(
                padding: EdgeInsets.all(20),
                child: Text('Option A'),
              ),
            ),
          ),
        ),
      ),
    );

    final Finder button = find.bySemanticsLabel('Option A').first;
    expect(
      tester.getSemantics(button),
      containsSemantics(
        label: 'Option A',
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        hasSelectedState: true,
        isSelected: true,
      ),
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    expect(taps, 1);
  });

  testWidgets('a focused tile wins Enter over the screen-level shortcut',
      (WidgetTester tester) async {
    int taps = 0;
    int screenAction = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: CallbackShortcuts(
          bindings: <ShortcutActivator, VoidCallback>{
            const SingleActivator(LogicalKeyboardKey.enter): () =>
                screenAction++,
          },
          child: Focus(
            autofocus: true,
            child: Scaffold(
              body: Center(
                child: PressableCard(
                  onTap: () => taps++,
                  semanticLabel: 'Option A',
                  child: const Text('Option A'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    expect(taps, 1);
    expect(screenAction, 0);
  });

  testWidgets('PathNode activates from the keyboard', (WidgetTester tester) async {
    int taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: PathNode(
              state: PathNodeState.current,
              palette: UnitPalette.of(0),
              tooltip: 'Lesson One - 5 exercises',
              onTap: () => taps++,
            ),
          ),
        ),
      ),
    );

    final Finder node =
        find.bySemanticsLabel('Lesson One - 5 exercises').first;
    expect(
      tester.getSemantics(node),
      containsSemantics(
        label: 'Lesson One - 5 exercises',
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
      ),
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    expect(taps, 1);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
