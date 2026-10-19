import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../features/admin/accounts/admin_accounts_list_screen.dart';
import '../../features/admin/accounts/admin_create_account_screen.dart';
import '../../features/auth/change_password_screen.dart';
import '../../features/auth/login_screen.dart';
import '../../features/notifications/notifications_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/student/history/attendance_history_screen.dart';
import '../../features/student/scanner/student_scanner_screen.dart';
import '../../features/student/stats/attendance_stats_screen.dart';
import '../../features/taker/attendance_list/session_attendance_list_screen.dart';
import '../../features/taker/dashboard/taker_dashboard_screen.dart';
import '../../features/taker/reports/reports_screen.dart';
import '../../features/taker/session_qr/session_qr_screen.dart';
import '../app_boot.dart';
import '../auth/auth_service.dart';
import 'tab_shells.dart';

const splashPath = '/splash';
const loginPath = '/';
const changePasswordPath = '/change-password';
const adminPath = '/admin/accounts';
const adminCreatePath = '/admin/accounts/new';
const profilePath = '/profile';
const notificationsPath = '/notifications';

String _homeFor(AuthService auth) {
  if (auth.isAdmin) return adminPath;
  if (auth.isStudent) return '/student/scan';
  return '/taker/dashboard';
}

GoRouter buildRouter(AuthService auth) => GoRouter(
  initialLocation: splashPath,
  // Re-evaluates the redirects when the session changes AND when the splash
  // has had its minimum time on screen.
  refreshListenable: Listenable.merge([auth, AppBoot.ready]),
  redirect: (context, state) {
    final location = state.matchedLocation;
    final status = auth.status;

    // Booting (or still restoring the session): stay on the splash.
    final booting = !AppBoot.ready.value || status == AuthStatus.loading;
    if (booting) return location == splashPath ? null : splashPath;
    if (location == splashPath) {
      return status == AuthStatus.signedOut ? loginPath : _homeFor(auth);
    }

    if (status == AuthStatus.signedOut) {
      return location == loginPath ? null : loginPath;
    }

    if (status == AuthStatus.needsPasswordChange) {
      return location == changePasswordPath ? null : changePasswordPath;
    }

    if (location == loginPath || location == changePasswordPath) {
      return _homeFor(auth);
    }

    if (location.startsWith('/admin') && !auth.isAdmin) {
      return _homeFor(auth);
    }

    return null;
  },
  routes: [
    GoRoute(path: splashPath, builder: (c, s) => const SplashScreen()),
    GoRoute(path: loginPath, builder: (c, s) => const LoginScreen()),
    GoRoute(
      path: changePasswordPath,
      builder: (c, s) => const ChangePasswordScreen(),
    ),
    GoRoute(
      path: adminPath,
      builder: (c, s) => const AdminAccountsListScreen(),
    ),
    GoRoute(
      path: adminCreatePath,
      builder: (c, s) => const AdminCreateAccountScreen(),
    ),
    GoRoute(path: profilePath, builder: (c, s) => const ProfileScreen()),
    GoRoute(
      path: notificationsPath,
      builder: (c, s) => const NotificationsScreen(),
    ),
    // The tabs of each role live in a shell: they stay mounted while the user
    // moves between them, so a switch is instant and the bar's floating
    // container animates instead of the page being rebuilt.
    StatefulShellRoute.indexedStack(
      builder: (c, s, shell) => TakerTabsShell(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/taker/dashboard',
              builder: (c, s) => const TakerDashboardScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/taker/session-qr',
              builder: (c, s) => const SessionQrScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/taker/reports',
              builder: (c, s) => const ReportsScreen(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/taker/attendance',
      builder: (c, s) =>
          SessionAttendanceListScreen(sessionId: s.extra as int?),
    ),
    StatefulShellRoute.indexedStack(
      builder: (c, s, shell) => StudentTabsShell(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/student/history',
              builder: (c, s) => const AttendanceHistoryScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/student/scan',
              builder: (c, s) => const StudentScannerScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/student/stats',
              builder: (c, s) => const AttendanceStatsScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
  errorBuilder: (context, state) => const SizedBox.shrink(),
);
