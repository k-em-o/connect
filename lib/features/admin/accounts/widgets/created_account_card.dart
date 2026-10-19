import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/ui_kit.dart';
import '../admin_users_api.dart';
import 'role_label.dart';

/// Success panel with the one-time credentials of a freshly created account.
class CreatedAccountCard extends StatelessWidget {
  const CreatedAccountCard({super.key, required this.account});

  final CreatedAccount account;

  @override
  Widget build(BuildContext context) {
    final login = '${account.username}@connect.com';
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.success.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.check_circle,
                size: 20.sp,
                color: AppColors.successText,
              ),
              SizedBox(width: 8.w),
              Text(
                'accountCreated'.tr(),
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColors.successText,
                ),
              ),
              const Spacer(),
              Pill(adminRoleLabel(account.role), PillKind.success),
            ],
          ),
          SizedBox(height: 10.h),
          Text(
            '${'loginEmailWillBe'.tr()}: $login',
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.onSurface,
            ),
          ),
          Text(
            '${'temporaryPassword'.tr()}: ${account.password}',
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.0,
              color: AppColors.onSurface,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            'credentialsShownOnce'.tr(),
            style: TextStyle(
              fontSize: 11.sp,
              color: AppColors.warningText,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 10.h),
          SizedBox(
            width: double.infinity,
            height: 44.h,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.successText,
                side: const BorderSide(color: AppColors.successText),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              icon: const Icon(Icons.copy_all_outlined, size: 18),
              label: Text(
                'copyCredentials'.tr(),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              onPressed: () async {
                await Clipboard.setData(
                  ClipboardData(text: '$login\n${account.password}'),
                );
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('copied'.tr()),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
