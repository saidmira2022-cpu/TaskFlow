import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow_mobile/main.dart';

void main() {
  testWidgets('TaskFlow app starts', (WidgetTester tester) async {
    await tester.pumpWidget(const TaskFlowApp());

    await tester.pump();

    expect(find.byType(TaskFlowApp), findsOneWidget);
  });
}
