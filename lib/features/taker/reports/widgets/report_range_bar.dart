import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_theme.dart';

/// Week / month / term range selector for the reports page.
class ReportRangeBar extends StatelessWidget {
  const ReportRangeBar({
    super.key,
    required this.index,
    required this.onChanged,
  });

  final int index;
  final ValueChanged<int> onChanged;

  static const _labels = ['weekSeg', 'monthSeg', 'semester'];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < _labels.length; i++) ...[
          Expanded(
            child: GestureDetector(
              onTap: () => onChanged(i),
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 9.h),
                decoration: BoxDecoration(
                  color: index == i ? AppColors.primary : Colors.white,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                alignment: Alignment.center,
                child: Text(
                  _labels[i].tr(),
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                    color: index == i ? Colors.white : AppColors.onSurface,
                  ),
                ),
              ),
            ),
          ),
          if (i < _labels.length - 1) SizedBox(width: 8.w),
        ],
      ],
    );
  }
}
