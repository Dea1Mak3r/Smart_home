import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_diary_app/main.dart';

void main() {
  testWidgets('Smart Home login test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const SmartHomeApp());

    // Verify that we are on the Login Screen
    expect(find.text('Вход'), findsWidgets);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Пароль'), findsOneWidget);

    // Verify fingerprint icon exists
    expect(find.byIcon(Icons.fingerprint), findsOneWidget);
  });
}
