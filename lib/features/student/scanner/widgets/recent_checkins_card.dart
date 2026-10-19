import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/date_format.dart';
import '../../../../shared/widgets/ui_kit.dart';
import '../../../sessions/models.dart';

/// The student's last few verified check-ins (30-day window).
class RecentCheckinsCard extends StatelessWidget {
  const RecentCheckinsCard({
    super.key,
    required this.rows,
    required this.loading,
  });

  final List<MyDay> rows;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(14.w, 13.h, 14.w, 14.h),
      decoration: BoxDecoration(
        color: AppColors.surfaceLowest,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: AppColors.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.history, size: 18.sp, color: AppColors.primary),
              SizedBox(width: 7.w),
              Text(
                'lastScanned'.tr(),
                style: TextStyle(fontSize: 14.5.sp, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Skeletonizer(
            enabled: loading,
            child: rows.isEmpty
                ? Text(
                    'noCheckins'.tr(),
                    style: TextStyle(
                      fontSize: 12.5.sp,
                      color: AppColors.onSurfaceVariant,
                    ),
                  )
                : Column(
                    children: [
                      for (final r in rows) ...[
                        _RecentRow(day: r),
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

class _RecentRow extends StatelessWidget {
  const _RecentRow({required this.day});
  final MyDay day;

  @override
  Widget build(BuildContext context) {
    final isQr = day.method != 'nfc';
    return Container(
      padding: EdgeInsets.all(9.w),
      decoration: BoxDecoration(
        color: AppColors.surfaceLow,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          Container(
            width: 38.w,
            height: 38.w,
            decoration: BoxDecoration(
              color: AppColors.secondary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(
              isQr ? Icons.qr_code_2 : Icons.nfc,
              size: 19.sp,
              color: AppColors.primary,
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  formatDateLine(day.sessionDate),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${'verified'.tr()} • ${formatTimeLine(day.scannedAt)}',
                  style: TextStyle(
                    fontSize: 11.5.sp,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Pill(
            isQr ? 'qrCode'.tr() : 'nfcTap'.tr(),
            isQr ? PillKind.info : PillKind.success,
          ),
        ],
      ),
    );
  }
}
