import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/date_format.dart';
import '../../../../shared/widgets/ui_kit.dart';
import '../../../sessions/models.dart';

/// Six-week attendance trend, computed from the student's own day rows.
class WeeklyTrendCard extends StatelessWidget {
  const WeeklyTrendCard({super.key, required this.days});

  final List<MyDay> days;

  @override
  Widget build(BuildContext context) {
    final weeks = _weeks();
    final withSessions = weeks.where((w) => w.total > 0).toList();
    final avg = withSessions.isEmpty
        ? 0
        : withSessions.fold<double>(0, (a, w) => a + w.value) /
              withSessions.length;

    return CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'weeklyTrend'.tr(),
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'last6weeks'.tr(),
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                decoration: BoxDecoration(
                  color: AppColors.surfaceHigh,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 7.w,
                      height: 7.w,
                      decoration: const BoxDecoration(
                        color: AppColors.secondary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      '${'avg'.tr()} ${(avg * 100).round()}%',
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final w in weeks)
                _bar(
                  w.total == 0 ? '—' : '${(w.value * 100).round()}%',
                  w.value,
                  w.label,
                  w.value >= 0.85
                      ? AppColors.primary
                      : w.value >= 0.5
                      ? AppColors.warning
                      : AppColors.barRed,
                ),
            ],
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              'target85'.tr(),
              style: TextStyle(
                fontSize: 10.sp,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// The last 6 calendar weeks (oldest → newest) with the student's ratio.
  List<({String label, double value, int total, int present})> _weeks() {
    final now = DateTime.now();
    final thisMonday = startOfDay(now).subtract(Duration(days: now.weekday - 1));
    final out = <({String label, double value, int total, int present})>[];
    for (var i = 5; i >= 0; i--) {
      final start = thisMonday.subtract(Duration(days: 7 * i));
      final end = start.add(const Duration(days: 7));
      var total = 0;
      var present = 0;
      for (final d in days) {
        final sd = d.sessionDate;
        if (sd == null) continue;
        if (!sd.isBefore(start) && sd.isBefore(end)) {
          total++;
          if (d.attended) present++;
        }
      }
      out.add((
        label: 'W${6 - i}',
        value: total == 0 ? 0 : present / total,
        total: total,
        present: present,
      ));
    }
    return out;
  }

  Widget _bar(String pct, double v, String w, Color c) {
    return Column(
      children: [
        Text(
          pct,
          style: TextStyle(
            fontSize: 10.sp,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
        SizedBox(height: 4.h),
        Container(
          width: 26.w,
          height: (110 * v).h,
          decoration: BoxDecoration(
            color: c,
            borderRadius: BorderRadius.circular(8.r),
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          w,
          style: TextStyle(fontSize: 10.sp, color: AppColors.onSurfaceVariant),
        ),
      ],
    );
  }
}
