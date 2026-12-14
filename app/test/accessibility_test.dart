import 'package:flutter/material.dart' hide Feedback;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ritualist/theme.dart';
import 'package:ritualist/widgets/celebrate.dart';
import 'package:ritualist/widgets/exercise_mcq.dart';
import 'package:ritualist/widgets/feedback_panel.dart';
import 'package:ritualist/widgets/motion.dart';
import 'package:ritualist/widgets/path_node.dart';
import 'package:ritualist/widgets/primary_button.dart';
import 'package:ritualist/widgets/status_bar.dart';
import 'package:ritualist_engine/ritualist_engine.dart';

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

  testWidgets('RitualButton activates from the keyboard',
      (WidgetTester tester) async {
    int presses = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: RitualButton(
              label: 'Check',
              expand: false,
              onPressed: () => presses++,
            ),
          ),
        ),
      ),
    );

    expect(
      tester.getSemantics(find.bySemanticsLabel('Check').first),
      containsSemantics(
        label: 'Check',
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
      ),
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    expect(presses, 1);
  });

  testWidgets('status bar announces streak, hearts and daily goal',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: EdgeInsets.all(16),
            child: StatusBar(
              streak: 3,
              hearts: 2,
              xpToday: 10,
              dailyGoalProgress: 0.5,
              goalReached: false,
            ),
          ),
        ),
      ),
    );

    expect(find.bySemanticsLabel('3-day streak'), findsOneWidget);
    expect(find.bySemanticsLabel('2 hearts'), findsOneWidget);
    expect(find.bySemanticsLabel('Daily goal, 10 of 20 XP'), findsOneWidget);
  });

  testWidgets('feedback panel is a live region', (WidgetTester tester) async {
    const Feedback feedback = Feedback(
      correct: false,
      heartLost: true,
      combo: 0,
      heartsRemaining: 4,
      solution: 'Right',
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FeedbackPanel(feedback: feedback, onContinue: () {}),
        ),
      ),
    );
    await tester.pump();

    expect(
      tester.getSemantics(find.byType(FeedbackPanel)),
      containsSemantics(isLiveRegion: true),
    );
  });

  testWidgets('graded tiles announce their verdict',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: McqView(
            exercise: const MultipleChoiceExercise(
              id: 'ex',
              prompt: 'Pick one',
              options: <AnswerOption>[
                AnswerOption(text: 'Right'),
                AnswerOption(text: 'Wrong'),
              ],
              correctIndex: 0,
            ),
            selectedIndex: 0,
            locked: true,
            onSelect: (_) {},
          ),
        ),
      ),
    );

    expect(find.bySemanticsLabel('Right, correct'), findsOneWidget);
    expect(find.bySemanticsLabel('Wrong'), findsOneWidget);
  });

  testWidgets('reduced motion lands counters instantly and drops the burst',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            children: <Widget>[
              BouncyCounter(value: 40, prefix: '+'),
              CelebrationBurst(),
            ],
          ),
        ),
      ),
    );

    expect(find.text('+40'), findsOneWidget);
    expect(tester.getSize(find.byType(CelebrationBurst)), Size.zero);
  });
}
