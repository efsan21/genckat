// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:genckat/main.dart';

void main() {
  testWidgets('Login page renders', (WidgetTester tester) async {
    await tester.pumpWidget(const GenckatApp());

    // Should see the login app bar title and login button
    expect(find.text('GENÇKAT - Giriş Yap'), findsOneWidget);
    expect(find.text('GİRİŞ YAP'), findsOneWidget);
  });
}
