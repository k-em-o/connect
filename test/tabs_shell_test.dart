import 'package:connect/core/i18n/app_locale.dart';
import 'package:connect/core/theme/app_theme.dart';
import 'package:connect/features/student/history/attendance_history_screen.dart';
import 'package:connect/features/student/scanner/student_scanner_screen.dart';
import 'package:connect/features/student/stats/attendance_stats_screen.dart';
import 'package:connect/shared/widgets/ui_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_app.dart';

/// The tabs live in a `StatefulShellRoute`, so a tap on the bar switches the
/// branch instead of rebuilding a page, and the container inside the bar glides
/// to the tab that was tapped.
void main() {
  testWidgets('student lands on the middle scan tab inside the shell', (
    tester,
  ) async {
    usePhoneSurface(tester);
    await pumpRouterApp(tester, FakeAuthService('student'));
    await tester.pumpAndSettle();

    expect(find.byType(StudentScannerScreen), findsOneWidget);
    expect(find.byType(FloatingNavBar), findsOneWidget);
    // Scan sits in the middle of the student bar.
    expect(
      find.descendant(
        of: find.byType(FloatingNavBar),
        matching: find.text('Scan In'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('the bar container slides (animated) to the tab that was tapped', (
    tester,
  ) async {
    usePhoneSurface(tester);
    await pumpRouterApp(tester, FakeAuthService('student'));
    await tester.pumpAndSettle();

    final pill = find.byKey(navPillKey);
    final start = tester.getCenter(pill).dx;

    // Tap the third tab ("My Stats") — only the label in the bar matches while
    // the stats page is still offstage.
    await tester.tap(
      find.descendant(
        of: find.byType(FloatingNavBar),
        matching: find.text('My Stats'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    final during = tester.getCenter(pill).dx;

    await tester.pumpAndSettle();
    final end = tester.getCenter(pill).dx;

    expect(during, greaterThan(start), reason: 'the container moves');
    expect(during, lessThan(end), reason: 'it has not arrived yet');
    expect(end, greaterThan(start), reason: 'it ends on the new tab');
    expect(find.byType(AttendanceStatsScreen), findsOneWidget);
  });

  testWidgets('switched-away tabs stay alive (no rebuild, no refetch)', (
    tester,
  ) async {
    usePhoneSurface(tester);
    await pumpRouterApp(tester, FakeAuthService('student'));
    await tester.pumpAndSettle();

    // Visit the history tab.
    await tester.tap(
      find.descendant(
        of: find.byType(FloatingNavBar),
        matching: find.text('History'),
      ),
    );
    await tester.pumpAndSettle();
    final historyState = tester.state(
      find.byType(AttendanceHistoryScreen, skipOffstage: false),
    );

    // Away and back: the page was kept mounted the whole time.
    await tester.tap(
      find.descendant(
        of: find.byType(FloatingNavBar),
        matching: find.text('Scan In'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(AttendanceHistoryScreen), findsNothing);

    await tester.tap(
      find.descendant(
        of: find.byType(FloatingNavBar),
        matching: find.text('History'),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      identical(
        historyState,
        tester.state(find.byType(AttendanceHistoryScreen, skipOffstage: false)),
      ),
      isTrue,
    );
  });

  testWidgets('in Arabic the container sits under the first (rightmost) tab', (
    tester,
  ) async {
    usePhoneSurface(tester);
    await tester.pumpWidget(
      testApp(
        const Scaffold(
          backgroundColor: AppColors.background,
          bottomNavigationBar: StudentBottomNav(index: 0),
        ),
        locale: AppLocale.ar,
      ),
    );
    await tester.pumpAndSettle();

    final pill = tester.getCenter(find.byKey(navPillKey)).dx;
    final bar = tester.getCenter(find.byType(FloatingNavBar)).dx;
    expect(
      pill,
      greaterThan(bar),
      reason: 'RTL: the first tab is on the right',
    );
  });
}
