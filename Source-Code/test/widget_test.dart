import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:wastebox_app/app.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('WasteBox complete end-to-end user flow', (tester) async {
    await tester.pumpWidget(const WasteBoxApp());

    // 1. Splash screen
    expect(find.text('WasteBox'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    // 2. Login screen -> navigate to Sign Up page
    expect(find.text('Welcome to WasteBox'), findsOneWidget);
    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();

    // 3. Sign Up screen with Name, Email, Password, Confirm Password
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
    await tester.tap(find.widgetWithText(FilledButton, 'Create Account'));
    await tester.pumpAndSettle();

    // 4. Home dashboard + 5-tab bottom navigation
    expect(find.text('Welcome, Sathya'), findsOneWidget);
    expect(find.text('Waste Categories'), findsOneWidget);
    expect(find.text('Quick Eco Quiz'), findsOneWidget);
    expect(find.text('Daily Eco Tips'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Search'), findsOneWidget);
    expect(find.text('Categories'), findsOneWidget);
    expect(find.text('Quiz'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    // 5. Search tab (paper, plastic, food, batteries)
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();
    expect(find.text('Search WasteBox'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Search paper, plastic, food, batteries...'),
      'batteries',
    );
    await tester.pumpAndSettle();
    expect(find.text('Batteries'), findsWidgets);

    await tester.enterText(
      find.widgetWithText(TextField, 'Search paper, plastic, food, batteries...'),
      'food',
    );
    await tester.pumpAndSettle();
    expect(find.text('Leftover Food'), findsOneWidget);

    // 6. Categories tab (Wet, Dry, Hazardous) + Item Detail Screen
    await tester.tap(find.text('Categories'));
    await tester.pumpAndSettle();
    expect(find.text('Wet Waste'), findsOneWidget);
    expect(find.text('Dry Waste'), findsOneWidget);
    expect(find.text('Hazardous Waste'), findsOneWidget);

    await tester.tap(find.text('Wet Waste'));
    await tester.pumpAndSettle();
    expect(find.text('Vegetable Peels'), findsOneWidget);
    expect(find.text('Fruit Waste'), findsOneWidget);
    expect(find.text('Leftover Food'), findsOneWidget);

    await tester.tap(find.text('Vegetable Peels'));
    await tester.pumpAndSettle();
    expect(find.text('Disposal Instructions'), findsOneWidget);
    expect(find.text('Green Bin'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dry Waste'));
    await tester.pumpAndSettle();
    expect(find.text('Paper'), findsOneWidget);
    expect(find.text('Cardboard'), findsOneWidget);
    expect(find.text('Plastic Bottles'), findsOneWidget);
    expect(find.text('Glass'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hazardous Waste'));
    await tester.pumpAndSettle();
    expect(find.text('Batteries'), findsWidgets);
    expect(find.text('Expired Medicines'), findsOneWidget);
    expect(find.text('Paint & Chemicals'), findsOneWidget);
    expect(find.text('CFL & LED Bulbs'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // 7. Multiple-choice Quiz -> Results (score, correct, wrong, review) -> Try Again
    await tester.tap(find.text('Quiz'));
    await tester.pumpAndSettle();
    expect(find.text('Eco Quiz'), findsOneWidget);
    expect(find.text('Question 1 of 6'), findsOneWidget);

    final picks = [
      'Wet Waste', // Q1 Vegetable Peels (correct)
      'Wet Waste', // Q2 Plastic Bottles (wrong)
      'Hazardous Waste', // Q3 Batteries (correct)
      'Wet Waste', // Q4 Leftover Food (correct)
      'Dry Waste', // Q5 Glass (correct)
      'Hazardous Waste', // Q6 Expired Medicines (correct)
    ];

    for (var i = 0; i < picks.length; i++) {
      final optionFinder = find.text(picks[i]);
      await tester.ensureVisible(optionFinder);
      await tester.tap(optionFinder);
      await tester.pumpAndSettle();
      final nextLabel = i == picks.length - 1 ? 'See Results' : 'Next Question';
      final nextFinder = find.text(nextLabel);
      await tester.ensureVisible(nextFinder);
      await tester.tap(nextFinder);
      await tester.pumpAndSettle();
    }

    expect(find.text('Quiz Score'), findsOneWidget);
    expect(find.text('5 / 6 (83%)'), findsOneWidget);
    expect(find.text('Correct Answers'), findsOneWidget);
    expect(find.text('Wrong Answers'), findsOneWidget);
    expect(find.text('Answer Review'), findsOneWidget);
    expect(find.text('Try Again'), findsOneWidget);

    await tester.ensureVisible(find.text('Try Again'));
    await tester.tap(find.text('Try Again'));
    await tester.pumpAndSettle();
    expect(find.text('Question 1 of 6'), findsOneWidget);

    // 8. Profile -> Progress Indicators -> Eco Badges -> Quiz Scores
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Sathya'), findsOneWidget);
    expect(find.text('sathya@wastebox.app'), findsOneWidget);
    expect(find.text('Progress & Activities'), findsOneWidget);
    expect(find.text('Overall Eco Progress'), findsOneWidget);
    expect(find.text('3 / 3 (100%)'), findsOneWidget);

    await tester.ensureVisible(find.text('Eco Badges'));
    expect(find.text('Eco Badges'), findsOneWidget);
    expect(find.text('3 / 5 earned'), findsOneWidget);
    await tester.ensureVisible(find.text('Quiz #1 • 5 / 6'));
    expect(find.text('Quiz #1 • 5 / 6'), findsOneWidget);

    // 9. Daily Eco Tips page
    await tester.ensureVisible(find.text('Daily Eco Tips'));
    await tester.tap(find.text('Daily Eco Tips'));
    await tester.pumpAndSettle();
    expect(find.text('TIP OF THE DAY'), findsOneWidget);
    expect(find.text('Compost vegetable peels'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Hazardous Waste'));
    await tester.pumpAndSettle();
    expect(find.text('Drop batteries safely'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // 10. Logout confirmation dialog
    await tester.ensureVisible(find.text('Log Out'));
    await tester.tap(find.text('Log Out'));
    await tester.pumpAndSettle();
    expect(find.text('Log out?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Log Out'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to WasteBox'), findsOneWidget);
  });
}
