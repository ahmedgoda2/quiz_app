import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> openApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const QuizApp());
    await tester.pumpAndSettle();
  }

  Question shownQuestion() =>
      questionBank.singleWhere((q) => find.text(q.text).evaluate().isNotEmpty);

  test('every question has four different options and a valid answer', () {
    for (final q in questionBank) {
      expect(q.options.toSet(), hasLength(4), reason: q.text);
      expect(q.correctIndex, inInclusiveRange(0, 3), reason: q.text);
      expect(q.explanation, isNotEmpty, reason: q.text);
    }
  });

  testWidgets('a full round of right answers is scored and saved', (
    tester,
  ) async {
    await openApp(tester);
    await tester.tap(find.text('Start quiz (5)'));
    await tester.pumpAndSettle();

    for (var i = 1; i <= 5; i++) {
      expect(find.text('Question $i/5'), findsOneWidget);
      final question = shownQuestion();
      await tester.tap(find.text(question.options[question.correctIndex]));
      await tester.pump();
      expect(find.text(question.explanation), findsOneWidget);
      await tester.tap(find.text(i == 5 ? 'See result' : 'Next question'));
      await tester.pumpAndSettle();
    }

    expect(find.text('Quiz complete!'), findsOneWidget);
    expect(find.text('5 / 5'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt('bestScore'), 5);

    await tester.tap(find.text('Back to topics'));
    await tester.pumpAndSettle();
    expect(find.text('Recent results'), findsOneWidget);
  });

  testWidgets('a question ends when the time is up', (tester) async {
    await openApp(tester);
    await tester.tap(find.text('Start quiz (5)'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(seconds: 21));
    for (var i = 0; i < 21; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.textContaining('Time is up!'), findsOneWidget);
    expect(find.text('0 s'), findsOneWidget);
  });

  testWidgets('the start button shows how many questions there are', (
    tester,
  ) async {
    await openApp(tester);
    await tester.tap(find.text('Science'));
    await tester.pump();
    expect(find.text('Start quiz (2)'), findsOneWidget);

    await tester.tap(find.text('Custom'));
    await tester.pump();
    expect(find.text('No questions here yet'), findsOneWidget);
  });

  testWidgets('an unfinished question is not saved and says why', (
    tester,
  ) async {
    await openApp(tester);
    await tester.tap(find.text('Add custom question'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Not saved.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the app can switch to Arabic', (tester) async {
    await openApp(tester);
    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();
    expect(find.text('ابدأ الاختبار (5)'), findsOneWidget);
  });
}
