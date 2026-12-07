import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/date_format.dart';
import '../../../shared/widgets/ui_kit.dart';
import '../../sessions/models.dart';

/// One attendance record (attended or missed).
///
/// The same day appears in two shapes: a compact row on *My Stats* and a
/// taller card with the method badge in the history log.
class AttendanceDayCard extends StatelessWidget {
  const AttendanceDayCard({super.key, required this.day, this.compact = false});

  final MyDay day;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return compact ? _compactRow() : _fullCard();
  }

  /// `Thursday, 18 Oct 2026 · 09:22 AM` — the session start time is what makes
  /// two sessions of the same day tell themselves apart.
  String get _dateLine {
    final time = formatTimeLine(day.startTime);
    final date = formatDateLine(day.sessionDate);
    return time.isEmpty ? date : '$date · $time';
  }

  String get _sessionTitle => (day.title ?? '').trim();

  // ----- My Stats: one dense line per session -----
  Widget _compactRow() {
    final ok = day.attended;
    final isQr = day.method == 'qr';
    return CardBox(
      padding: 14.w,
      child: Row(
        children: [
          Container(
            width: 40.w,
            height: 40.w,
            decoration: BoxDecoration(
              color: (ok ? AppColors.success : AppColors.danger).withValues(
                alpha: 0.12,
              ),
              borderRadius: BorderRadius.circular(11.r),
            ),
            alignment: Alignment.center,
            child: Icon(
              ok ? Icons.check_circle_outline : Icons.event_busy_outlined,
              size: 20.sp,
              color: ok ? AppColors.success : AppColors.danger,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _dateLine,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  ok
                      ? '${formatTimeLine(day.scannedAt)} · '
                            '${isQr ? 'dynamicQr'.tr() : 'nfcTap'.tr()}'
                      : 'missedTag'.tr(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5.sp,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Pill(
            ok ? 'attendedTag'.tr() : 'missedTag'.tr(),
            ok ? PillKind.success : PillKind.danger,
          ),
        ],
      ),
    );
  }

  // ----- History log: weekday header + date + method -----
  Widget _fullCard() {
    final ok = day.attended;
    final isQr = day.method == 'qr';
    return CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.calendar_today,
                size: 12.sp,
                color: AppColors.secondary,
              ),
              SizedBox(width: 4.w),
              Text(
                formatWeekday(day.sessionDate),
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColors.secondary,
                ),
              ),
              const Spacer(),
              Pill(
                ok ? '✓ ${'verified'.tr()}' : '◷ ${'absentBadge'.tr()}',
                ok ? PillKind.success : PillKind.warning,
              ),
            ],
          ),
          SizedBox(height: 4.h),
          Text(
            _dateLine,
            style: TextStyle(fontSize: 17.sp, fontWeight: FontWeight.w800),
          ),
          if (_sessionTitle.isNotEmpty) ...[
            SizedBox(height: 2.h),
            Text(
              _sessionTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.secondary,
              ),
            ),
          ],
          SizedBox(height: 6.h),
          Row(
            children: [
              Icon(
                ok ? Icons.schedule : Icons.event_busy_outlined,
                size: 15.sp,
                color: AppColors.onSurfaceVariant,
              ),
              SizedBox(width: 5.w),
              Expanded(
                child: Text(
                  ok ? formatTimeLine(day.scannedAt) : 'noScan'.tr(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ),
              if (ok)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color: isQr
                        ? AppColors.secondary.withValues(alpha: 0.12)
                        : AppColors.success.withValues(alpha: 0.18),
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
                        isQr ? 'dynamicQr'.tr() : 'nfcTap'.tr(),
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
      ),
    );
  }
}
