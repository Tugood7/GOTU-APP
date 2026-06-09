import 'package:flutter_test/flutter_test.dart';
import 'package:gotu_mitra/main.dart';

void main() {
  testWidgets('GoTu Mitra smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const GoTuMitraApp());

    // Verify that the dashboard title is shown
    expect(find.text('Dashboard Mitra GoTu'), findsOneWidget);
  });
}
