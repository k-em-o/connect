import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../../../core/language/app_language.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/ui_kit.dart';
import '../../sessions/models.dart';
import '../../sessions/sessions_repository.dart';
import '../widgets/attendance_day_card.dart';
import 'widgets/stats_summary_card.dart';
import 'widgets/weekly_trend_card.dart';

/// Student "My Stats": real attendance figures taken from `get_my_summary`
/// and `get_my_attendance` over the current term window (180 days).
class AttendanceStatsScreen extends StatefulWidget {
  const AttendanceStatsScreen({super.key});

  @override
  State<AttendanceStatsScreen> createState() => _AttendanceStatsScreenState();
}

class _AttendanceStatsScreenState extends State<AttendanceStatsScreen> {
  static const _termDays = 180;

  /// Shape-accurate stand-in for the loading skeleton.
  static const _stub = MySummary(present: 34, total: 40, percentage: 85);

  List<MyDay> _days = const [];
  MySummary _summary = const MySummary(present: 0, total: 0, percentage: 0);
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  DateTime get _from =>
      DateTime.now().subtract(const Duration(days: _termDays));

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final now = DateTime.now();
      final days = await SessionsRepository.myAttendance(_from, now);
      final summary = await SessionsRepository.mySummary(_from, now);
      if (!mounted) return;
      setState(() {
        _days = days;
        _summary = summary;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Follows the app language (see [AppLocale.watch]).
    AppLanguage.watch(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: DarkTopBar(title: 'myStats'.tr(), subtitle: 'studentAccess'.tr()),
      body: _body(),
    );
  }

  Widget _body() {
    if (_failed) {
      return EmptyState(
        icon: Icons.cloud_off_outlined,
        title: 'loadFailed'.tr(),
        danger: true,
        action: FilledButton(onPressed: _load, child: Text('scanAgain'.tr())),
      );
    }

    final loading = _loading;
    final summary = loading ? _stub : _summary;
    final days = loading ? _stubDays() : _days;
    final pct = summary.percentage;

    return RefreshIndicator(
      onRefresh: _load,
      child: Skeletonizer(
        enabled: loading,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.all(16.w),
          children: [
            StatsSummaryCard(pct: pct, summary: summary),
            SizedBox(height: 10.h),
            WeeklyTrendCard(days: days),
            SizedBox(height: 12.h),
            Row(
              children: [
                Text(
                  'recentSessions'.tr(),
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                Text(
                  '${summary.total}',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.secondary,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            if (days.isEmpty)
              EmptyState(
                icon: Icons.event_note_outlined,
                title: 'noSessionsYet'.tr(),
              )
            else
              for (final d in days.take(8)) ...[
                AttendanceDayCard(day: d, compact: true),
                SizedBox(height: 8.h),
              ],
          ],
        ),
      ),
    );
  }

  /// Fake rows so the skeleton keeps the real list silhouette.
  List<MyDay> _stubDays() => List.generate(
    3,
    (i) => MyDay(
      sessionDate: DateTime.now().subtract(Duration(days: i * 2)),
      attended: true,
      method: 'qr',
      scannedAt: DateTime.now(),
    ),
  );
}
