import 'package:flutter_test/flutter_test.dart';

import 'package:user_location_tracker/main.dart';

void main() {
  testWidgets('shows login screen', (WidgetTester tester) async {
    await tester.pumpWidget(const UserLocationTrackerApp());

    expect(find.text('Login'), findsOneWidget);
  });
}
