import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/ui_kit.dart';
import '../../../sessions/models.dart';
import 'token_ring.dart';

/// The rotating QR with the animated ring behind it, plus the security notes
/// and the "show this code" instructions.
class QrPanel extends StatelessWidget {
  const QrPanel({
    super.key,
    required this.token,
    required this.secondsLeft,
    required this.totalSeconds,
  });

  final QrToken? token;
  final ValueListenable<int> secondsLeft;
  final int totalSeconds;

  @override
  Widget build(BuildContext context) {
    return CardBox(
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.lock_outline,
                      size: 14.sp,
                      color: AppColors.secondary,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      'antiShot'.tr(),
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.secondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Icon(
                Icons.sensors,
                size: 16.sp,
                color: AppColors.onSurfaceVariant,
              ),
              SizedBox(width: 4.w),
              Text(
                'autoSync'.tr(),
                style: TextStyle(
                  fontSize: 12.sp,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          TokenRing(
            secondsLeft: secondsLeft,
            totalSeconds: totalSeconds,
            size: 258.w,
            child: _QrTile(token: token),
          ),
          SizedBox(height: 14.h),
          _CountdownPill(secondsLeft: secondsLeft),
          SizedBox(height: 12.h),
          Text(
            'showCode'.tr(),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 4.h),
          Text(
            'showCodeAr'.tr(),
            style: TextStyle(
              fontSize: 13.sp,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 10.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.verified_user_outlined,
                  size: 18.sp,
                  color: AppColors.successText,
                ),
                SizedBox(width: 6.w),
                Flexible(
                  child: Text(
                    'dynamicToken'.tr(),
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppColors.onSurfaceVariant,
                    ),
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

class _QrTile extends StatelessWidget {
  const _QrTile({required this.token});
  final QrToken? token;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF211B3D).withValues(alpha: 0.1),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: token == null
          ? Container(
              width: 180.w,
              height: 180.w,
              decoration: BoxDecoration(
                color: AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(
                Icons.qr_code_2,
                size: 64.sp,
                color: AppColors.outlineVariant,
              ),
            )
          : QrImageView(
              data: token!.token,
              size: 180.w,
              eyeStyle: const QrEyeStyle(
                eyeShape: QrEyeShape.square,
                color: AppColors.primaryDark,
              ),
              dataModuleStyle: const QrDataModuleStyle(
                dataModuleShape: QrDataModuleShape.square,
                color: AppColors.primaryDark,
              ),
            ),
    );
  }
}

class _CountdownPill extends StatelessWidget {
  const _CountdownPill({required this.secondsLeft});
  final ValueListenable<int> secondsLeft;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: secondsLeft,
      builder: (context, left, _) {
        return Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainer,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.timer_outlined, size: 16.sp, color: AppColors.secondary),
              SizedBox(width: 6.w),
              Text(
                'regeneratesIn'.tr(),
                style: TextStyle(
                  fontSize: 13.sp,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              Text(
                '00:${left.toString().padLeft(2, '0')}s',
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColors.secondary,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
