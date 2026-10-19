import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../shared/widgets/ui_kit.dart';
import '../theme/app_theme.dart';

/// Scaffold around the taker tabs.
///
/// The tabs sit in a [StatefulShellRoute.indexedStack], so every tab that has
/// been opened stays mounted: switching tabs is instant (nothing is rebuilt and
/// nothing is fetched again) and the container in the floating bar simply
/// animates to the tab that was tapped.
class TakerTabsShell extends StatelessWidget {
  const TakerTabsShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: shell,
      bottomNavigationBar: TakerBottomNav(
        index: shell.currentIndex,
        onSelect: (i) => shell.goBranch(
          i,
          initialLocation: i == shell.currentIndex,
        ),
      ),
    );
  }
}

/// Scaffold around the student tabs (same idea as [TakerTabsShell]).
class StudentTabsShell extends StatelessWidget {
  const StudentTabsShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: shell,
      bottomNavigationBar: StudentBottomNav(
        index: shell.currentIndex,
        onSelect: (i) => shell.goBranch(
          i,
          initialLocation: i == shell.currentIndex,
        ),
      ),
    );
  }
}
