import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:wastebox_app/app.dart';

void main() {
  testWidgets('Splash -> Login -> Sign Up -> WasteBox Home flow', (tester) async {
    await tester.pumpWidget(const WasteBoxApp());

    // Splash screen
    expect(find.text('WasteBox'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    // Login screen -> navigate to Sign Up page
    expect(find.text('Welcome to WasteBox'), findsOneWidget);
    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();

    // Sign Up screen with Name, Email, Password, Confirm Password
    expect(find.text('Join WasteBox'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Name'),
      'Sathya',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'sathya@wastebox.app',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'secret123',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Confirm Password'),
      'secret123',
    );
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    // Home dashboard greets user and renders bottom navigation
    expect(find.text('Welcome, Sathya'), findsOneWidget);
    expect(find.text('Waste Categories'), findsOneWidget);
    expect(find.text('Quick Eco Quiz'), findsOneWidget);
    expect(find.text('Daily Eco Tips'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Bins'), findsOneWidget);
    expect(find.text('Report'), findsOneWidget);
    expect(find.text('Guide'), findsOneWidget);
  });
}
