import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/date_format.dart';
import '../../../../shared/widgets/ui_kit.dart';
import '../../../sessions/models.dart';

/// Session identity + present/absent counters for the roster page.
class RosterSummaryCard extends StatelessWidget {
  const RosterSummaryCard({
    super.key,
    required this.session,
    required this.presentCount,
    required this.absentCount,
  });

  final AttendanceSession session;
  final int presentCount;
  final int absentCount;

  @override
  Widget build(BuildContext context) {
    final open = session.isOpen;
    final title = (session.title ?? '').trim();
    final details = (session.details ?? '').trim();
    final taker = (session.takerName ?? '').trim();

    return CardBox(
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
              Text(
                (open ? 'todaysSession' : 'recordsTitle').tr().toUpperCase(),
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.0,
                  color: AppColors.secondary,
                ),
              ),
              const Spacer(),
              Pill(
                open ? '● ${'live'.tr()}' : 'closed'.tr(),
                open ? PillKind.live : PillKind.neutral,
              ),
            ],
          ),
          SizedBox(height: 6.h),
          Row(
            children: [
              Expanded(
                child: Text(
                  title.isEmpty ? formatDateLine(session.sessionDate) : title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 19.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (formatTimeRange(
                session.startTime,
                session.endTime,
              ).isNotEmpty)
                Text(
                  formatTimeRange(session.startTime, session.endTime),
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
            ],
          ),
          if (details.isNotEmpty) ...[
            SizedBox(height: 2.h),
            Text(
              details,
              style: TextStyle(
                fontSize: 12.sp,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
          if (title.isNotEmpty) ...[
            SizedBox(height: 2.h),
            Text(
              formatDateLine(session.sessionDate),
              style: TextStyle(
                fontSize: 12.sp,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
          if (taker.isNotEmpty) ...[
            SizedBox(height: 2.h),
            Row(
              children: [
                Icon(
                  Icons.person_outline,
                  size: 14.sp,
                  color: AppColors.secondary,
                ),
                SizedBox(width: 4.w),
                Text(
                  'byTaker'.tr(namedArgs: {'name': taker}),
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
          SizedBox(height: 8.h),
          Row(
            children: [
              _dot(AppColors.success),
              SizedBox(width: 4.w),
              Text(
                '$presentCount',
                style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800),
              ),
              Text(
                '  ${'present'.tr()}',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              SizedBox(width: 14.w),
              _dot(AppColors.barRed),
              SizedBox(width: 4.w),
              Text(
                '$absentCount',
                style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800),
              ),
              Text(
                '  ${'absent'.tr()}',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _dot(Color c) => Container(
    width: 8.w,
    height: 8.w,
    decoration: BoxDecoration(color: c, shape: BoxShape.circle),
  );
}

/// Search field + present/absent filter chips.
class RosterFilterBar extends StatelessWidget {
  const RosterFilterBar({
    super.key,
    required this.onQuery,
    required this.filter,
    required this.onFilter,
    required this.presentCount,
    required this.absentCount,
    required this.live,
  });

  final ValueChanged<String> onQuery;
  final int filter;
  final ValueChanged<int> onFilter;
  final int presentCount;
  final int absentCount;
  final bool live;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: TextField(
            onChanged: onQuery,
            decoration: InputDecoration(
              border: InputBorder.none,
              prefixIcon: const Icon(
                Icons.search,
                color: AppColors.textSecondary,
              ),
              hintText: 'searchHint'.tr(),
              hintStyle: TextStyle(
                fontSize: 13.sp,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ),
        SizedBox(height: 10.h),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _chip('allFilter'.tr(), 0, presentCount + absentCount),
              SizedBox(width: 8.w),
              _chip('present'.tr(), 1, presentCount),
              SizedBox(width: 8.w),
              _chip('absent'.tr(), 2, absentCount),
              SizedBox(width: 8.w),
              if (live) ...[
                Container(
                  width: 8.w,
                  height: 8.w,
                  decoration: const BoxDecoration(
                    color: AppColors.onTertiaryContainer,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 4.w),
                Text(
                  'liveStream'.tr(),
                  style: TextStyle(
                    fontSize: 11.sp,
                    letterSpacing: 1.0,
                    color: AppColors.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _chip(String label, int index, int count) {
    final active = filter == index;
    return GestureDetector(
      onTap: () => onFilter(index),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: active ? AppColors.primary : AppColors.surfaceHigh,
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Row(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w700,
                color: active ? Colors.white : AppColors.onSurface,
              ),
            ),
            SizedBox(width: 6.w),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.h),
              decoration: BoxDecoration(
                color: active ? AppColors.accent : Colors.white,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryDark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
