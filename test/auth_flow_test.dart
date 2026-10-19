import 'package:connect/features/admin/accounts/admin_create_account_screen.dart';
import 'package:connect/features/auth/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_app.dart';

void main() {
  testWidgets('login screen renders the brand header and sign-in CTA', (
    tester,
  ) async {
    usePhoneSurface(tester);
    await tester.pumpWidget(testApp(const LoginScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Sign In'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2));
    expect(find.text('العربية'), findsOneWidget);
  });

  testWidgets('login screen blocks submit when fields are empty', (
    tester,
  ) async {
    usePhoneSurface(tester);
    await tester.pumpWidget(testApp(const LoginScreen()));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Sign In'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    expect(find.text('Username is required'), findsOneWidget);
    expect(find.text('Username or password is incorrect'), findsOneWidget);
  });

  testWidgets('admin form switches the identifier field per role', (
    tester,
  ) async {
    usePhoneSurface(tester);
    await tester.pumpWidget(testApp(const AdminCreateAccountScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Student number'), findsOneWidget);
    expect(find.text('Username'), findsNothing);

    await tester.tap(find.text('Taker'));
    await tester.pumpAndSettle();

    expect(find.text('Username'), findsOneWidget);
    expect(find.text('Student number'), findsNothing);
  });

  testWidgets('admin create-account form validates identifier format', (
    tester,
  ) async {
    usePhoneSurface(tester);
    await tester.pumpWidget(testApp(const AdminCreateAccountScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Full name'), findsOneWidget);
    expect(find.text('Student number'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Ahmed Mohamed');
    await tester.enterText(find.byType(TextField).at(1), 'أحمد محمد');
    await tester.pumpAndSettle();

    final button = find.byType(FilledButton);
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle();

    expect(
      find.text('Use 2-32 characters: letters, digits, . _ - only'),
      findsOneWidget,
    );
  });

  testWidgets('admin login email preview reacts to the identifier field', (
    tester,
  ) async {
    usePhoneSurface(tester);
    await tester.pumpWidget(testApp(const AdminCreateAccountScreen()));
    await tester.pumpAndSettle();

    expect(find.textContaining('@connect.com'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(1), 'STU-94021');
    await tester.pumpAndSettle();

    expect(find.textContaining('stu-94021@connect.com'), findsOneWidget);
  });
}
