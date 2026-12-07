import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/date_format.dart';
import '../../../../shared/widgets/ui_kit.dart';
import '../../../sessions/models.dart';

/// Month grid with one dot per session day (green = attended, red = missed),
/// plus the legend and the monthly attendance figure.
class MonthCalendarCard extends StatelessWidget {
  const MonthCalendarCard({
    super.key,
    required this.days,
    required this.summary,
  });

  final List<MyDay> days;
  final MySummary summary;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final first = DateTime(now.year, now.month, 1);
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final leading = first.weekday - 1; // Monday-first grid
    final totalCells = (((leading + daysInMonth) + 6) ~/ 7) * 7;

    final byDay = <int, MyDay>{};
    for (final d in days) {
      final sd = d.sessionDate;
      if (sd != null && sd.year == now.year && sd.month == now.month) {
        // A day can hold several sessions: the day counts as attended when at
        // least one of them was.
        final prev = byDay[sd.day];
        if (prev == null || (!prev.attended && d.attended)) {
          byDay[sd.day] = d;
        }
      }
    }
    final absent = (summary.total - summary.present).clamp(0, 1 << 30);

    return CardBox(
      child: Column(
        children: [
          Row(
            children: [
              Flexible(
                child: Text(
                  formatMonthTitle(now),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 19.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: AppColors.surfaceHigh,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'semester1'.tr(),
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: AppColors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '${summary.percentage.toStringAsFixed(0)}%',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (final d in const ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
                SizedBox(
                  width: 36.w,
                  child: Text(
                    d,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 4.h),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
            ),
            itemCount: totalCells,
            itemBuilder: (c, i) {
              final dayNum = i - leading + 1;
              final valid = dayNum >= 1 && dayNum <= daysInMonth;
              final data = valid ? byDay[dayNum] : null;
              return _DayCell(
                day: dayNum,
                valid: valid,
                selected: valid && dayNum == now.day,
                attended: data?.attended == true,
                absent: data != null && !data.attended,
              );
            },
          ),
          SizedBox(height: 8.h),
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Flexible(
                  child: _Legend(
                    AppColors.onTertiaryContainer,
                    '${'attendedCount'.tr()} (${summary.present})',
                  ),
                ),
                Flexible(
                  child: _Legend(
                    AppColors.barRed,
                    '${'absentCount'.tr()} ($absent)',
                  ),
                ),
                Flexible(child: _Legend(AppColors.outlineVariant, 'noClass'.tr())),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.valid,
    required this.selected,
    required this.attended,
    required this.absent,
  });

  final int day;
  final bool valid;
  final bool selected;
  final bool attended;
  final bool absent;

  @override
  Widget build(BuildContext context) {
    final dotColor = attended
        ? AppColors.onTertiaryContainer
        : absent
        ? AppColors.barRed
        : AppColors.outlineVariant.withValues(alpha: 0.5);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 32.w,
          height: 32.w,
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primaryDark
                : absent
                ? AppColors.danger.withValues(alpha: 0.15)
                : Colors.transparent,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            valid ? '$day' : '',
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: selected
                  ? Colors.white
                  : !valid
                  ? AppColors.outlineVariant
                  : absent
                  ? AppColors.barRed
                  : AppColors.onSurface,
            ),
          ),
        ),
        Container(
          width: 5.w,
          height: 5.w,
          decoration: BoxDecoration(
            color: valid ? dotColor : Colors.transparent,
            shape: BoxShape.circle,
          ),
        ),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend(this.color, this.label);

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10.w,
          height: 10.w,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        SizedBox(width: 5.w),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
