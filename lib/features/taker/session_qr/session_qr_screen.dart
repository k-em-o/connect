import 'dart:async';
import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../../../core/i18n/app_locale.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/ui_kit.dart';
import '../../sessions/models.dart';
import '../../sessions/session_errors.dart';
import '../../sessions/sessions_repository.dart';
import 'create_session_sheet.dart';
import 'widgets/live_roster_card.dart';
import 'widgets/qr_panel.dart';
import 'widgets/session_header_card.dart';

/// Taker screen: opens/holds today's session and shows the rotating QR that
/// students scan.
///
/// The countdown lives in a [ValueNotifier] so the 1-second tick repaints only
/// the ring, never the whole page; attendance arrives through realtime.
class SessionQrScreen extends StatefulWidget {
  const SessionQrScreen({super.key});

  @override
  State<SessionQrScreen> createState() => _SessionQrScreenState();
}

class _SessionQrScreenState extends State<SessionQrScreen> {
  TodayStats? _stats;
  QrToken? _token;
  List<AttendanceEntry> _entries = const [];
  int _presentCount = 0;

  /// Seconds until the QR rotates — listened to by the ring/pill only.
  final ValueNotifier<int> _secondsLeft = ValueNotifier<int>(0);
  int _validitySeconds = 10;

  bool _loading = true;
  bool _closing = false;
  String? _error;

  Timer? _rotateTimer;
  Timer? _tick;
  StreamSubscription<List<Map<String, dynamic>>>? _sub;

  @override
  void initState() {
    super.initState();
    _boot();
  }

  @override
  void dispose() {
    _rotateTimer?.cancel();
    _tick?.cancel();
    _sub?.cancel();
    _secondsLeft.dispose();
    super.dispose();
  }

