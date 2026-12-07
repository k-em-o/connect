import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/date_format.dart';
import '../../../sessions/models.dart';

/// The purple "session setup" card: today's real status + the single primary
/// action (start / show QR / reopen).
class SessionHeroCard extends StatelessWidget {
  const SessionHeroCard({
    super.key,
    required this.stats,
    required this.loading,
    required this.onPrimary,
  });

  final TodayStats? stats;
  final bool loading;
  final VoidCallback onPrimary;

  @override
  Widget build(BuildContext context) {
    final open = stats?.isOpen ?? false;
    final hasSession = stats?.sessionId != null;

    final (label, icon) = !hasSession
        ? ('startSession'.tr(), Icons.play_circle_outline)
        : open
        ? ('enterScanner'.tr(), Icons.qr_code_2)
        : ('startAnotherSession'.tr(), Icons.add_circle_outline);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36.w,
                height: 36.w,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Icon(
                  Icons.sensors,
                  color: Colors.white,
                  size: 20.sp,
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'sessionSetup'.tr(),
                      style: TextStyle(
                        fontSize: 10.sp,
                        letterSpacing: 1.0,
                        color: AppColors.onPrimaryContainer,
                      ),
                    ),
                    Text(
                      'instantPortal'.tr(),
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
              if (open)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.tertiaryFixed,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'nfcQrReady'.tr(),
                    style: TextStyle(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 12.h),
          Skeletonizer(
            enabled: loading,
            child: Container(
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                // A translucent panel on the purple card — it used to be a
                // near-black overlay, which read as a black box while loading.
                color: Colors.white.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Row(
                children: [
                  Icon(
                    open ? Icons.sensors : Icons.calendar_today,
                    color: AppColors.inversePrimary,
                    size: 22.sp,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'todaysSession'.tr(),
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: AppColors.onPrimaryContainer,
                          ),
                        ),
                        Text(
                          _statusLine(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 12.h),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primary,
              ),
              onPressed: loading ? null : onPrimary,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon),
                  SizedBox(width: 6.w),
                  Flexible(child: Text(label)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _statusLine() {
    final s = stats;
    if (s == null || s.sessionId == null) return 'noOpenSession'.tr();
    final range = formatTimeRange(s.startTime, s.endTime);
    final status = s.isOpen ? 'live'.tr() : 'closed'.tr();
    return range.isEmpty ? status : '$status • $range';
  }
}
