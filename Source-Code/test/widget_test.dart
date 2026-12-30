import 'package:flutter_test/flutter_test.dart';

import 'package:wastebox_app/app.dart';

void main() {
  testWidgets('Splash screen navigates to WasteBox shell', (tester) async {
    await tester.pumpWidget(const WasteBoxApp());

    expect(find.text('WasteBox'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Bins'), findsOneWidget);
    expect(find.text('Report'), findsOneWidget);
    expect(find.text('Guide'), findsOneWidget);
  });
}
