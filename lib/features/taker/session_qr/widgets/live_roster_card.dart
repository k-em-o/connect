import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/date_format.dart';
import '../../../../shared/widgets/ui_kit.dart';
import '../../../sessions/models.dart';

/// Live roster of the students who already checked in today.
class LiveRosterCard extends StatelessWidget {
  const LiveRosterCard({
    super.key,
    required this.entries,
    required this.presentCount,
  });

  final List<AttendanceEntry> entries;
  final int presentCount;

  @override
  Widget build(BuildContext context) {
    return CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.groups_outlined,
                size: 20.sp,
                color: AppColors.primary,
              ),
              SizedBox(width: 6.w),
              Text(
                'studentsPresent'.tr(),
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w800),
              ),
              const Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(6.r),
                ),
                child: Text(
                  '$presentCount',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          if (entries.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 10.h),
              child: Row(
                children: [
                  Icon(
                    Icons.hourglass_empty,
                    size: 16.sp,
                    color: AppColors.onSurfaceVariant,
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    'waitingForStudents'.tr(),
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            )
          else
            for (final e in entries) ...[
              _AttendanceRow(entry: e),
              SizedBox(height: 10.h),
            ],
        ],
      ),
    );
  }
}

class _AttendanceRow extends StatelessWidget {
  const _AttendanceRow({required this.entry});
  final AttendanceEntry entry;

  @override
  Widget build(BuildContext context) {
    final isQr = entry.method != 'nfc';
    return Container(
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: AppColors.surfaceLow,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          InitialsAvatar(entry.fullName, size: 44),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${formatTimeLine(entry.scannedAt)} • ${entry.username}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.sp,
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
