import 'package:flutter_test/flutter_test.dart';
import 'package:quizz_app/main.dart';

void main() {
  testWidgets('shows the first quiz question', (tester) async {
    await tester.pumpWidget(const QuizzApp());

    expect(
      find.text('What is the largest planet in our solar system?'),
      findsOneWidget,
    );
    expect(find.text('Question 1 of 4'), findsOneWidget);
  });

  testWidgets('completes a quiz and can restart', (tester) async {
    await tester.pumpWidget(const QuizzApp());

    for (final answer in ['Jupiter', 'Dart', '7', 'Paris']) {
      await tester.tap(find.text(answer));
      await tester.pump();
      await tester.tap(
        find.text(answer == 'Paris' ? 'See result' : 'Next'),
      );
      await tester.pump();
    }

    expect(find.text('Quiz complete!'), findsOneWidget);
    expect(find.text('4 out of 4 correct'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pump();

    expect(find.text('Question 1 of 4'), findsOneWidget);
  });
}
