import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// The ring drawn *behind* the QR code. It carries a progress arc that travels
/// around the circle as the rotating token runs out of time — the "moving bar"
/// — so the taker can see at a glance that the code is live and about to
/// refresh.
///
/// The arc is animated with a 1-second linear tween between ticks, so it keeps
/// gliding instead of jumping once per second.
class TokenRing extends StatelessWidget {
  const TokenRing({
    super.key,
    required this.secondsLeft,
    required this.totalSeconds,
    required this.size,
    required this.child,
  });

  final ValueListenable<int> secondsLeft;
  final int totalSeconds;
  final double size;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: secondsLeft,
      builder: (context, left, _) {
        final progress = totalSeconds <= 0
            ? 0.0
            : (left / totalSeconds).clamp(0.0, 1.0);
        return TweenAnimationBuilder<double>(
          tween: Tween<double>(end: progress),
          duration: const Duration(milliseconds: 950),
          curve: Curves.linear,
          builder: (context, value, inner) => RepaintBoundary(
            child: CustomPaint(
              painter: _RingPainter(progress: value),
              child: SizedBox(
                width: size,
                height: size,
                child: Center(child: inner),
              ),
            ),
          ),
          child: child,
        );
      },
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({required this.progress});

  /// 1 → freshly rotated, 0 → about to rotate.
  final double progress;

  static const _stroke = 9.0;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - _stroke) / 2 - 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Track
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _stroke
        ..color = AppColors.surfaceHighest,
    );

    // Soft halo so the ring reads as "live" even on the light surface.
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _stroke + 6
        ..color = AppColors.accent.withValues(alpha: 0.12),
    );

    final sweep = 2 * math.pi * progress;
    if (sweep > 0.0001) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        sweep,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = _stroke
          ..strokeCap = StrokeCap.round
          ..shader = SweepGradient(
            startAngle: -math.pi / 2,
            endAngle: 3 * math.pi / 2,
            colors: const [AppColors.secondary, AppColors.accent],
            transform: const GradientRotation(-math.pi / 2),
          ).createShader(rect),
      );
    }

    // The travelling head of the bar.
    final headAngle = -math.pi / 2 + sweep;
    final head =
        center + Offset(math.cos(headAngle), math.sin(headAngle)) * radius;
    canvas.drawCircle(
      head,
      7,
      Paint()
        ..color = AppColors.accent.withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawCircle(head, 3.6, Paint()..color = Colors.white);
    canvas.drawCircle(
      head,
      3.6,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = AppColors.accent,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress;
}
