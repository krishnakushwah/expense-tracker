import 'package:expenset_tracker/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows login actions', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Expenset'), findsOneWidget);
    expect(find.text('Phone number'), findsOneWidget);
    expect(find.text('Send OTP'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
  });
}
