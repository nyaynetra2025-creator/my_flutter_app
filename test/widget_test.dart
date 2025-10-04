import 'package:flutter_test/flutter_test.dart';
import 'package:nyaynetra/main.dart';

void main() {
  testWidgets('NyayNetra app basic test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(NyayNetraApp());

    // Verify that our app starts with splash screen
    expect(find.text('NyayNetra'), findsOneWidget);
  });
}
