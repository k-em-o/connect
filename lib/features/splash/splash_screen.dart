import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/app_boot.dart';
import '../../core/theme/app_theme.dart';

/// The gradient of the launch screen. The *first frame* is the flat
/// [AppColors.primaryDark] colour — exactly the Android launch window — and
/// this gradient fades in over it once the Flutter engine is drawing.
const _backdrop = BoxDecoration(
  gradient: LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.primaryDark, AppColors.primary, Color(0xFF4A3899)],
  ),
);

/// The logo is a 192dp circle — the same size the Android 12+ splash screen
/// masks its icon to. `tool/make_splash_logo.py` draws the identical circle in
/// a 288dp canvas for the native launch window.
const double _logoSize = 192;

/// Brand splash: just the circular logo, nothing below it.
///
/// It stays until [AppBoot.ready] is true (minimum display time + restored
/// session), then the router moves on by itself.
///
/// There is only ONE splash. The Android window paints the flat brand colour
/// and the same 192dp logo before the engine starts (on Android 12+ through
/// the system splash icon, on older versions through `launch_background`).
/// The Flutter page starts with that exact frame and only fades the gradient
/// in. The logo never moves and nothing appears below it.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryDark,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final middle = constraints.maxHeight / 2;
          return Stack(
            fit: StackFit.expand,
            children: [
              // The native window's flat colour — visible on the first frame.
              const ColoredBox(color: AppColors.primaryDark),
              // The gradient is layered on top and fades in, so the hand-off
              // from the launch window never flashes a different colour.
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOut,
                builder: (context, value, child) =>
                    Opacity(opacity: value, child: child),
                child: const DecoratedBox(decoration: _backdrop),
              ),
              // Dead centre — the exact spot the system splash icon occupies.
              Positioned(
                top: middle - _logoSize / 2,
                left: 0,
                right: 0,
                child: const _LogoTile(),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// The app icon cropped to a circle — matching the Android splash mask.
///
/// Sizes are raw logical pixels (no `.w`/`.r`) so this stays identical to the
/// density-based native drawable on every screen width.
class _LogoTile extends StatelessWidget {
  const _LogoTile();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ClipRRect(
        borderRadius: BorderRadius.all(Radius.circular(25)),
        child: Image.asset(
          'assets/icon/app_icon.png',
          width: _logoSize,
          height: _logoSize,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
