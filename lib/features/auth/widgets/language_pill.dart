import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/language/app_language.dart';
import '../../../core/theme/app_theme.dart';

/// `EN | العربية` switch on the login page. Tapping flips the whole app.
class LanguagePill extends StatelessWidget {
  const LanguagePill({super.key});

  @override
  Widget build(BuildContext context) {
    final arabic = AppLanguage.isArabic(context);
    return GestureDetector(
      onTap: () => AppLanguage.toggle(context),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainer,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          children: [
            Icon(Icons.language, size: 16.sp, color: AppColors.primary),
            SizedBox(width: 4.w),
            Text(
              'EN',
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w700,
                color: arabic ? AppColors.onSurfaceVariant : AppColors.primary,
              ),
            ),
            SizedBox(width: 6.w),
            Text(
              '|',
              style: TextStyle(
                color: AppColors.outlineVariant,
                fontSize: 12.sp,
              ),
            ),
            SizedBox(width: 6.w),
            Text(
              'العربية',
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w700,
                color: arabic ? AppColors.primary : AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
