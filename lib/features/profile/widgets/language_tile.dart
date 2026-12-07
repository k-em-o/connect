import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/language/app_language.dart';
import '../../../core/theme/app_theme.dart';

/// Full-width language row: shows the language you can switch to and flips the
/// whole app on tap (the choice is remembered by `easy_localization`).
class LanguageTile extends StatelessWidget {
  const LanguageTile({super.key});

  @override
  Widget build(BuildContext context) {
    final arabic = AppLanguage.isArabic(context);
    final target = arabic ? 'englishLang'.tr() : 'arabicLang'.tr();

    return Material(
      color: AppColors.surfaceLow,
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        onTap: () => AppLanguage.toggle(context),
        borderRadius: BorderRadius.circular(14.r),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 15.h),
          child: Row(
            children: [
              Icon(Icons.language, size: 20.sp, color: AppColors.primary),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'languageLabel'.tr(),
                      style: TextStyle(
                        fontSize: 14.5.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'switchTo'.tr(namedArgs: {'lang': target}),
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                target,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
