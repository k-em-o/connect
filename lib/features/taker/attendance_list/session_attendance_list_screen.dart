import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../../../core/language/app_language.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/csv_file.dart';
import '../../../shared/widgets/ui_kit.dart';
import '../../sessions/models.dart';
import '../../sessions/session_errors.dart';
import '../../sessions/sessions_repository.dart';
import 'widgets/roster_row.dart';
import 'widgets/roster_summary_card.dart';

/// Taker screen: live attendance roster.
///
/// Opened with no argument it shows **today's** session (live, with realtime
/// updates); opened with a `sessionId` (from the dashboard's recent list) it
/// shows that session's final roster.
class SessionAttendanceListScreen extends StatefulWidget {
  const SessionAttendanceListScreen({super.key, this.sessionId});

  final int? sessionId;

  @override
  State<SessionAttendanceListScreen> createState() =>
      _SessionAttendanceListScreenState();
}

class _SessionAttendanceListScreenState
    extends State<SessionAttendanceListScreen> {
  AttendanceSession? _session;
  List<AttendanceEntry> _present = const [];
  List<Absentee> _absent = const [];

  bool _loading = true;
  bool _closing = false;
  String? _error;
  String _query = '';
  int _filter = 0; // 0 = all, 1 = present, 2 = absent

  StreamSubscription<List<Map<String, dynamic>>>? _sub;

  bool get _isToday => widget.sessionId == null;

  @override
  void initState() {
    super.initState();
    _boot();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _boot() async {
    _sub?.cancel();
    _sub = null;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final session = await _resolveSession();
      if (!mounted) return;
      setState(() {
        _session = session;
        _loading = false;
      });
      if (session == null) return;

      await _load();
      if (_isToday && session.isOpen) {
        _sub = SessionsRepository.attendanceStream(session.id).listen(
          (_) => _load(),
          onError: (_) {
            // Realtime is best-effort; pull-to-refresh still works.
          },
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e is SessionsException ? e.message : 'generic';
      });
    }
  }

  Future<AttendanceSession?> _resolveSession() async {
    final id = widget.sessionId;
    if (id != null) return SessionsRepository.sessionById(id);

    final stats = await SessionsRepository.todayStats();
    if (stats.sessionId == null) return null;
    return AttendanceSession(
      id: stats.sessionId!,
      sessionDate: stats.sessionDate,
      status: stats.status,
      startTime: stats.startTime,
      endTime: stats.endTime,
      title: stats.title,
      details: stats.details,
      takerName: stats.takerName,
    );
  }

  Future<void> _load() async {
    final id = _session?.id;
    if (id == null) return;
    try {
      final present = await SessionsRepository.sessionAttendance(id);
      final absent = await SessionsRepository.sessionAbsentees(id);
      if (!mounted) return;
      setState(() {
        _present = present;
        _absent = absent;
      });
    } catch (_) {
      // keep the previous roster on transient errors
    }
  }

  Future<void> _close() async {
    final id = _session?.id;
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

  List<RosterRow> get _allRows => [
    for (final e in _present)
      RosterRow(
        name: e.fullName,
        username: e.username,
        present: true,
        method: e.method,
        at: e.scannedAt,
      ),
    for (final a in _absent)
      RosterRow(name: a.fullName, username: a.username, present: false),
  ];

  List<RosterRow> get _filtered {
    final q = _query.trim().toLowerCase();
    return _allRows.where((r) {
      if (_filter == 1 && !r.present) return false;
      if (_filter == 2 && r.present) return false;
      if (q.isEmpty) return true;
      return r.name.toLowerCase().contains(q) ||
          r.username.toLowerCase().contains(q);
    }).toList();
  }

  /// Downloads the roster as a real `.csv` file (share sheet → Files/Drive/…).
  Future<void> _exportCsv() async {
    final s = _session;
    if (s == null) return;
    final rows = <List<String>>[
      [
        'csvName'.tr(),
        'csvUsername'.tr(),
        'csvStatus'.tr(),
        'csvMethod'.tr(),
        'csvCheckedInAt'.tr(),
      ],
      for (final r in _allRows)
        [
          r.name,
          r.username,
          r.present ? 'present'.tr() : 'absent'.tr(),
          r.method == null
              ? ''
              : (r.method == 'qr' ? 'dynamicQr'.tr() : 'nfcTap'.tr()),
          csvStamp(r.at),
        ],
    ];
    try {
      await shareCsvFile(
        fileName:
            'connect_session_${s.id}_'
            '${isoDate(s.sessionDate ?? DateTime.now())}.csv',
        rows: rows,
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('exportFailed'.tr())));
    }
  }

  @override
  Widget build(BuildContext context) {
    // Follows the app language (see [AppLocale.watch]).
    AppLanguage.watch(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: DarkTopBar(
        title: 'verificationDetails'.tr(),
        subtitle: 'takerAccess'.tr(),
        leading: IconButton(
          onPressed: () => context.go('/taker/dashboard'),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          tooltip: 'navDashboard'.tr(),
        ),
      ),
      body: _body(),
    );
  }

  Widget _body() {
    if (_loading) return const _RosterSkeleton();

    final session = _session;
    if (_error != null && session == null) {
      return EmptyState(
        icon: Icons.error_outline,
        title: sessionErrorText(_error!),
        danger: true,
        action: FilledButton(onPressed: _boot, child: Text('scanAgain'.tr())),
      );
    }
    if (session == null) {
      return EmptyState(
        icon: Icons.event_busy_outlined,
        title: _isToday ? 'noOpenSession'.tr() : 'errSessionNotFound'.tr(),
        subtitle: _isToday ? 'noOpenSessionSub'.tr() : null,
        action: FilledButton(
          onPressed: () => context.go('/taker/dashboard'),
          child: Text('navDashboard'.tr()),
        ),
      );
    }

    final open = session.isOpen;
    final presentCount = _present.length;
    final absentCount = _absent.length;
    final filtered = _filtered;

    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: _boot,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.all(16.w),
              children: [
                RosterSummaryCard(
                  session: session,
                  presentCount: presentCount,
                  absentCount: absentCount,
                ),
                SizedBox(height: 10.h),
                RosterFilterBar(
                  onQuery: (v) => setState(() => _query = v),
                  filter: _filter,
                  onFilter: (i) => setState(() => _filter = i),
                  presentCount: presentCount,
                  absentCount: absentCount,
                  live: open,
                ),
                SizedBox(height: 10.h),
                if (filtered.isEmpty)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 26.h),
                    child: Column(
                      children: [
                        Icon(
                          Icons.person_search_outlined,
                          size: 36.sp,
                          color: AppColors.outlineVariant,
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          'waitingForStudents'.tr(),
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  for (final r in filtered) ...[
                    RosterRowCard(row: r),
                    SizedBox(height: 8.h),
                  ],
              ],
            ),
          ),
        ),
        _bottomBar(open, presentCount + absentCount),
      ],
    );
  }

  Widget _bottomBar(bool open, int total) {
    final canClose = _isToday && open;
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 18.h),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(
            color: AppColors.textSecondary.withValues(alpha: 0.15),
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Material(
              color: AppColors.surfaceHigh,
              borderRadius: BorderRadius.circular(12.r),
              child: InkWell(
                onTap: total == 0 ? null : _exportCsv,
                borderRadius: BorderRadius.circular(12.r),
                child: SizedBox(
                  height: 52.h,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.file_download_outlined,
                        size: 18.sp,
                        color: AppColors.primary,
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        'downloadFile'.tr(),
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (canClose) ...[
            SizedBox(width: 10.w),
            Expanded(
              flex: 2,
              child: SizedBox(
                height: 52.h,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.barRed,
                  ),
                  onPressed: _closing ? null : _close,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.lock_outline, size: 18.sp),
                      SizedBox(width: 6.w),
                      Text('closeFinalize'.tr()),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Shape-accurate placeholder while the roster loads.
class _RosterSkeleton extends StatelessWidget {
  const _RosterSkeleton();

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(16.w),
        children: [
          CardBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Some session title', style: TextStyle(fontSize: 19.sp)),
                SizedBox(height: 6.h),
                Text('Hall B-204 · 09:00 - 10:30'),
                SizedBox(height: 6.h),
                Text('Monday, 18 Oct 2026'),
              ],
            ),
          ),
          SizedBox(height: 10.h),
          for (var i = 0; i < 5; i++) ...[
            CardBox(
              child: Row(
                children: [
                  InitialsAvatar('Student Name', size: 46),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Student Name', style: TextStyle(fontSize: 15.sp)),
                        Text('STU-00000'),
                      ],
                    ),
                  ),
                  Pill('verified', PillKind.success),
                ],
              ),
            ),
            SizedBox(height: 8.h),
          ],
        ],
      ),
    );
  }
}
