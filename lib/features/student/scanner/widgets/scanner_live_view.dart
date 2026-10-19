import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../../core/theme/app_theme.dart';

/// The live camera layer inside the scanner frame: preview, status pill,
/// hint bar, pause overlay and the shining beam that sweeps the code.
class ScannerLiveView extends StatelessWidget {
  const ScannerLiveView({
    super.key,
    required this.controller,
    required this.onDetect,
    required this.paused,
    required this.processing,
    this.hint,
  });

  final MobileScannerController controller;
  final void Function(BarcodeCapture) onDetect;
  final bool paused;
  final bool processing;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        MobileScanner(
          controller: controller,
          onDetect: onDetect,
          errorBuilder: (context, error) => const ScannerCameraError(),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                const Color(0xFF2A1E5C).withValues(alpha: 0.5),
                Colors.transparent,
                const Color(0xFF2A1E5C).withValues(alpha: 0.72),
              ],
              stops: const [0, 0.45, 1],
            ),
          ),
        ),
        Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: EdgeInsets.only(top: 14.h),
            child: ScannerStatusPill(paused: paused),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            margin: EdgeInsets.all(14.w),
            padding: EdgeInsets.all(11.w),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, size: 15.sp, color: AppColors.accent),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    hint ?? (processing ? 'liveScanning'.tr() : 'scanHint'.tr()),
                    maxLines: 2,
                    style: TextStyle(
                      fontSize: 12.sp,
                      height: 1.35,
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// `● Scanning…` / `● Scanning paused` chip at the top of the camera view.
class ScannerStatusPill extends StatelessWidget {
  const ScannerStatusPill({super.key, required this.paused});

  final bool paused;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.42),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8.w,
            height: 8.w,
            decoration: BoxDecoration(
              color: paused ? AppColors.warning : AppColors.tertiaryFixed,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 6.w),
          Text(
            paused ? 'scanPaused'.tr() : 'liveScanning'.tr(),
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}

/// Shown by mobile_scanner when the camera cannot start (permission, etc.).
class ScannerCameraError extends StatelessWidget {
  const ScannerCameraError({super.key});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFF241C52),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.no_photography_outlined,
              size: 42.sp,
              color: Colors.white54,
            ),
            SizedBox(height: 10.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 30.w),
              child: Text(
                'scanInstruction'.tr(),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dimmed layer shown while the taker's code is not being read.
class ScannerPausedOverlay extends StatelessWidget {
  const ScannerPausedOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0x99241C52),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.pause_circle_outline, size: 46.sp, color: Colors.white),
            SizedBox(height: 8.h),
            Text(
              'scanPaused'.tr(),
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 13.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pause / torch / stop row under the live preview.
class ScannerLiveControls extends StatelessWidget {
  const ScannerLiveControls({
    super.key,
    required this.paused,
    required this.torchOn,
    required this.onTogglePause,
    required this.onToggleTorch,
    required this.onStop,
  });

  final bool paused;
  final bool torchOn;
  final VoidCallback onTogglePause;
  final VoidCallback onToggleTorch;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onTogglePause,
            icon: Icon(
              paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
              size: 18,
            ),
            label: Text(paused ? 'resumeScan'.tr() : 'pause'.tr()),
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onToggleTorch,
            icon: Icon(
              torchOn ? Icons.flashlight_on : Icons.flashlight_off,
              size: 18,
            ),
            label: Text('torch'.tr()),
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: TextButton.icon(
            onPressed: onStop,
            icon: const Icon(Icons.stop_circle_outlined, size: 18),
            label: Text('stopScan'.tr()),
            style: TextButton.styleFrom(foregroundColor: AppColors.dangerText),
          ),
        ),
      ],
    );
  }
}

/// The sweeping beam inside the frame — pure paint, no layout work.
class ScannerLaserLine extends StatefulWidget {
  const ScannerLaserLine({super.key});

  @override
  State<ScannerLaserLine> createState() => _ScannerLaserLineState();
}

class _ScannerLaserLineState extends State<ScannerLaserLine>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final dy = _controller.value * 0.82 + 0.09;
          return Align(alignment: Alignment(0, dy * 2 - 1), child: child);
        },
        child: Container(
          height: 3.h,
          margin: EdgeInsets.symmetric(horizontal: 22.w),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.accent.withValues(alpha: 0.1),
                AppColors.accent,
                AppColors.accent.withValues(alpha: 0.1),
              ],
            ),
            borderRadius: BorderRadius.circular(999),
            boxShadow: [
              BoxShadow(
                color: AppColors.accent.withValues(alpha: 0.75),
                blurRadius: 14,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
