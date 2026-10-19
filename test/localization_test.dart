import 'package:connect/core/i18n/app_locale.dart';
import 'package:connect/core/theme/app_theme.dart';
import 'package:connect/features/auth/login_screen.dart';
import 'package:connect/features/profile/profile_screen.dart';
import 'package:connect/shared/widgets/ui_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_app.dart';

/// A language switch must repaint the current page immediately — no manual
/// refresh, no restart. These tests pin that behaviour (`.tr()` alone reads
/// the global controller, so pages subscribe with `AppLocale.watch`).
void main() {
  testWidgets('login page follows the language switch instantly', (
    tester,
  ) async {
    usePhoneSurface(tester);
    await tester.pumpWidget(testApp(const LoginScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('تسجيل الدخول'), findsNothing);

    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();

    expect(find.text('تسجيل الدخول'), findsOneWidget);
    expect(find.text('Sign In'), findsNothing);
  });

  testWidgets('profile page (incl. const sign-out row) follows the switch', (
    tester,
  ) async {
    usePhoneSurface(tester);
    await tester.pumpWidget(testApp(const ProfileScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Sign out'), findsOneWidget);
    expect(find.text('Language'), findsWidgets);

    await tester.ensureVisible(find.byIcon(Icons.language));
    await tester.tap(find.byIcon(Icons.language));
    await tester.pumpAndSettle();

    expect(find.text('تسجيل الخروج'), findsOneWidget);
    expect(find.text('اللغة'), findsWidgets);
    expect(find.text('Sign out'), findsNothing);
    expect(find.text('Language'), findsNothing);
  });

  testWidgets('floating bar labels follow the switch (const child)', (
    tester,
  ) async {
    usePhoneSurface(tester);
    await tester.pumpWidget(
      testApp(
        const Scaffold(
          backgroundColor: AppColors.background,
          bottomNavigationBar: StudentBottomNav(index: 1),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(FloatingNavBar), findsOneWidget);
    expect(find.text('Scan In'), findsOneWidget);
    expect(find.text('تحضير بالمسح'), findsNothing);

    // The bar has no switch of its own; flip the locale through the same
    // helper the language tiles use.
    final context = tester.element(find.byType(FloatingNavBar));
    AppLocale.toggle(context);
    await tester.pumpAndSettle();

    expect(find.text('تحضير بالمسح'), findsOneWidget);
    expect(find.text('Scan In'), findsNothing);
  });
}
