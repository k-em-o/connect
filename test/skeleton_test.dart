import 'package:connect/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// The app is light-only, so the loading bones must stay on our light palette
/// even when the phone itself is in dark mode (skeletonizer 3 would otherwise
/// paint near-black bones over our white cards).
void main() {
  test('skeleton bones stay light when the system is dark', () {
    for (final brightness in Brightness.values) {
      final effect = appSkeletonConfig.resolveEffect(brightness);
      expect(effect, isA<ShimmerEffect>(), reason: '$brightness');
      final colors = (effect as ShimmerEffect).colors;
      expect(colors.first, const Color(0xFFEDE8FA), reason: '$brightness');
      expect(colors[1], const Color(0xFFF8F5FF), reason: '$brightness');
    }
    expect(appSkeletonConfig.brightness, Brightness.light);
  });
}
