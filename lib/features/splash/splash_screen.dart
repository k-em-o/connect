import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/i18n/app_locale.dart';

import '../../core/app_boot.dart';
import '../../core/theme/app_theme.dart';

/// The gradient of the launch screen — identical to the `gradient` in
/// `android/app/src/main/res/drawable/launch_background.xml` (angle 315 =
/// top-left to bottom-right, same three colours).
const _backdrop = BoxDecoration(
  gradient: LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.primaryDark, AppColors.primary, Color(0xFF4A3899)],
  ),
);

/// Brand splash: the rounded logo card, the app name and the tagline.
///
/// It stays until [AppBoot.ready] is true (minimum display time + restored
/// session), then the router moves on by itself.
///
/// There is only ONE splash. While the engine warms up the Android window
/// shows a static copy of this page's first frame (the same gradient plus
/// `splash_logo.png`, generated to the same 170dp size and the same spot), so
/// the logo is painted instantly instead of animating in and nothing jumps
/// when the engine takes over. Only the text fades in.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 750),
  )..forward();

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(AppBoot.splashMinDuration, () {
      if (mounted) AppBoot.ready.value = true;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _intro.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Follows the app language (see [AppLocale.watch]).
    AppLocale.watch(context);
    final curved = CurvedAnimation(parent: _intro, curve: Curves.easeOutCubic);

    return Scaffold(
      backgroundColor: AppColors.primaryDark,
      body: DecoratedBox(
        decoration: _backdrop,
        child: Column(
          children: [
            // 3:4 puts the logo's centre ~90dp above the middle of the screen —
            // the exact spot the window drawable centres it on, so the hand-off
            // is invisible.
            const Spacer(flex: 3),
            const _LogoTile(),
            SizedBox(height: 24.h),
            FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.14),
                  end: Offset.zero,
                ).animate(curved),
                child: const _BrandText(),
              ),
            ),
            const Spacer(flex: 4),
          ],
        ),
      ),
    );
  }
}

/// The app icon on a soft white card.
///
/// Sizes are deliberately raw logical pixels (no `.w`/`.r`), because the
/// Android launch drawable is a density-based 170dp copy of this widget: any
/// ScreenUtil scaling would make the two disagree on other screen widths.
class _LogoTile extends StatelessWidget {
  const _LogoTile();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 170,
      height: 170,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(38),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: Image.asset(
          'assets/icon/app_icon.png',
          width: 150,
          height: 150,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}

/// App name over the tagline.
class _BrandText extends StatelessWidget {
  const _BrandText();

  @override
  Widget build(BuildContext context) {
    AppLocale.watch(context);
    return Column(
      children: [
        Text(
          'Connect',
          style: TextStyle(
            fontSize: 27.sp,
            fontWeight: FontWeight.w800,
            color: Colors.white,
            letterSpacing: 0.4,
          ),
        ),
        SizedBox(height: 8.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 42.w),
          child: Text(
            'brandTagline'.tr(),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5.sp,
              height: 1.5,
              color: Colors.white.withValues(alpha: 0.78),
            ),
          ),
        ),
      ],
    );
  }
}
