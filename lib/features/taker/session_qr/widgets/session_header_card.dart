import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/date_format.dart';
import '../../../../shared/widgets/ui_kit.dart';
import '../../../sessions/models.dart';

/// Session identity + live counters (status, time window, date, present/total).
class SessionHeaderCard extends StatelessWidget {
  const SessionHeaderCard({
    super.key,
    required this.stats,
    required this.presentCount,
  });

  final TodayStats stats;
  final int presentCount;

  @override
  Widget build(BuildContext context) {
    final total = stats.totalStudents;
    final title = (stats.title ?? '').trim();
    final details = (stats.details ?? '').trim();
    final taker = (stats.takerName ?? '').trim();

    return CardBox(
      color: AppColors.surfaceHigh,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  children: [
                    const _LiveDot(),
                    SizedBox(width: 6.w),
                    Text(
                      'sessionActive'.tr(),
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Icon(
                Icons.schedule,
                size: 16.sp,
                color: AppColors.onSurfaceVariant,
              ),
              SizedBox(width: 4.w),
              Text(
                formatTimeRange(stats.startTime, stats.endTime),
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            title.isEmpty ? 'todaysSession'.tr() : title,
            style: TextStyle(fontSize: 19.sp, fontWeight: FontWeight.w800),
          ),
          if (details.isNotEmpty) ...[
            SizedBox(height: 4.h),
            _IconLine(icon: Icons.notes_outlined, text: details),
          ],
          SizedBox(height: 4.h),
          Row(
            children: [
              _IconLine(
                icon: Icons.calendar_today,
                text: formatDateLine(stats.sessionDate ?? DateTime.now()),
              ),
              SizedBox(width: 10.w),
              _IconLine(
                icon: Icons.groups_outlined,
                text: '$presentCount ${'present'.tr()}',
              ),
              const Spacer(),
              if (total > 0)
                Text(
                  '$presentCount / $total',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.secondary,
                  ),
                ),
            ],
          ),
          if (taker.isNotEmpty) ...[
            SizedBox(height: 6.h),
            _IconLine(
              icon: Icons.person_outline,
              text: 'byTaker'.tr(namedArgs: {'name': taker}),
            ),
          ],
        ],
      ),
    );
  }
}

class _IconLine extends StatelessWidget {
  const _IconLine({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15.sp, color: AppColors.secondary),
        SizedBox(width: 4.w),
        Text(
          text,
          style: TextStyle(
            fontSize: 13.sp,
            color: AppColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _LiveDot extends StatefulWidget {
  const _LiveDot();

  @override
  State<_LiveDot> createState() => _LiveDotState();
}

class _LiveDotState extends State<_LiveDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.45, end: 1).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
      ),
      child: SizedBox(
        width: 10.w,
        height: 10.w,
        child: const DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.onTertiaryContainer,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}
