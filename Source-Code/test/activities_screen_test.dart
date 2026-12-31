import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/screens/activities_screen.dart';

void main() {
  testWidgets('quiz can be completed and replayed', (tester) async {
    _setTestView(tester);
    await tester.pumpWidget(const MaterialApp(home: ActivitiesScreen()));

    await tester.tap(find.text('Start quiz'));
    await tester.pumpAndSettle();
    const correctAnswers = [0, 1, 1];
    for (final answerIndex in correctAnswers) {
      await tester.tap(find.byKey(Key('quiz-answer-$answerIndex')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('quiz-next')));
      await tester.pumpAndSettle();
    }

    expect(find.text('You got 3 of 3 correct.'), findsOneWidget);
    expect(find.text('100% · Quiz complete'), findsOneWidget);
    expect(find.text('Level: Tradition Expert'), findsOneWidget);
    expect(find.text('Your answer: Sari'), findsOneWidget);
    expect(find.byKey(const Key('quiz-result-answer-2')), findsOneWidget);
    await tester.drag(find.byType(ListView).first, const Offset(0, -900));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('quiz-restart')));
    await tester.tap(find.byKey(const Key('quiz-restart')));
    await tester.pumpAndSettle();
    expect(find.text('Question 1 of 3'), findsOneWidget);
  });

  testWidgets('quiz gives explanatory feedback and scores incorrect answers', (
    tester,
  ) async {
    _setTestView(tester);
    await tester.pumpWidget(const MaterialApp(home: ActivitiesScreen()));

    await tester.tap(find.text('Start quiz'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('quiz-answer-1')));
    await tester.pump();

    expect(find.textContaining('Not quite.'), findsOneWidget);
    expect(find.textContaining('A sari is the draped garment'), findsOneWidget);
    expect(find.text('Score: 0 / 3'), findsOneWidget);
    expect(find.byKey(const Key('quiz-feedback')), findsOneWidget);

    await tester.tap(find.byKey(const Key('quiz-next')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('quiz-answer-1')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('quiz-next')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('quiz-answer-1')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('quiz-next')));
    await tester.pumpAndSettle();

    expect(find.text('2 / 3'), findsOneWidget);
    expect(find.text('67% · Quiz complete'), findsOneWidget);
    expect(find.text('Level: Culture Explorer'), findsOneWidget);
    expect(find.text('Your answer: Agbada'), findsOneWidget);
    expect(find.text('Correct answer: Sari'), findsOneWidget);
  });

  testWidgets('dashboard shortcut opens the activities screen', (tester) async {
    _setTestView(tester);
    await tester.pumpWidget(
      MaterialApp(home: AttirraAppShell(onLogout: () async {})),
    );
    await tester.ensureVisible(find.byKey(const Key('feature-activities')));
    await tester.tap(find.byKey(const Key('feature-activities')));
    await tester.pumpAndSettle();

    expect(find.text('Wedding activities'), findsOneWidget);
    expect(find.text('Start quiz'), findsOneWidget);
  });

  testWidgets('matching game recognizes all pairs', (tester) async {
    _setTestView(tester);
    await tester.pumpWidget(const MaterialApp(home: ActivitiesScreen()));

    await tester.ensureVisible(find.text('Start matching'));
    await tester.tap(find.text('Start matching'));
    await tester.pumpAndSettle();
    const pairs = [
      ('Sari', 'Draped garment'),
      ('Kente cloth', 'Woven cloth'),
      ('Hanbok', 'Traditional Korean clothing'),
    ];
    for (final (term, description) in pairs) {
      await tester.ensureVisible(find.text(term));
      await tester.tap(find.byKey(Key('matching-term-$term')));
      await tester.ensureVisible(find.text(description));
      await tester.tap(find.byKey(Key('matching-description-$description')));
      await tester.pump();
    }

    expect(
      find.text(
        'All matched! Remember that clothing traditions vary by region and community.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('memory game finds each pair and counts turns', (tester) async {
    _setTestView(tester);
    await tester.pumpWidget(const MaterialApp(home: ActivitiesScreen()));

    await tester.ensureVisible(find.text('Start memory game'));
    await tester.tap(find.text('Start memory game'));
    await tester.pumpAndSettle();
    for (final pair in [(0, 3), (1, 4), (2, 5)]) {
      await tester.ensureVisible(find.byKey(Key('memory-card-${pair.$1}')));
      await tester.tap(find.byKey(Key('memory-card-${pair.$1}')));
      await tester.ensureVisible(find.byKey(Key('memory-card-${pair.$2}')));
      await tester.tap(find.byKey(Key('memory-card-${pair.$2}')));
      await tester.pump();
    }

    expect(find.text('All pairs found in 3 turns!'), findsOneWidget);
  });
}

void _setTestView(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}
