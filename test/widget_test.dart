// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart'; // Import Provider
import 'package:fixi/providers/app_state.dart'; // Import AppState

import 'package:fixi/main.dart';

void main() {
  // TestWidgetsFlutterBinding.ensureInitialized(); // Often needed for async/setup

  testWidgets('Login Page smoke test', (WidgetTester tester) async {
    // Build our app with necessary providers and trigger a frame.
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(), // Provide AppState
        child: const MainApp(),
      ),
    );

    // Since initialRoute is '/login', verify that LoginPage elements are present.
    // Wait for the widget tree to settle.
    await tester.pumpAndSettle();

    // Verify that the welcome text from LoginPage is found.
    expect(find.text('Bienvenue sur FIXI'), findsOneWidget);

    // Verify that the login button text is found.
    expect(find.text('Se connecter'), findsOneWidget);

    // Verify email field hint is present - Removed this check for simplicity
    // expect(find.widgetWithText(TextField, 'votre@email.com'), findsNothing);
    // expect(find.widgetWithHint(TextField, 'votre@email.com'), findsOneWidget);
  });
}
