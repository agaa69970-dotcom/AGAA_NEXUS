import 'package:flutter_test/flutter_test.dart';
import 'package:agaa_nexus/main.dart';

void main() {
  testWidgets('AGAA NEXUS renders home portals', (WidgetTester tester) async {
    await tester.pumpWidget(const AgaaNexusApp());
    await tester.pumpAndSettle();

    expect(find.text('AGAA NEXUS'), findsOneWidget);
  });
}
