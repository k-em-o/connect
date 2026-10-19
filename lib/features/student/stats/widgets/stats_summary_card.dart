import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/date_format.dart';
import '../../../../shared/widgets/ui_kit.dart';
import '../../../sessions/models.dart';

/// Term verdict banner + the big attendance ring + the present/absent totals.
///
/// Loading is handled by the screen's outer skeletonizer, so this widget just
/// paints whatever figures it is given.
class StatsSummaryCard extends StatelessWidget {
  const StatsSummaryCard({super.key, required this.pct, required this.summary});

  /// Attendance percentage (0–100).
  final double pct;
  final MySummary summary;

  bool get _good => pct >= 85;

  @override
  Widget build(BuildContext context) {
    final absent = (summary.total - summary.present).clamp(0, 1 << 30);
    return Column(
      children: [
        TermStatusBanner(pct: pct, good: _good),
        SizedBox(height: 10.h),
        CardBox(
          child: Column(
            children: [
              Row(
                children: [
                  Icon(
                    Icons.shield_outlined,
                    size: 18.sp,
                    color: AppColors.primary,
                  ),
                  SizedBox(width: 6.w),
                  Flexible(
                    child: Text(
                      'semesterPerf'.tr(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceHigh,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      formatMonthTitle(DateTime.now()),
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: AppColors.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              SizedBox(
                width: 190.w,
                height: 190.w,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 190.w,
                      height: 190.w,
                      child: CustomPaint(
                        painter: _RingPainter((pct / 100).clamp(0.0, 1.0)),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${pct.toStringAsFixed(1)}%',
                          style: TextStyle(
                            fontSize: 34.sp,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryDark,
                          ),
                        ),
                        Text(
                          'totalAttendance'.tr(),
                          style: TextStyle(
                            fontSize: 10.sp,
                            letterSpacing: 1.2,
                            color: AppColors.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10.h),
              TermStandingPill(good: _good),
              SizedBox(height: 10.h),
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: AppColors.surfaceHigh,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _Trio(
                      '${summary.present}',
                      'attended'.tr(),
                      AppColors.onSurface,
                    ),
                    _Trio('$absent', 'absentS'.tr(), AppColors.barRed),
                    _Trio(
                      '${summary.total}',
                      'sessions'.tr(),
                      AppColors.onSurface,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Green/amber banner explaining the 85% rule for *this* percentage.
class TermStatusBanner extends StatelessWidget {
  const TermStatusBanner({super.key, required this.pct, required this.good});

  final double pct;
  final bool good;

  @override
  Widget build(BuildContext context) {
    final fg = good ? AppColors.successText : AppColors.warningText;
    final bg = good ? const Color(0xFFE4F5E9) : const Color(0xFFFFF3D6);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36.w,
            height: 36.w,
            decoration: BoxDecoration(
              color: (good ? AppColors.success : AppColors.warning).withValues(
                alpha: 0.35,
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              good ? Icons.verified_outlined : Icons.warning_amber,
              color: fg,
              size: 20.sp,
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        good ? 'goodStanding'.tr() : 'thresholdAlert'.tr(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                          color: fg,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (!good)
                      Text(
                        'actionNeeded'.tr(),
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
                SizedBox(height: 4.h),
                Text(
                  good
                      ? 'thresholdOkBody'.tr(
                          namedArgs: {'pct': pct.toStringAsFixed(1)},
                        )
                      : 'thresholdBody'.tr(
                          namedArgs: {'pct': pct.toStringAsFixed(1)},
                        ),
                  style: TextStyle(
                    fontSize: 12.5.sp,
                    color: AppColors.onSurface,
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
}

/// "Good standing" / "at risk (below the 85% requirement)" chip.
class TermStandingPill extends StatelessWidget {
  const TermStandingPill({super.key, required this.good});

  final bool good;

  @override
  Widget build(BuildContext context) {
    final fg = good ? AppColors.successText : AppColors.warningText;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 7.h),
      decoration: BoxDecoration(
        color: (good ? AppColors.success : AppColors.warning).withValues(
          alpha: 0.12,
        ),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            good ? Icons.check_circle_outline : Icons.error_outline,
            size: 15.sp,
            color: fg,
          ),
          SizedBox(width: 5.w),
          Flexible(
            child: Text(
              good ? 'goodStanding'.tr() : 'atRiskStanding'.tr(),
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Trio extends StatelessWidget {
  const _Trio(this.big, this.small, this.color);
  final String big;
  final String small;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          big,
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        Text(
          small,
          style: TextStyle(fontSize: 11.sp, color: AppColors.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.value);
  final double value;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2 - 10;
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r),
      0,
      math.pi * 2,
      false,
      Paint()
        ..color = const Color(0xFFE6DEFF)
        ..strokeWidth = 16
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r),
      -math.pi / 2,
      math.pi * 2 * value,
      false,
      Paint()
        ..color = const Color(0xFF241C52)
        ..strokeWidth = 16
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.value != value;
}
