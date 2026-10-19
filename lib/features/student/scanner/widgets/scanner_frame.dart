import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/date_format.dart';
import '../../../sessions/models.dart';
import 'scanner_live_view.dart';

/// Where the scanner currently is.
enum ScannerState { idle, live, result }

/// The framed scanner: it stays *off* until the student asks for it, goes live
/// inside the frame, and turns into the success panel once a code is accepted.
///
/// Keeping the camera out of the tree while idle is what makes the page fast to
/// open and stops the "the camera is already on" surprise.
class ScannerFrame extends StatelessWidget {
  const ScannerFrame({
    super.key,
    required this.state,
    required this.controller,
    required this.onDetect,
    required this.onStart,
    required this.onStop,
    required this.onTogglePause,
    required this.onToggleTorch,
    required this.onScanAgain,
    this.result,
    this.paused = false,
    this.torchOn = false,
    this.processing = false,
    this.hint,
  });

  final ScannerState state;
  final MobileScannerController controller;
  final void Function(BarcodeCapture) onDetect;
  final VoidCallback onStart;
  final VoidCallback onStop;
  final VoidCallback onTogglePause;
  final VoidCallback onToggleTorch;
  final VoidCallback onScanAgain;
  final MarkResult? result;
  final bool paused;
  final bool torchOn;
  final bool processing;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24.r),
            child: Stack(
              fit: StackFit.expand,
              children: [
                const ColoredBox(color: Color(0xFF241C52)),
                switch (state) {
                  ScannerState.idle => _IdleBody(onStart: onStart),
                  ScannerState.live => ScannerLiveView(
                    controller: controller,
                    onDetect: onDetect,
                    paused: paused,
                    hint: hint,
                    processing: processing,
                  ),
                  ScannerState.result => _ResultBody(result: result!),
                },
                if (state == ScannerState.live) ..._corners(),
                if (state == ScannerState.idle) ..._corners(dim: true),
                if (state == ScannerState.result) ..._corners(success: true),
                if (state == ScannerState.live && !paused)
                  const ScannerLaserLine(),
                if (state == ScannerState.live && paused)
                  const ScannerPausedOverlay(),
                if (processing)
                  const ColoredBox(
                    color: Color(0x66000000),
                    child: Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    ),
                  ),
              ],
            ),
          ),
        ),
        SizedBox(height: 12.h),
        switch (state) {
          ScannerState.idle => _StartButton(onStart: onStart),
          ScannerState.live => ScannerLiveControls(
            paused: paused,
            torchOn: torchOn,
            onTogglePause: onTogglePause,
            onToggleTorch: onToggleTorch,
            onStop: onStop,
          ),
          ScannerState.result => _ResultActions(onScanAgain: onScanAgain),
        },
      ],
    );
  }

  List<Widget> _corners({bool dim = false, bool success = false}) {
    final color = success
        ? AppColors.tertiaryFixed
        : AppColors.accent.withValues(alpha: dim ? 0.35 : 1);
    Widget corner(Alignment a) => Align(
      alignment: a,
      child: Container(
        width: 34.w,
        height: 34.w,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.only(
            topLeft: a.x < 0 && a.y < 0 ? Radius.circular(24.r) : Radius.zero,
            topRight: a.x > 0 && a.y < 0 ? Radius.circular(24.r) : Radius.zero,
            bottomLeft: a.x < 0 && a.y > 0
                ? Radius.circular(24.r)
                : Radius.zero,
            bottomRight: a.x > 0 && a.y > 0
                ? Radius.circular(24.r)
                : Radius.zero,
          ),
          border: Border(
            top: a.y < 0 ? BorderSide(color: color, width: 4) : BorderSide.none,
            bottom: a.y > 0
                ? BorderSide(color: color, width: 4)
                : BorderSide.none,
            left: a.x < 0 ? BorderSide(color: color, width: 4) : BorderSide.none,
            right: a.x > 0
                ? BorderSide(color: color, width: 4)
                : BorderSide.none,
          ),
        ),
      ),
    );
    return [
      corner(Alignment.topLeft),
      corner(Alignment.topRight),
      corner(Alignment.bottomLeft),
      corner(Alignment.bottomRight),
    ];
  }
}

// ---------- idle ----------
class _IdleBody extends StatelessWidget {
  const _IdleBody({required this.onStart});
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onStart,
      behavior: HitTestBehavior.opaque,
      child: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            colors: [Color(0xFF392B76), Color(0xFF241C52)],
            radius: 0.9,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 74.w,
              height: 74.w,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
              ),
              child: Icon(
                Icons.qr_code_scanner,
                size: 34.sp,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              'readyToScan'.tr(),
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 6.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 34.w),
              child: Text(
                'cameraOnSub'.tr(),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.5.sp,
                  height: 1.4,
                  color: Colors.white.withValues(alpha: 0.7),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------- result ----------
class _ResultBody extends StatelessWidget {
  const _ResultBody({required this.result});
  final MarkResult result;

  @override
  Widget build(BuildContext context) {
    final already = result.status == MarkStatus.duplicate;
    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          colors: [Color(0xFF1F6B4C), Color(0xFF132E23)],
          radius: 0.9,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 78.w,
            height: 78.w,
            decoration: const BoxDecoration(
              color: AppColors.tertiaryFixed,
              shape: BoxShape.circle,
            ),
            child: Icon(
              already ? Icons.info_outline : Icons.check,
              color: const Color(0xFF08281C),
              size: 40.sp,
            ),
          ),
          SizedBox(height: 16.h),
          Text(
            already ? 'scanResultAlready'.tr() : 'scanResultPresent'.tr(),
            style: TextStyle(
              fontSize: 16.5.sp,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            formatTimeLine(result.scannedAt ?? DateTime.now()),
            style: TextStyle(
              fontSize: 13.sp,
              color: Colors.white.withValues(alpha: 0.75),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------- action buttons ----------
class _StartButton extends StatelessWidget {
  const _StartButton({required this.onStart});
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: onStart,
        icon: const Icon(Icons.qr_code_scanner, size: 19),
        label: Text('startScan'.tr()),
      ),
    );
  }
}

class _ResultActions extends StatelessWidget {
  const _ResultActions({required this.onScanAgain});
  final VoidCallback onScanAgain;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: onScanAgain,
        icon: const Icon(Icons.qr_code_scanner, size: 18),
        label: Text('scanAgain'.tr()),
      ),
    );
  }
}
