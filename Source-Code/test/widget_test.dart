import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:wastebox_app/app.dart';

void main() {
  testWidgets('Splash -> Login -> WasteBox shell flow', (tester) async {
    await tester.pumpWidget(const WasteBoxApp());

    // Splash screen
    expect(find.text('WasteBox'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    // Login screen & Sign Up toggle
    expect(find.text('Welcome to WasteBox'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Sign Up'), findsOneWidget);

    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();
    expect(find.text('Create Account'), findsOneWidget);
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    // Enter valid demo credentials and sign in
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'user@wastebox.app',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'secret123',
    );
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    // Main app shell
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Bins'), findsOneWidget);
    expect(find.text('Report'), findsOneWidget);
    expect(find.text('Guide'), findsOneWidget);
  });
}
