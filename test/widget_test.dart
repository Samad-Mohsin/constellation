
import 'package:flutter_test/flutter_test.dart';
import 'package:constellation/app/app.dart';

void main() {
  testWidgets('Constellation app displays its dashboard', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ConstellationApp());

    expect(find.text('Constellation'), findsOneWidget);
    expect(find.text('Network overview'), findsOneWidget);
    expect(find.text('Connection status'), findsOneWidget);
    expect(find.text('Connected devices'), findsOneWidget);
  });

  testWidgets('Bottom navigation switches between screens', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ConstellationApp());

    await tester.tap(find.text('Devices').last);
    await tester.pumpAndSettle();

    expect(find.textContaining('Discover devices'), findsOneWidget);
  });
}
