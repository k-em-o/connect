import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/date_format.dart';
import '../../../../shared/widgets/ui_kit.dart';
import '../notifications_repository.dart';

/// One entry in the notification feed: icon + copy + when it happened.
class NotificationCard extends StatelessWidget {
  const NotificationCard({super.key, required this.event});

  final NotificationEvent event;

  @override
  Widget build(BuildContext context) {
    final (icon, color, title, body) = _decorate();
    return CardBox(
      padding: 14.w,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38.w,
            height: 38.w,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(11.r),
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 20.sp, color: color),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  body,
                  style: TextStyle(
                    fontSize: 12.5.sp,
                    color: AppColors.onSurfaceVariant,
                    height: 1.35,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  _meta(),
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// `(icon, colour, title, body)` for this event kind.
  (IconData, Color, String, String) _decorate() {
    final date = formatShortDate(event.date ?? event.at);
    return switch (event.kind) {
      NotificationKind.checkIn => (
        Icons.check_circle_outline,
        AppColors.success,
        'notifCheckedIn'.tr(),
        'notifCheckInBody'.tr(namedArgs: {'date': date}),
      ),
      NotificationKind.missed => (
        Icons.event_busy_outlined,
        AppColors.danger,
        'notifMissed'.tr(),
        'notifMissedBody'.tr(namedArgs: {'date': date}),
      ),
      NotificationKind.sessionStarted => (
        Icons.play_circle_outline,
        AppColors.primary,
        'notifSessionStarted'.tr(),
        event.sessionName == null
            ? 'notifSessionOpenPlain'.tr()
            : 'notifSessionStartedBody'.tr(
                namedArgs: {'name': event.sessionName!},
              ),
      ),
      NotificationKind.sessionEnded => (
        Icons.lock_outline,
        AppColors.secondary,
        'notifSessionEnded'.tr(),
        event.sessionName == null
            ? 'notifSessionClosedPlain'.tr()
            : 'notifSessionEndedBody'.tr(
                namedArgs: {'name': event.sessionName!},
              ),
      ),
      NotificationKind.studentCheckIn => (
        Icons.how_to_reg_outlined,
        AppColors.primary,
        'notifStudentCheckIn'.tr(
          namedArgs: {
            'name': event.studentName ?? '',
            'time': event.timeLabel ?? '',
          },
        ),
        formatDateLine(event.at),
      ),
    };
  }

  String _meta() {
    if (event.kind == NotificationKind.missed) {
      return formatDateLine(event.date ?? event.at);
    }
    return '${formatShortDate(event.at)} · ${formatTimeLine(event.at)}';
  }
}
