import 'package:flutter_test/flutter_test.dart';
import 'package:icecream_pos/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const POSApp());
    expect(find.byType(POSApp), findsOneWidget);
  });
}