  Future<void> _boot() async {
    _rotateTimer?.cancel();
    _sub?.cancel();
    _sub = null;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final stats = await SessionsRepository.todayStats();
      if (!mounted) return;

      setState(() {
        _stats = stats;
        _presentCount = stats.present;
        _loading = false;
        if (stats.sessionId == null || !stats.isOpen) {
          _token = null;
          _entries = const [];
        }
      });

      if (stats.sessionId != null && stats.isOpen) {
        await _rotate();
        _startTick();
        _watch(stats.sessionId!);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e is SessionsException ? e.message : 'generic';
      });
    }
  }

  void _startTick() {
    _tick?.cancel();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_secondsLeft.value > 0) _secondsLeft.value -= 1;
    });
  }

  /// Fetches a fresh token and schedules the next rotation just before expiry.
  Future<void> _rotate() async {
    final id = _stats?.sessionId;
    if (id == null) return;
    try {
      final token = await SessionsRepository.rotateToken(id);
      if (!mounted) return;
      _rotateTimer?.cancel();
      setState(() {
        _token = token;
        _validitySeconds = math.max(token.validitySeconds, 1);
        _error = null;
      });
      _secondsLeft.value = math.max(token.validitySeconds - 2, 0);
      _rotateTimer = Timer(
        Duration(seconds: math.max(token.validitySeconds - 2, 3)),
        _rotate,
      );
    } catch (e) {
      if (!mounted) return;
      _rotateTimer?.cancel();
      final code = e is SessionsException ? e.message : 'generic';
      // Closed elsewhere: refresh so the UI flips to the closed state.
      if (code == 'session_closed' || code == 'session_not_found') {
        await _boot();
        return;
      }
      setState(() => _error = code);
    }
  }

  void _watch(int sessionId) {
    _sub = SessionsRepository.attendanceStream(sessionId).listen(
      (rows) {
        if (!mounted) return;
        setState(() => _presentCount = rows.length);
        _loadEntries(sessionId);
      },
      onError: (_) {
        // Realtime is best-effort; the roster still loads once below.
      },
    );
    _loadEntries(sessionId);
  }

  Future<void> _loadEntries(int sessionId) async {
    try {
      final list = await SessionsRepository.sessionAttendance(sessionId);
      if (!mounted) return;
      setState(() {
        _entries = list;
        _presentCount = list.length;
      });
    } catch (_) {
      // Ignore transient roster errors — the live counter still updates.
    }
  }

  Future<void> _closeSession() async {
    final id = _stats?.sessionId;
    if (id == null || _closing) return;

    setState(() => _closing = true);
    try {
      await SessionsRepository.closeSession(id);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('sessionClosedMsg'.tr())));
      context.go('/taker/dashboard');
    } catch (e) {
      if (!mounted) return;
      setState(() => _closing = false);
      final msg = e is SessionsException
          ? sessionErrorText(e.message)
          : 'errGenericSession'.tr();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  Future<void> _openCreate() async {
    final created = await showCreateSessionSheet(context);
    if (created != null && mounted) {
      ScaffoldMessenger.of(context).clearSnackBars();
      await _boot();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Follows the app language (see [AppLocale.watch]).
    AppLocale.watch(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: DarkTopBar(
        title: 'takerQrTitle'.tr(),
        subtitle: 'takerAccess'.tr(),
      ),
      body: _body(),
    );
  }

  Widget _body() {
    if (_loading) {
      return Skeletonizer(
        child: _sessionBody(
          stats: _stubStats,
          entries: const [],
          present: 18,
          interactive: false,
        ),
      );
    }

    final sessionId = _stats?.sessionId;
    if (_error != null && sessionId == null) {
      return EmptyState(
        icon: Icons.error_outline,
        title: sessionErrorText(_error!),
        danger: true,
        action: FilledButton(
          onPressed: _boot,
          child: Text('scanAgain'.tr()),
        ),
      );
    }
    if (sessionId == null) {
      return EmptyState(
        icon: Icons.event_busy_outlined,
        title: 'noOpenSession'.tr(),
        subtitle: 'noOpenSessionSub'.tr(),
        action: SizedBox(
          height: 52.h,
          child: FilledButton(
            onPressed: _openCreate,
            child: Text('createSession'.tr()),
          ),
        ),
      );
    }
    if (!(_stats?.isOpen ?? false)) {
      return EmptyState(
        icon: Icons.lock_outline,
        title: 'errSessionClosed'.tr(),
        action: SizedBox(
          height: 52.h,
          child: FilledButton(
            onPressed: _openCreate,
            child: Text('reopenSession'.tr()),
          ),
        ),
      );
    }
    return _sessionBody(
      stats: _stats!,
      entries: _entries,
      present: _presentCount,
      interactive: true,
    );
  }

  /// Shape-accurate stand-in used by [Skeletonizer] while loading.
  static final _stubStats = TodayStats(
    sessionId: 0,
    status: 'open',
    totalStudents: 40,
    present: 18,
    absent: 22,
    title: 'CS301 — Distributed Systems',
    details: 'Hall B-204',
    takerName: 'Dr. Sarah',
  );

  Widget _sessionBody({
    required TodayStats stats,
    required List<AttendanceEntry> entries,
    required int present,
    required bool interactive,
  }) {
    return RefreshIndicator(
      onRefresh: _boot,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(16.w),
        children: [
          SessionHeaderCard(stats: stats, presentCount: present),
          SizedBox(height: 12.h),
          QrPanel(
            token: _token,
            secondsLeft: _secondsLeft,
            totalSeconds: _validitySeconds,
          ),
          SizedBox(height: 12.h),
          LiveRosterCard(entries: entries, presentCount: present),
          SizedBox(height: 12.h),
          SizedBox(
            height: 52.h,
            child: OutlinedButton.icon(
              onPressed: interactive && !_closing ? _closeSession : null,
              icon: Icon(
                Icons.lock_outline,
                size: 18.sp,
                color: AppColors.barRed,
              ),
              label: Text(
                'closeSession'.tr(),
                style: TextStyle(color: AppColors.barRed),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(
                  color: AppColors.barRed.withValues(alpha: 0.5),
                ),
              ),
            ),
          ),
          SizedBox(height: 16.h),
        ],
      ),
    );
  }
}
