import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tito_groups/main.dart';

void main() {
  testWidgets('Shows register page when signed out',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('Groupie'), findsOneWidget);
    expect(find.text('Register'), findsOneWidget);
    expect(find.text('Full Name'), findsOneWidget);
  });
}
