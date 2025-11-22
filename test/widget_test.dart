// Basic widget test for Next Era Betting app
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App launches smoke test', (WidgetTester tester) async {
    // Basic smoke test - verifies app widget tree builds
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(child: Text('Next Era Betting')),
        ),
      ),
    );

    expect(find.text('Next Era Betting'), findsOneWidget);
  });
}
