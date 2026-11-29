
import 'package:flutter_test/flutter_test.dart';
import 'package:mindquest/main.dart';

void main() {
  testWidgets('MINDQUEST launches successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const MindQuestApp());
    await tester.pump();

    // Verify that the home screen loads correctly.
    expect(find.text('MINDQUEST'), findsOneWidget);
    expect(find.text('THE MYSTERY CHALLENGE'), findsOneWidget);
  });
}
