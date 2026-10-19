import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/date_format.dart';
import '../../../../shared/widgets/ui_kit.dart';

/// A unified roster row (present or absent) for filtering and export.
class RosterRow {
  const RosterRow({
    required this.name,
    required this.username,
    required this.present,
    this.method,
    this.at,
  });

  final String name;
  final String username;
  final bool present;
  final String? method;
  final DateTime? at;
}

/// One student in the roster: identity, check-in detail and a method badge.
class RosterRowCard extends StatelessWidget {
  const RosterRowCard({super.key, required this.row});

  final RosterRow row;

  @override
  Widget build(BuildContext context) {
    final isQr = row.method != 'qr';
    return CardBox(
      child: Column(
        children: [
          Row(
            children: [
              InitialsAvatar(
                row.name,
                size: 46,
                dot: row.present ? AppColors.success : AppColors.barRed,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      row.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      row.username,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: AppColors.onSurfaceVariant,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ],
                ),
              ),
              Pill(
                row.present
                    ? '✓ ${'verified'.tr()}'
                    : 'absentBadge'.tr(),
                row.present ? PillKind.success : PillKind.warning,
              ),
            ],
          ),
          if (row.present) ...[
            SizedBox(height: 8.h),
            Row(
              children: [
                Icon(
                  Icons.schedule,
                  size: 14.sp,
                  color: AppColors.onSurfaceVariant,
                ),
                SizedBox(width: 4.w),
                Text(
                  formatTimeLine(row.at),
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color: isQr
                        ? AppColors.secondary.withValues(alpha: 0.12)
                        : AppColors.success.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isQr ? Icons.qr_code_2 : Icons.nfc,
                        size: 14.sp,
                        color: isQr ? AppColors.primary : AppColors.successText,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        isQr ? 'qrCode'.tr() : 'nfcTap'.tr(),
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w800,
                          color: isQr
                              ? AppColors.primary
                              : AppColors.successText,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
