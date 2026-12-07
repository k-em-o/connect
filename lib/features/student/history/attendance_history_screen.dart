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
import 'widgets/history_summary_card.dart';
import 'widgets/month_calendar_card.dart';

/// Student history: the month grid and the day-by-day list, both real
/// (`get_my_attendance` + `get_my_summary`). Week/Month toggle switches window.
class AttendanceHistoryScreen extends StatefulWidget {
  const AttendanceHistoryScreen({super.key});

  @override
  State<AttendanceHistoryScreen> createState() =>
      _AttendanceHistoryScreenState();
}

class _AttendanceHistoryScreenState extends State<AttendanceHistoryScreen> {
  static const _stub = MySummary(present: 18, total: 20, percentage: 90);

  bool month = true;

  List<MyDay> _days = const [];
  MySummary _summary = const MySummary(present: 0, total: 0, percentage: 0);
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  ({DateTime from, DateTime to}) get _range {
    final now = DateTime.now();
    if (month) {
      return (
        from: DateTime(now.year, now.month, 1),
        to: DateTime(now.year, now.month + 1, 0),
      );
    }
    return (from: now.subtract(const Duration(days: 6)), to: now);
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final r = _range;
    try {
      final days = await SessionsRepository.myAttendance(r.from, r.to);
      final summary = await SessionsRepository.mySummary(r.from, r.to);
      if (!mounted) return;
      setState(() {
        _days = days;
        _summary = summary;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  void _toggle(bool isMonth) {
    if (month == isMonth) return;
    setState(() => month = isMonth);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    // Follows the app language (see [AppLocale.watch]).
    AppLanguage.watch(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: DarkTopBar(
        title: 'historyTitle'.tr(),
        subtitle: 'studentAccess'.tr(),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: Skeletonizer(
          enabled: _loading,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(16.w),
            children: [
              _segmented(),
              if (month) ...[
                SizedBox(height: 10.h),
                MonthCalendarCard(
                  days: _days,
                  summary: _loading ? _stub : _summary,
                ),
              ],
              SizedBox(height: 10.h),
              HistorySummaryCard(
                summary: _loading ? _stub : _summary,
                month: month,
              ),
              SizedBox(height: 12.h),
              _recordsHeader(),
              SizedBox(height: 8.h),
              ..._records(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _segmented() {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          _seg('weekSeg'.tr(), false),
          _seg('▦ ${'monthSeg'.tr()}', true),
        ],
      ),
    );
  }

  Widget _seg(String t, bool isMonth) {
    final active = month == isMonth;
    return Expanded(
      child: GestureDetector(
        onTap: () => _toggle(isMonth),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 10.h),
          decoration: BoxDecoration(
            color: active ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          alignment: Alignment.center,
          child: Text(
            t,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w700,
              color: active
                  ? AppColors.primaryDark
                  : AppColors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }

  Widget _recordsHeader() {
    return Row(
      children: [
        Text(
          'recordsTitle'.tr(),
          style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w800),
        ),
        const Spacer(),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
          decoration: BoxDecoration(
            color: AppColors.surfaceHigh,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            children: [
              Container(
                width: 6.w,
                height: 6.w,
                decoration: const BoxDecoration(
                  color: AppColors.secondary,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width: 4.w),
              Text(
                '${_days.length}',
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.secondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _records() {
    if (!_loading && _days.isEmpty) {
      return [
        EmptyState(icon: Icons.event_note_outlined, title: 'noCheckins'.tr()),
      ];
    }
    final rows = _loading
        ? List<MyDay>.generate(
            4,
            (i) => MyDay(
              sessionDate: DateTime.now().subtract(Duration(days: i)),
              attended: true,
              method: 'qr',
              scannedAt: DateTime.now(),
            ),
          )
        : _days;
    return [
      for (final d in rows) ...[
        AttendanceDayCard(day: d),
        SizedBox(height: 8.h),
      ],
    ];
  }
}
