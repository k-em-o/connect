import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/date_format.dart';
import '../../../../shared/widgets/ui_kit.dart';
import '../../../sessions/models.dart';

/// Headline numbers for the selected range: attendance rate, sessions held,
/// total check-ins and how many students are at risk (<85%).
class ReportSummaryCard extends StatelessWidget {
  const ReportSummaryCard({
    super.key,
    required this.rate,
    required this.sessionsHeld,
    required this.checkIns,
    required this.studentCount,
    required this.atRisk,
    required this.rangeLabel,
    required this.loading,
  });

  final double rate;
  final int sessionsHeld;
  final int checkIns;
  final int studentCount;
  final int atRisk;
  final String rangeLabel;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final pct = (rate * 100);
    final warning = pct < 85;
    return Skeletonizer(
      enabled: loading,
      child: CardBox(
        color: AppColors.primary,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.insights_outlined,
                  size: 16.sp,
                  color: AppColors.onPrimaryContainer,
                ),
                SizedBox(width: 6.w),
                Expanded(
                  child: Text(
                    rangeLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.sp,
                      letterSpacing: 1.0,
                      color: AppColors.onPrimaryContainer,
                    ),
                  ),
                ),
                Pill(
                  warning ? 'atRiskC'.tr() : 'onTrack'.tr(),
                  warning ? PillKind.warning : PillKind.success,
                ),
              ],
            ),
            SizedBox(height: 10.h),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${pct.toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: 34.sp,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1,
                  ),
                ),
                SizedBox(width: 8.w),
                Padding(
                  padding: EdgeInsets.only(bottom: 4.h),
                  child: Text(
                    'attendanceRate'.tr(),
                    style: TextStyle(
                      fontSize: 11.sp,
                      letterSpacing: 0.8,
                      color: AppColors.onPrimaryContainer,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            ThinProgress(rate.clamp(0.0, 1.0), height: 8),
            SizedBox(height: 12.h),
            Row(
              children: [
                _mini('sessionsHeld'.tr(), '$sessionsHeld'),
                SizedBox(width: 10.w),
                _mini('checkedInLbl'.tr(), '$checkIns'),
                SizedBox(width: 10.w),
                _mini('enrolled'.tr(), '$studentCount'),
                SizedBox(width: 10.w),
                _mini('atRiskStanding'.tr(), '$atRisk', warn: atRisk > 0),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _mini(String label, String value, {bool warn = false}) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 7.h),
        decoration: BoxDecoration(
          // Translucent white on the purple card (was a near-black overlay).
          color: Colors.white.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(9.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.w800,
                color: warn ? AppColors.warning : Colors.white,
              ),
            ),
            Text(
              label,
              maxLines: 2,
              style: TextStyle(
                fontSize: 9.5.sp,
                height: 1.2,
                color: AppColors.onPrimaryContainer,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One row per session with its real check-in count.
class ReportSessionsList extends StatelessWidget {
  const ReportSessionsList({
    super.key,
    required this.rows,
    required this.rosterSize,
    required this.loading,
  });

  final List<SessionSummary> rows;
  final int rosterSize;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'recentSessions'.tr(),
            style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w800),
          ),
          SizedBox(height: 8.h),
          if (rows.isEmpty)
            Text(
              'noSessionsYet'.tr(),
              style: TextStyle(
                fontSize: 13.sp,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          Skeletonizer(
            enabled: loading,
            child: Column(
              children: [
                for (final r in rows) ...[
                  _SessionRow(summary: r, rosterSize: rosterSize),
                  if (r != rows.last) SizedBox(height: 8.h),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SessionRow extends StatelessWidget {
  const _SessionRow({required this.summary, required this.rosterSize});

  final SessionSummary summary;
  final int rosterSize;

  @override
  Widget build(BuildContext context) {
    final s = summary.session;
    final title = summary.title.isEmpty ? 'todaysSession'.tr() : summary.title;
    final pct = rosterSize == 0
        ? 0.0
        : (summary.present / rosterSize).clamp(0.0, 1.0);
    return Container(
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: AppColors.surfaceLow,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${formatDateLine(s.sessionDate)}'
                      '${formatTimeRange(s.startTime, s.endTime).isEmpty ? '' : ' • ${formatTimeRange(s.startTime, s.endTime)}'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5.sp,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${summary.present}${rosterSize == 0 ? '' : ' / $rosterSize'}',
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColors.secondary,
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          ThinProgress(pct, height: 6),
        ],
      ),
    );
  }
}

/// Per-student attendance from `get_attendance_report`.
class StudentPerformanceList extends StatelessWidget {
  const StudentPerformanceList({
    super.key,
    required this.rows,
    required this.loading,
  });

  final List<ReportRow> rows;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.leaderboard_outlined, size: 19.sp, color: AppColors.primary),
              SizedBox(width: 6.w),
              Text(
                'perfRoster'.tr(),
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          if (rows.isEmpty)
            Text(
              'noAccountsFound'.tr(),
              style: TextStyle(
                fontSize: 13.sp,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          Skeletonizer(
            enabled: loading,
            child: Column(
              children: [
                for (final r in rows) ...[
                  _StudentRow(row: r),
                  if (r != rows.last) SizedBox(height: 8.h),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StudentRow extends StatelessWidget {
  const _StudentRow({required this.row});
  final ReportRow row;

  @override
  Widget build(BuildContext context) {
    final pct = row.percentage / 100;
    final atRisk = row.percentage < 85;
    return Container(
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: AppColors.surfaceLow,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          InitialsAvatar(
            row.fullName,
            size: 42,
            dot: atRisk ? AppColors.barRed : AppColors.success,
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  row.fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 3.h),
                ThinProgress(pct.clamp(0.0, 1.0), height: 5),
              ],
            ),
          ),
          SizedBox(width: 10.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${row.percentage.toStringAsFixed(0)}%',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w800,
                  color: atRisk ? AppColors.dangerText : AppColors.successText,
                ),
              ),
              Text(
                '${row.presentCount} / ${row.totalSessions}',
                style: TextStyle(
                  fontSize: 10.5.sp,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
