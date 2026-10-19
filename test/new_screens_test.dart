// Smoke tests for the screens added for the "notifications + profile + admin
// accounts" round. They render against a bare AuthService (no Supabase), so
// they only prove the widget trees build and the headers/actions are wired.
import 'package:connect/features/admin/accounts/admin_accounts_list_screen.dart';
import 'package:connect/features/admin/accounts/admin_edit_account_sheet.dart';
import 'package:connect/features/admin/accounts/admin_users_api.dart';
import 'package:connect/features/notifications/notifications_screen.dart';
import 'package:connect/features/profile/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_app.dart';

void main() {
  testWidgets('profile screen shows the identity + edit fields', (
    tester,
  ) async {
    usePhoneSurface(tester);
    await tester.pumpWidget(testApp(const ProfileScreen()));
    await tester.pump();

    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('Personal information'), findsOneWidget);
    expect(find.text('Full name'), findsOneWidget);
    expect(find.text('Save changes'), findsOneWidget);
    expect(find.text('Change password'), findsOneWidget);
  });

  testWidgets('notifications screen starts on its loading shell', (
    tester,
  ) async {
    usePhoneSurface(tester);
    await tester.pumpWidget(testApp(const NotificationsScreen()));
    await tester.pump();

    expect(find.text('Notifications'), findsOneWidget);
  });

  testWidgets('admin accounts screen renders its header without a backend', (
    tester,
  ) async {
    usePhoneSurface(tester);
    await tester.pumpWidget(testApp(const AdminAccountsListScreen()));
    await tester.pump();
    await tester.pump();

    expect(find.text('Accounts'), findsOneWidget);
    // The list failed to load (no Supabase), so the error state is shown.
    expect(find.text('Could not load the data'), findsOneWidget);
  });

  testWidgets('admin edit sheet renders its fields', (tester) async {
    usePhoneSurface(tester);
    const account = Account(
      id: 'acc-1',
      fullName: 'Test Student',
      username: 'tester',
      role: 'student',
      isActive: true,
      mustChangePassword: false,
      studentNumber: 'STU-1',
    );
    await tester.pumpWidget(
      testApp(
        Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => showEditAccountSheet(
                  context,
                  account: account,
                  isSelf: false,
                ),
                child: const Text('open sheet'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('open sheet'));
    await tester.pumpAndSettle();

    expect(find.text('Edit account'), findsOneWidget);
    expect(find.text('Student number'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
    expect(find.text('Reset password'), findsOneWidget);
  });
}
