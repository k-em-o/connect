import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/date_format.dart';
import '../../../../shared/widgets/ui_kit.dart';
import '../../../sessions/models.dart';

/// Tells the student whether a session is open *before* they scan, so the page
/// is useful even when the instructor has not started yet.
class ScanSessionCard extends StatelessWidget {
  const ScanSessionCard({
    super.key,
    required this.session,
    required this.loading,
    required this.checkedInToday,
  });

  final AttendanceSession? session;
  final bool loading;
  final bool checkedInToday;

  @override
  Widget build(BuildContext context) {
    final s = session;
    return Skeletonizer(
      enabled: loading,
      child: Container(
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: AppColors.surfaceLowest,
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(
            color: AppColors.outlineVariant.withValues(alpha: 0.45),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _badge(s?.isOpen ?? false),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          s?.title?.trim().isNotEmpty == true
                              ? s!.title!
                              : 'todaysSession'.tr(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15.5.sp,
                            fontWeight: FontWeight.w800,
                            color: AppColors.onSurface,
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      _statusPill(s),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    _subtitle(s),
                    style: TextStyle(
                      fontSize: 12.5.sp,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  if (s != null && !loading) ...[
                    SizedBox(height: 8.h),
                    Row(
                      children: [
                        Icon(
                          checkedInToday
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                          size: 15.sp,
                          color: checkedInToday
                              ? AppColors.successText
                              : AppColors.onSurfaceVariant,
                        ),
                        SizedBox(width: 5.w),
                        Text(
                          checkedInToday
                              ? 'presentToday'.tr()
                              : 'notCheckedIn'.tr(),
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: checkedInToday
                                ? AppColors.successText
                                : AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _badge(bool open) => Container(
    width: 42.w,
    height: 42.w,
    decoration: BoxDecoration(
      color: (open ? AppColors.successText : AppColors.secondary).withValues(
        alpha: 0.12,
      ),
      borderRadius: BorderRadius.circular(12.r),
    ),
    child: Icon(
      open ? Icons.sensors : Icons.event_busy_outlined,
      size: 21.sp,
      color: open ? AppColors.successText : AppColors.secondary,
    ),
  );

  Widget _statusPill(AttendanceSession? s) {
    if (s == null) return Pill('noOpenSession'.tr(), PillKind.neutral);
    return s.isOpen
        ? Pill('openLive'.tr(), PillKind.success)
        : Pill('closed'.tr(), PillKind.neutral);
  }

  String _subtitle(AttendanceSession? s) {
    if (s == null) return 'noOpenSessionSub'.tr();
    final time = formatTimeRange(s.startTime, s.endTime);
    final taker = s.takerName?.trim();
    if (time.isEmpty) {
      if (taker == null || taker.isEmpty) return formatDateLine(s.sessionDate);
      return 'byTaker'.tr(namedArgs: {'name': taker});
    }
    if (taker == null || taker.isEmpty) return time;
    return '$time • $taker';
  }
}
