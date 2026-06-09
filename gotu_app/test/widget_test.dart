import 'package:flutter_test/flutter_test.dart';
import 'package:gotu_app/main.dart';

void main() {
  testWidgets('GoTu Pelanggan smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const GoTuCustomerApp());

    // Verify that the welcome text is shown
    expect(find.text('Halo, Pelanggan!'), findsOneWidget);
  });
}
