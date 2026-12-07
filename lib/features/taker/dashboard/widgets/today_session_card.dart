import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/date_format.dart';
import '../../../../shared/widgets/ui_kit.dart';
import '../../../sessions/models.dart';

/// Today's session in detail: real title, time window, live present counter and
/// the two shortcuts the taker needs (QR / roster).
class TodaySessionCard extends StatelessWidget {
  const TodaySessionCard({
    super.key,
    required this.stats,
    required this.onOpenQr,
    required this.onOpenRoster,
    required this.onStart,
  });

  final TodayStats? stats;
  final VoidCallback onOpenQr;
  final VoidCallback onOpenRoster;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final s = stats;

    if (s == null || s.sessionId == null) {
      return CardBox(
        child: Row(
          children: [
            Icon(
              Icons.event_busy_outlined,
              size: 20.sp,
              color: AppColors.secondary,
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'todaysSession'.tr(),
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    'noOpenSessionSub'.tr(),
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            FilledButton(
              onPressed: onStart,
              child: Text('createSession'.tr()),
            ),
          ],
        ),
      );
    }

    final total = s.totalStudents;
    final present = s.present;
    final pct = total == 0 ? 0.0 : (present / total).clamp(0.0, 1.0);
    final title = (s.title ?? '').trim();
    final details = (s.details ?? '').trim();
    final taker = (s.takerName ?? '').trim();

    return CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (s.isOpen) ...[
                Container(
                  width: 8.w,
                  height: 8.w,
                  decoration: const BoxDecoration(
                    color: AppColors.onTertiaryContainer,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 5.w),
              ],
              Pill(
                s.isOpen ? '● ${'live'.tr()}' : 'closed'.tr(),
                s.isOpen ? PillKind.live : PillKind.info,
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  formatTimeRange(s.startTime, s.endTime),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            title.isEmpty ? 'todaysSession'.tr() : title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 17.sp, fontWeight: FontWeight.w800),
          ),
          Text(
            details.isNotEmpty
                ? details
                : (taker.isNotEmpty
                      ? 'byTaker'.tr(namedArgs: {'name': taker})
                      : formatDateLine(s.sessionDate)),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.sp,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 10.h),
          Row(
            children: [
              Icon(
                Icons.people_outline,
                size: 14.sp,
                color: AppColors.secondary,
              ),
              SizedBox(width: 4.w),
              Text(
                '$present / $total ${'present'.tr()}',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              Text(
                '${(pct * 100).round()}%',
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColors.successText,
                ),
              ),
            ],
          ),
          SizedBox(height: 4.h),
          ThinProgress(pct),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: onOpenQr,
                  icon: const Icon(Icons.qr_code_2, size: 18),
                  label: Text('enterScanner'.tr()),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onOpenRoster,
                  icon: const Icon(Icons.groups_outlined, size: 18),
                  label: Text('rosterBtn'.tr()),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The most recent sessions with their real check-in counts.
class RecentSessionsCard extends StatelessWidget {
  const RecentSessionsCard({
    super.key,
    required this.rows,
    required this.loading,
    required this.onOpen,
  });

  final List<SessionSummary> rows;
  final bool loading;
  final void Function(SessionSummary) onOpen;

  @override
  Widget build(BuildContext context) {
    return CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.history, size: 20.sp, color: AppColors.primary),
              SizedBox(width: 6.w),
              Text(
                'recentSessions'.tr(),
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w800),
              ),
              const Spacer(),
              if (rows.isNotEmpty)
                Text(
                  '${rows.length}',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.secondary,
                  ),
                ),
            ],
          ),
          SizedBox(height: 8.h),
          Skeletonizer(
            enabled: loading,
            child: rows.isEmpty
                ? Padding(
                    padding: EdgeInsets.symmetric(vertical: 10.h),
                    child: Text(
                      'noSessionsYet'.tr(),
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  )
                : Column(
                    children: [
                      for (final r in rows) ...[
                        _RecentSessionRow(
                          summary: r,
                          onTap: () => onOpen(r),
                        ),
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

class _RecentSessionRow extends StatelessWidget {
  const _RecentSessionRow({required this.summary, required this.onTap});

  final SessionSummary summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = summary.session;
    final title = summary.title.isEmpty
        ? 'todaysSession'.tr()
        : summary.title;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          padding: EdgeInsets.all(10.w),
          decoration: BoxDecoration(
            color: AppColors.surfaceLow,
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Row(
            children: [
              Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(
                  s.isOpen ? Icons.sensors : Icons.event_available,
                  size: 20.sp,
                  color: AppColors.primary,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${formatShortDate(s.sessionDate)}'
                      '${formatTimeLine(s.startTime).isEmpty ? '' : ' · ${formatTimeLine(s.startTime)}'}'
                      ' • ${summary.present} ${'present'.tr()}',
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
                s.isOpen ? 'live'.tr() : 'closed'.tr(),
                s.isOpen ? PillKind.success : PillKind.neutral,
              ),
              SizedBox(width: 4.w),
              Icon(
                Icons.chevron_right,
                size: 18.sp,
                color: AppColors.outlineVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
