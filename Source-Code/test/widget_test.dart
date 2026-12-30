import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:wastebox_app/app.dart';

void main() {
  testWidgets('Splash -> Login -> Sign Up -> 5-tab navigation flow',
      (tester) async {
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

    // 5-tab bottom navigation: Home, Search, Categories, Quiz, Profile
    expect(find.text('Welcome, Sathya'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Search'), findsOneWidget);
    expect(find.text('Categories'), findsOneWidget);
    expect(find.text('Quiz'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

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

    await tester.tap(find.text('Categories'));
    await tester.pumpAndSettle();
    expect(find.text('Wet Waste'), findsOneWidget);
    expect(find.text('Dry Waste'), findsOneWidget);
    expect(find.text('Hazardous Waste'), findsOneWidget);

    // Tap Wet Waste to view items with simple descriptions
    await tester.tap(find.text('Wet Waste'));
    await tester.pumpAndSettle();
    expect(find.text('Vegetable Peels'), findsOneWidget);
    expect(find.text('Fruit Waste'), findsOneWidget);
    expect(find.text('Leftover Food'), findsOneWidget);

    // Tap an item to display name, visual preview, category, and disposal steps
    await tester.tap(find.text('Vegetable Peels'));
    await tester.pumpAndSettle();
    expect(find.text('Disposal Instructions'), findsOneWidget);
    expect(find.text('Wet Waste'), findsWidgets);
    expect(find.text('Green Bin'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.pageBack();
    await tester.pumpAndSettle();

    // Tap Dry Waste to view paper, cardboard, plastic bottles, and glass
    await tester.tap(find.text('Dry Waste'));
    await tester.pumpAndSettle();
    expect(find.text('Paper'), findsOneWidget);
    expect(find.text('Cardboard'), findsOneWidget);
    expect(find.text('Plastic Bottles'), findsOneWidget);
    expect(find.text('Glass'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Tap Hazardous Waste to view real hazardous items
    await tester.tap(find.text('Hazardous Waste'));
    await tester.pumpAndSettle();
    expect(find.text('Batteries'), findsWidgets);
    expect(find.text('Expired Medicines'), findsOneWidget);
    expect(find.text('Paint & Chemicals'), findsOneWidget);
    expect(find.text('CFL & LED Bulbs'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Quiz'));
    await tester.pumpAndSettle();
    expect(find.text('Eco Quiz'), findsOneWidget);
    expect(find.text('Question 1 of 6'), findsOneWidget);
    expect(
      find.text('Which waste category does this item belong to?'),
      findsOneWidget,
    );

    // Answer all 6 questions (5 correct, 1 wrong)
    final picks = [
      'Wet Waste', // Q1 Vegetable Peels (correct)
      'Wet Waste', // Q2 Plastic Bottles (wrong - Dry Waste)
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

    // Try Again resets back to question 1
    await tester.ensureVisible(find.text('Try Again'));
    await tester.tap(find.text('Try Again'));
    await tester.pumpAndSettle();
    expect(find.text('Question 1 of 6'), findsOneWidget);
    expect(find.text('Score: 0'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Sathya'), findsOneWidget);
    expect(find.text('sathya@wastebox.app'), findsOneWidget);
    expect(find.text('Completed Quizzes'), findsOneWidget);
    expect(find.text('Best Score'), findsOneWidget);
    expect(find.text('Average Score'), findsOneWidget);
    expect(find.text('Progress & Activities'), findsOneWidget);
    expect(find.text('Overall Eco Progress'), findsOneWidget);
    expect(find.text('Quiz Accuracy'), findsOneWidget);
    expect(find.text('Quizzes Completed'), findsOneWidget);
    expect(find.text('Daily Eco Tips Done'), findsOneWidget);
    expect(find.text('Categories Explored'), findsOneWidget);
    expect(find.text('3 / 3 (100%)'), findsOneWidget);
    await tester.ensureVisible(find.text('Eco Badges'));
    expect(find.text('Eco Badges'), findsOneWidget);
    expect(find.text('3 / 5 earned'), findsOneWidget);
    expect(find.text('First Quiz'), findsOneWidget);
    expect(find.text('Quiz Master'), findsOneWidget);
    expect(find.text('Category Explorer'), findsOneWidget);
    await tester.ensureVisible(find.text('Quiz #1 • 5 / 6'));
    expect(find.text('Quiz #1 • 5 / 6'), findsOneWidget);

    // Open Daily Eco Tips page from Profile
    await tester.ensureVisible(find.text('Daily Eco Tips'));
    await tester.tap(find.text('Daily Eco Tips'));
    await tester.pumpAndSettle();
    expect(find.text('TIP OF THE DAY'), findsOneWidget);
    expect(find.text('Rinse before recycling'), findsWidgets);
    expect(find.text('Compost vegetable peels'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Hazardous Waste'));
    await tester.pumpAndSettle();
    expect(find.text('Drop batteries safely'), findsOneWidget);
  });
}
