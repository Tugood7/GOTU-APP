import 'package:flutter_test/flutter_test.dart';
import 'package:gotu_admin/main.dart';

void main() {
  testWidgets('GoTu Admin smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const GoTuAdminApp());

    // Verify that the admin console title is shown
    expect(find.text('GoTu Admin Console'), findsOneWidget);
  });
}
