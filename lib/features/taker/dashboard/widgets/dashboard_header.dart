import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/date_format.dart';
import '../../../../shared/widgets/ui_kit.dart';
import '../../../sessions/models.dart';

/// Greeting + real date + the live/sync indicator.
class DashboardHeader extends StatelessWidget {
  const DashboardHeader({super.key, required this.name, required this.stats});

  final String name;
  final TodayStats? stats;

  @override
  Widget build(BuildContext context) {
    final sessionTitle = (stats?.title ?? '').trim();
    return CardBox(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today,
                      size: 14.sp,
                      color: AppColors.secondary,
                    ),
                    SizedBox(width: 4.w),
                    Flexible(
                      child: Text(
                        formatDateLine(DateTime.now()).toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: AppColors.secondary,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4.h),
                Text(
                  'welcomeBack'.tr(namedArgs: {'name': name}),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 6.h),
                Row(
                  children: [
                    if (sessionTitle.isNotEmpty) ...[
                      Flexible(
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 3.h,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainer,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            sessionTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),
                    ],
                    const _SyncDot(),
                  ],
                ),
              ],
            ),
          ),
          InitialsAvatar(name, size: 48, dot: AppColors.tertiaryFixedDim),
        ],
      ),
    );
  }
}

class _SyncDot extends StatelessWidget {
  const _SyncDot();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6.w,
          height: 6.w,
          decoration: const BoxDecoration(
            color: AppColors.onTertiaryContainer,
            shape: BoxShape.circle,
          ),
        ),
        SizedBox(width: 4.w),
        Text(
          'syncOnline'.tr(),
          style: TextStyle(
            fontSize: 11.sp,
            color: AppColors.successText,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

/// Three real counters: roster size, attendance rate, absences.
class DashboardStatsRow extends StatelessWidget {
  const DashboardStatsRow({super.key, required this.stats, required this.loading});

  final TodayStats? stats;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final total = stats?.totalStudents ?? 0;
    final present = stats?.present ?? 0;
    final absent = stats?.absent ?? 0;
    final pct = total == 0 ? 0 : (present * 100 / total).round();

    return Skeletonizer(
      enabled: loading,
      child: Row(
        children: [
          Expanded(
            child: StatTile(
              icon: Icons.groups_outlined,
              corner: '$total',
              value: '$total',
              label: 'totalStudents'.tr(),
              color: AppColors.secondary,
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: StatTile(
              icon: Icons.verified_outlined,
              corner: '$pct%',
              value: '$present',
              label: 'presentToday'.tr(),
              color: AppColors.successText,
              badge: true,
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: StatTile(
              icon: Icons.person_off_outlined,
              corner: 'absent'.tr(),
              value: '$absent',
              label: 'absenceRate'.tr(),
              color: AppColors.barRed,
            ),
          ),
        ],
      ),
    );
  }
}

/// Small "icon + corner label + big value + caption" tile.
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
    this.corner,
    this.badge = false,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;
  final String? corner;
  final bool badge;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, size: 18.sp, color: color),
              if (corner != null)
                Flexible(
                  child: badge
                      ? Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 6.w,
                            vertical: 2.h,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.success.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            corner!,
                            style: TextStyle(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w700,
                              color: color,
                            ),
                          ),
                        )
                      : Text(
                          corner!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.sp,
                            color: AppColors.textSecondary,
                          ),
                        ),
                ),
            ],
          ),
          SizedBox(height: 6.h),
          Text(
            value,
            style: TextStyle(
              fontSize: 22.sp,
              fontWeight: FontWeight.w800,
              color: badge ? color : AppColors.onSurface,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 10.sp, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
