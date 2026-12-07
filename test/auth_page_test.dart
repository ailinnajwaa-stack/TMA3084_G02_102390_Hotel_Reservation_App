import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/auth_page.dart';

void main() {
  Future<void> openAuthPage(WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: AuthPage()));
  }

  testWidgets('shows email, password and both buttons', (tester) async {
    await openAuthPage(tester);

    expect(find.byType(TextField), findsNWidgets(2));
    expect(find.text('Sign up'), findsOneWidget);
    expect(find.text('Log in'), findsOneWidget);
  });

  testWidgets('sign up with an invalid email shows an error', (tester) async {
    await openAuthPage(tester);

    await tester.enterText(find.byType(TextField).at(0), 'not-an-email');
    await tester.enterText(find.byType(TextField).at(1), '123456');
    await tester.tap(find.text('Sign up'));
    await tester.pump();

    expect(find.text('Enter a valid email address.'), findsOneWidget);
  });

  testWidgets('log in with a short password shows an error', (tester) async {
    await openAuthPage(tester);

    await tester.enterText(find.byType(TextField).at(0), 'a@b.com');
    await tester.enterText(find.byType(TextField).at(1), '123');
    await tester.tap(find.text('Log in'));
    await tester.pump();

    expect(
      find.text('Password must be at least 6 characters.'),
      findsOneWidget,
    );
  });
}