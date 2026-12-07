import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../core/language/app_language.dart';

import '../../../core/auth/auth_scope.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/ui_kit.dart';
import '../../sessions/models.dart';
import '../../sessions/sessions_repository.dart';
import '../session_qr/create_session_sheet.dart';
import 'widgets/dashboard_header.dart';
import 'widgets/session_hero_card.dart';
import 'widgets/today_session_card.dart';

/// Taker home: real greeting, today's session and the most recent sessions —
/// everything comes from the database (no demo cards).
class TakerDashboardScreen extends StatefulWidget {
  const TakerDashboardScreen({super.key});

  @override
  State<TakerDashboardScreen> createState() => _TakerDashboardScreenState();
}

class _TakerDashboardScreenState extends State<TakerDashboardScreen> {
  TodayStats? _stats;
  List<SessionSummary> _recent = const [];
  bool _loading = true;
  bool _loadingRecent = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await Future.wait([_loadStats(), _loadRecent()]);
  }

  Future<void> _loadStats() async {
    try {
      final stats = await SessionsRepository.todayStats();
      if (!mounted) return;
      setState(() {
        _stats = stats;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  Future<void> _loadRecent() async {
    try {
      final rows = await SessionsRepository.recentSessions();
      if (!mounted) return;
      setState(() {
        _recent = rows;
        _loadingRecent = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingRecent = false);
    }
  }

  /// Starts (or reopens) today's session, then jumps to the QR page.
  Future<void> _startSession() async {
    final started = await showCreateSessionSheet(context);
    if (started != null && mounted) {
      context.go('/taker/session-qr');
    }
  }

  void _openQr() => context.go('/taker/session-qr');
  void _openRoster({int? sessionId}) =>
      context.go('/taker/attendance', extra: sessionId);

  @override
  Widget build(BuildContext context) {
    // Follows the app language (see [AppLocale.watch]).
    AppLanguage.watch(context);
    final me = (AuthScope.of(context).profile?.fullName ?? '').trim();
    final name = me.isEmpty ? 'roleTaker'.tr() : me;
    final open = _stats?.isOpen ?? false;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: DarkTopBar(
        title: 'navDashboard'.tr(),
        subtitle: 'takerAccess'.tr(),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.all(16.w),
          children: [
            DashboardHeader(name: name, stats: _stats),
            SizedBox(height: 12.h),
            SessionHeroCard(
              stats: _stats,
              loading: _loading,
              onPrimary: () {
                if (_stats?.sessionId != null && open) {
                  _openQr();
                } else {
                  _startSession();
                }
              },
            ),
            SizedBox(height: 12.h),
            DashboardStatsRow(stats: _stats, loading: _loading),
            SizedBox(height: 12.h),
            TodaySessionCard(
              stats: _stats,
              onOpenQr: _openQr,
              onOpenRoster: () => _openRoster(sessionId: _stats?.sessionId),
              onStart: _startSession,
            ),
            SizedBox(height: 12.h),
            RecentSessionsCard(
              rows: _recent,
              loading: _loadingRecent,
              onOpen: (s) => _openRoster(sessionId: s.session.id),
            ),
            SizedBox(height: 16.h),
          ],
        ),
      ),
    );
  }
}
