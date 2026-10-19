import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/auth_scope.dart';
import '../../core/i18n/app_locale.dart';
import '../../core/theme/app_theme.dart';
import '../../features/notifications/notifications_repository.dart';

// Note: every widget in this kit calls `AppLocale.watch(context)` in its build,
// so it follows a language switch even when a page builds it with `const`
// (`.tr()` alone creates no rebuild dependency).

// ---------- Sign-out (with confirmation) ----------

/// Asks for confirmation, then signs out. Every entry point (icon button, the
/// profile row, the change-password page) goes through here so the flow stays
/// identical.
Future<void> confirmSignOut(BuildContext context) async {
  final auth = AuthScope.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (dctx) => AlertDialog(
      title: Text('signOutTitle'.tr()),
      content: Text('signOutConfirm'.tr()),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dctx).pop(false),
          child: Text('cancel'.tr()),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dctx).pop(true),
          child: Text('signOut'.tr()),
        ),
      ],
    ),
  );
  if (ok == true) {
    // AuthService notifies the router, which redirects to the login page.
    await auth.signOut();
  }
}

class LogoutButton extends StatelessWidget {
  const LogoutButton({super.key, this.color = Colors.white});
  final Color color;

  @override
  Widget build(BuildContext context) {
    AppLocale.watch(context);
    return IconButton(
      tooltip: 'signOut'.tr(),
      onPressed: () => confirmSignOut(context),
      icon: Icon(Icons.logout, color: color),
    );
  }
}

/// Full-width sign-out row — used at the bottom of the profile page.
class SignOutTile extends StatelessWidget {
  const SignOutTile({super.key});

  @override
  Widget build(BuildContext context) {
    AppLocale.watch(context);
    return Material(
      color: AppColors.danger.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        onTap: () => confirmSignOut(context),
        borderRadius: BorderRadius.circular(14.r),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 15.h),
          child: Row(
            children: [
              Icon(Icons.logout, size: 20.sp, color: AppColors.dangerText),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  'signOut'.tr(),
                  style: TextStyle(
                    fontSize: 14.5.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.dangerText,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right,
                size: 18.sp,
                color: AppColors.dangerText.withValues(alpha: 0.6),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------- Pills ----------
enum PillKind { success, warning, danger, info, live, neutral }

class Pill extends StatelessWidget {
  const Pill(this.label, this.kind, {super.key, this.big = false});
  final String label;
  final PillKind kind;
  final bool big;

  @override
  Widget build(BuildContext context) {
    AppLocale.watch(context);
    final (bg, fg) = switch (kind) {
      PillKind.success => (
        AppColors.success.withValues(alpha: 0.16),
        AppColors.successText,
      ),
      PillKind.warning => (
        AppColors.warning.withValues(alpha: 0.22),
        AppColors.warningText,
      ),
      PillKind.danger => (
        AppColors.danger.withValues(alpha: 0.16),
        AppColors.dangerText,
      ),
      PillKind.info => (
        AppColors.secondary.withValues(alpha: 0.12),
        AppColors.primary,
      ),
      PillKind.live => (
        AppColors.success.withValues(alpha: 0.16),
        AppColors.successText,
      ),
      PillKind.neutral => (
        AppColors.surfaceHighest,
        AppColors.onSurfaceVariant,
      ),
    };
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: big ? 12.w : 8.w,
        vertical: big ? 6.h : 4.h,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: big ? 12.sp : 11.sp,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}

// ---------- Avatars (initials — no network images, offline-first) ----------
class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar(
    this.name, {
    super.key,
    this.size = 48,
    this.dot,
    this.photo = false,
  });
  final String name;
  final double size;
  final Color? dot; // presence dot
  final bool photo; // tinted bg to suggest photo

  @override
  Widget build(BuildContext context) {
    AppLocale.watch(context);
    final h = name.hashCode % 3;
    final bg = photo
        ? const [Color(0xFFD9C8F5), Color(0xFFC4D9C8), Color(0xFFF0D9B5)][h]
        : AppColors.surfaceHigh;
    final fg = photo ? AppColors.primaryDark : AppColors.primary;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: size.w,
          height: size.w,
          decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: Text(
            _initials(name),
            style: TextStyle(
              fontSize: (size * 0.36).sp,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ),
        if (dot != null)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: 12.w,
              height: 12.w,
              decoration: BoxDecoration(
                color: dot,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
          ),
      ],
    );
  }

  String _initials(String n) {
    final p = n.split(' ');
    if (p.length == 1) return p[0].substring(0, 1).toUpperCase();
    return (p[0].substring(0, 1) + p[1].substring(0, 1)).toUpperCase();
  }
}

// ---------- Progress bar ----------
class ThinProgress extends StatelessWidget {
  const ThinProgress(
    this.value, {
    super.key,
    this.color = AppColors.success,
    this.height = 8,
  });
  final double value;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    AppLocale.watch(context);
    return Container(
      height: height.h,
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(999),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: value.clamp(0.0, 1.0),
        child: Container(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
    );
  }
}

// ---------- Dark top bar (logo + title + actions) ----------
class DarkTopBar extends StatelessWidget implements PreferredSizeWidget {
  const DarkTopBar({
    super.key,
    required this.title,
    this.subtitle,
    this.actions,
    this.leading,
    this.showBack = false,
    this.showNotifications = true,
    this.showProfile = true,
  });
  final String title;
  final String? subtitle;
  final List<Widget>? actions;

  /// Custom leading widget (e.g. an explicit back button that calls `go`).
  final Widget? leading;

  /// Shows a back arrow (for pushed pages such as Profile / Notifications).
  final bool showBack;
  final bool showNotifications;
  final bool showProfile;

  @override
  Size get preferredSize => Size.fromHeight(64.h);

  @override
  Widget build(BuildContext context) {
    AppLocale.watch(context);
    return AppBar(
      automaticallyImplyLeading: showBack && leading == null,
      leading: leading,
      titleSpacing: leading == null ? 16.w : 0,
      title: Row(
        children: [
          const _AppMark(),
          SizedBox(width: 10.w),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (subtitle != null)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.sp,
                      letterSpacing: 1.2,
                      color: AppColors.onPrimaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        ...?actions,
        if (showNotifications) const NotificationBell(),
        if (showProfile) const ProfileButton(),
      ],
    );
  }
}

/// The rounded app logo used on the left of [DarkTopBar].
class _AppMark extends StatelessWidget {
  const _AppMark();

  @override
  Widget build(BuildContext context) {
    AppLocale.watch(context);
    return Container(
      width: 36.w,
      height: 36.w,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset('assets/icon/app_icon.png'),
    );
  }
}

// ---------- Notification bell (opens /notifications, shows a badge) ----------
class NotificationBell extends StatefulWidget {
  const NotificationBell({super.key, this.color = Colors.white});
  final Color color;

  @override
  State<NotificationBell> createState() => _NotificationBellState();
}

class _NotificationBellState extends State<NotificationBell> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final role = AuthScope.of(context).role;
    if (role != null) NotificationsRepository.refreshUnread(role: role);
  }

  @override
  Widget build(BuildContext context) {
    AppLocale.watch(context);
    return ValueListenableBuilder<int>(
      valueListenable: NotificationsRepository.unread,
      builder: (context, count, _) => IconButton(
        tooltip: 'notifications'.tr(),
        onPressed: () => context.push('/notifications'),
        icon: Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(Icons.notifications_none, color: widget.color),
            if (count > 0)
              Positioned(
                right: -3.w,
                top: -3.w,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  constraints: BoxConstraints(minWidth: 16.w),
                  height: 16.w,
                  decoration: const BoxDecoration(
                    color: AppColors.danger,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    count > 9 ? '9+' : '$count',
                    style: TextStyle(
                      fontSize: 9.sp,
                      height: 1,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ---------- Profile shortcut (opens /profile) ----------
class ProfileButton extends StatelessWidget {
  const ProfileButton({super.key});

  @override
  Widget build(BuildContext context) {
    AppLocale.watch(context);
    return Padding(
      padding: EdgeInsets.only(right: 12.w),
      child: GestureDetector(
        onTap: () => context.push('/profile'),
        child: Container(
          width: 34.w,
          height: 34.w,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(10.r),
          ),
          alignment: Alignment.center,
          child: Icon(Icons.person, color: Colors.white, size: 19.sp),
        ),
      ),
    );
  }
}

// ---------- Floating bottom navigation (taker + student) ----------

/// How long the floating container takes to reach the tab that was tapped.
const _navSlideDuration = Duration(milliseconds: 340);

/// The sliding container inside a [FloatingNavBar] (used by the tests to watch
/// it move).
const navPillKey = ValueKey('navPill');

/// One tab of a [FloatingNavBar].
@immutable
class NavBarTab {
  const NavBarTab({
    required this.icon,
    required this.label,
    this.filled = false,
  });

  final IconData icon;
  final String label;

  /// Primary action: the floating container turns into a solid primary circle
  /// whenever this tab is the selected one.
  final bool filled;
}

/// Floating, rounded, opaque bar — the iOS-style pill, but painted with our own
/// solid colour (no frosted-glass blur). Sits above the system navigation bar.
///
/// ONE container floats inside the bar and slides (with an animation) to the
/// tab that was selected; the icons and labels sit on top of it.
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    required this.index,
    required this.tabs,
    required this.onSelect,
  });

  final int index;
  final List<NavBarTab> tabs;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    AppLocale.watch(context);
    final radius = BorderRadius.circular(26.r);
    final selected = index.clamp(0, tabs.length - 1);
    // The tabs are laid out in the reading direction, so in Arabic the first
    // tab is the rightmost one — mirror the slot for the physical `left`.
    final slot = Directionality.of(context) == ui.TextDirection.rtl
        ? tabs.length - 1 - selected
        : selected;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        14.w,
        0,
        14.w,
        10.h + MediaQuery.viewPaddingOf(context).bottom,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: const [
            BoxShadow(
              color: Color(0x24241C52),
              blurRadius: 22,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Material(
          color: Colors.white,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 7.h),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final cell = constraints.maxWidth / tabs.length;
                final pill = cell * 0.76;
                return Stack(
                  children: [
                    // The container: it glides to the selected tab and morphs
                    // into the primary circle on the primary-action tab.
                    AnimatedPositioned(
                      duration: _navSlideDuration,
                      curve: Curves.easeOutCubic,
                      left: cell * slot + (cell - pill) / 2,
                      top: 5.h,
                      width: pill,
                      height: 32.w,
                      child: AnimatedContainer(
                        key: navPillKey,
                        duration: _navSlideDuration,
                        curve: Curves.easeOutCubic,
                        decoration: BoxDecoration(
                          color: tabs[selected].filled
                              ? AppColors.primary
                              : AppColors.accent.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        for (var i = 0; i < tabs.length; i++)
                          _NavBarButton(
                            tab: tabs[i],
                            active: i == selected,
                            onTap: () => onSelect(i),
                          ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// The icon + label of one tab, drawn on top of the floating container.
class _NavBarButton extends StatelessWidget {
  const _NavBarButton({
    required this.tab,
    required this.active,
    required this.onTap,
  });

  final NavBarTab tab;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    AppLocale.watch(context);
    final color = tab.filled
        ? (active ? Colors.white : AppColors.primary)
        : (active ? AppColors.primary : AppColors.textSecondary);

    return Expanded(
      child: Semantics(
        button: true,
        selected: active,
        label: tab.label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18.r),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 5.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 32.w,
                  child: Center(
                    child: TweenAnimationBuilder<Color?>(
                      tween: ColorTween(end: color),
                      duration: _navSlideDuration,
                      curve: Curves.easeOut,
                      builder: (context, value, _) => Icon(
                        tab.icon,
                        size: tab.filled ? 22.sp : 20.sp,
                        color: value ?? color,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 3.h),
                AnimatedDefaultTextStyle(
                  duration: _navSlideDuration,
                  curve: Curves.easeOut,
                  style: TextStyle(
                    fontSize: 10.5.sp,
                    fontWeight: active || tab.filled
                        ? FontWeight.w700
                        : FontWeight.w500,
                    color: color,
                  ),
                  child: Text(
                    tab.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Taker tabs: dashboard – QR session (primary action, in the middle) –
/// reports.
class TakerBottomNav extends StatelessWidget {
  const TakerBottomNav({super.key, required this.index, this.onSelect});

  /// 0 dashboard, 1 QR, 2 reports.
  final int index;

  /// What to do with the tab the user tapped. When null the bar navigates by
  /// itself; the router shells pass `StatefulNavigationShell.goBranch` so the
  /// tabs keep their state instead of being rebuilt.
  final ValueChanged<int>? onSelect;

  static const _paths = [
    '/taker/dashboard',
    '/taker/session-qr',
    '/taker/reports',
  ];

  @override
  Widget build(BuildContext context) {
    AppLocale.watch(context);
    return FloatingNavBar(
      index: index,
      onSelect: (i) {
        final select = onSelect;
        if (select != null) {
          select(i);
        } else {
          context.go(_paths[i]);
        }
      },
      tabs: [
        NavBarTab(icon: Icons.grid_view_rounded, label: 'navDashboard'.tr()),
        NavBarTab(
          icon: Icons.qr_code_2,
          label: 'navScanQr'.tr(),
          filled: true,
        ),
        NavBarTab(icon: Icons.bar_chart_rounded, label: 'navReports'.tr()),
      ],
    );
  }
}

/// Student tabs: history – scan in (primary action, in the middle) – stats.
class StudentBottomNav extends StatelessWidget {
  const StudentBottomNav({super.key, required this.index, this.onSelect});

  /// 0 history, 1 scan in, 2 stats.
  final int index;

  /// See [TakerBottomNav.onSelect].
  final ValueChanged<int>? onSelect;

  static const _paths = [
    '/student/history',
    '/student/scan',
    '/student/stats',
  ];

  @override
  Widget build(BuildContext context) {
    AppLocale.watch(context);
    return FloatingNavBar(
      index: index,
      onSelect: (i) {
        final select = onSelect;
        if (select != null) {
          select(i);
        } else {
          context.go(_paths[i]);
        }
      },
      tabs: [
        NavBarTab(
          icon: Icons.calendar_month_rounded,
          label: 'navHistory'.tr(),
        ),
        NavBarTab(
          icon: Icons.qr_code_scanner_rounded,
          label: 'navScanIn'.tr(),
          filled: true,
        ),
        NavBarTab(icon: Icons.auto_graph_rounded, label: 'navStats'.tr()),
      ],
    );
  }
}

// ---------- Labelled text field (live input) ----------
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.helper,
    this.icon,
    this.obscure = false,
    this.keyboardType,
    this.textInputAction,
    this.onSubmitted,
    this.onChanged,
    this.validator,
    this.pass = false,
    this.onPass,
  });

  final TextEditingController? controller;
  final String? label;
  final String? hint;
  final String? helper;
  final IconData? icon;
  final bool obscure;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final String? Function(String?)? validator;
  final Function()? onPass;
  final bool pass;

  @override
  Widget build(BuildContext context) {
    AppLocale.watch(context);
    return FormField<String>(
      initialValue: controller?.text ?? '',
      validator: validator,
      builder: (field) {
        final hasError = field.hasError;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (label != null) ...[
              Text(
                label!,
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 6.h),
            ],

            // ---------------- FIELD ----------------
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12.r),
              ),
              padding: EdgeInsets.symmetric(horizontal: 8.w),
              child: TextField(
                controller: controller,
                obscureText: obscure,
                keyboardType: keyboardType,
                textInputAction: textInputAction,
                onSubmitted: onSubmitted,
                onChanged: (value) {
                  field.didChange(value);
                  onChanged?.call(value);
                },
                style: TextStyle(color: AppColors.onSurface),
                decoration: InputDecoration(
                  border: InputBorder.none,

                  prefixIcon: icon == null
                      ? null
                      : Icon(
                          icon,
                          color: hasError ? AppColors.error : AppColors.primary,
                        ),

                  hintText: hint,
                  hintStyle: TextStyle(color: AppColors.textSecondary),

                  suffixIcon: pass
                      ? IconButton(
                          onPressed: onPass,
                          icon: Icon(
                            obscure
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color: AppColors.secondary,
                          ),
                        )
                      : null,
                ),
              ),
            ),

            // ---------------- ERROR ----------------
            if (field.errorText != null) ...[
              SizedBox(height: 5.h),
              Padding(
                padding: EdgeInsets.only(left: 4.w),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 14.sp,
                      color: AppColors.error,
                    ),
                    SizedBox(width: 4.w),
                    Expanded(
                      child: Text(
                        field.errorText!,
                        style: TextStyle(
                          fontSize: 11.sp,
                          height: 1.25,
                          color: AppColors.error,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // ---------------- HELPER ----------------
            if (helper != null && !hasError) ...[
              SizedBox(height: 4.h),
              Text(
                helper!,
                style: TextStyle(
                  fontSize: 11.sp,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

// ---------- Section card helper ----------
class CardBox extends StatelessWidget {
  const CardBox({super.key, required this.child, this.padding, this.color});
  final Widget child;
  final double? padding;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    AppLocale.watch(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(padding ?? 16.w),
      decoration: BoxDecoration(
        color: color ?? Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF211B3D).withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Coloured note with an icon, a bold heading and body copy — used for
/// success/error explanations across the admin and auth pages.
class MessageBanner extends StatelessWidget {
  const MessageBanner({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    required this.foreground,
    required this.background,
  });

  final IconData icon;
  final String title;
  final String body;
  final Color foreground;
  final Color background;

  @override
  Widget build(BuildContext context) {
    AppLocale.watch(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18.sp, color: foreground),
          SizedBox(width: 8.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w800,
                    color: foreground,
                  ),
                ),
                Text(
                  body,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: foreground,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Centred "nothing here / something failed" panel with an optional action.
class EmptyState extends StatelessWidget {  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.action,
    this.danger = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? action;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    AppLocale.watch(context);
    return Center(
      child: Padding(
        padding: EdgeInsets.all(28.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72.w,
              height: 72.w,
              decoration: BoxDecoration(
                color: danger
                    ? AppColors.danger.withValues(alpha: 0.12)
                    : AppColors.surfaceContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 34.sp,
                color: danger ? AppColors.dangerText : AppColors.secondary,
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w800),
            ),
            if (subtitle != null) ...[
              SizedBox(height: 6.h),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.sp,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
            if (action != null) ...[
              SizedBox(height: 18.h),
              SizedBox(width: double.infinity, child: action),
            ],
          ],
        ),
      ),
    );
  }
}
