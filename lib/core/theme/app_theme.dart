import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

// 1:1 from DESIGN/attendance_qr_nfc/DESIGN.md — no invented colors.
abstract final class AppColors {
  static const primary = Color(0xFF3B2E7B);
  static const primaryDeep = Color(0xFF251564);
  static const primaryDark = Color(0xFF241C52);
  static const onPrimary = Color(0xFFFFFFFF);
  static const onPrimaryContainer = Color(0xFFA79AEE);
  static const inversePrimary = Color(0xFFC9BEFF);
  static const secondary = Color(0xFF674BB5);
  static const onSecondary = Color(0xFFFFFFFF);
  static const secondaryContainer = Color(0xFFAB8FFE);
  static const onSecondaryContainer = Color(0xFF3F1E8C);
  static const tertiaryContainer = Color(0xFF00442D);
  static const onTertiaryContainer = Color(0xFF00BC84);
  static const tertiaryFixed = Color(0xFF68FCBF);
  static const tertiaryFixedDim = Color(0xFF45DFA4);
  static const background = Color(0xFFFDF8FF);
  static const onBackground = Color(0xFF1C1638);
  static const surface = Color(0xFFFDF8FF);
  static const surfaceLowest = Color(0xFFFFFFFF);
  static const surfaceLow = Color(0xFFF7F1FF);
  static const surfaceContainer = Color(0xFFF1EBFF);
  static const surfaceHigh = Color(0xFFECE4FF);
  static const surfaceHighest = Color(0xFFE6DEFF);
  static const onSurface = Color(0xFF1C1638);
  static const onSurfaceVariant = Color(0xFF484551);
  static const outline = Color(0xFF797582);
  static const outlineVariant = Color(0xFFC9C4D2);
  static const error = Color(0xFFBA1A1A);
  static const onError = Color(0xFFFFFFFF);
  static const errorContainer = Color(0xFFFFDAD6);
  static const onErrorContainer = Color(0xFF93000A);
  static const success = Color(0xFF34D399);
  static const successText = Color(0xFF047857);
  static const danger = Color(0xFFF87171);
  static const dangerText = Color(0xFFB91C1C);
  static const warning = Color(0xFFFBBF24);
  static const warningText = Color(0xFFB45309);
  static const textSecondary = Color(0xFF6E6690);
  static const accent = Color(0xFFA78BFA);
  static const barRed = Color(0xFFC93A3A);
}

ThemeData buildAppTheme() {
  final scheme = const ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.primary,
    onPrimary: AppColors.onPrimary,
    primaryContainer: AppColors.primary,
    onPrimaryContainer: AppColors.onPrimaryContainer,
    secondary: AppColors.secondary,
    onSecondary: AppColors.onSecondary,
    secondaryContainer: AppColors.secondaryContainer,
    onSecondaryContainer: AppColors.onSecondaryContainer,
    tertiary: AppColors.tertiaryContainer,
    onTertiary: AppColors.onPrimary,
    tertiaryContainer: AppColors.tertiaryContainer,
    onTertiaryContainer: AppColors.onTertiaryContainer,
    error: AppColors.error,
    onError: AppColors.onError,
    errorContainer: AppColors.errorContainer,
    onErrorContainer: AppColors.onErrorContainer,
    surface: AppColors.surface,
    onSurface: AppColors.onSurface,
    surfaceContainerHighest: AppColors.surfaceHighest,
    onSurfaceVariant: AppColors.onSurfaceVariant,
    outline: AppColors.outline,
    outlineVariant: AppColors.outlineVariant,
    inverseSurface: Color(0xFF322C4E),
    onInverseSurface: Color(0xFFF4EEFF),
    inversePrimary: AppColors.inversePrimary,
    surfaceTint: Color(0xFF5F53A2),
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: 'Inter',
    scaffoldBackgroundColor: AppColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.primaryDark,
      foregroundColor: Colors.white,
      elevation: 0,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        minimumSize: const Size(48, 52),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.surfaceLowest,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );
}

/// The loading bones of the whole app.
///
/// Skeletonizer 3 resolves its effect from the phone's brightness, so a device
/// in dark mode painted near-black bones (#3A3A3A) on our always-light pages.
/// This config pins the soft lavender tones instead — see `main.dart`, which
/// provides it through [SkeletonizerConfig].
const appSkeletonConfig = SkeletonizerConfigData(
  brightness: Brightness.light,
  effectResolver: _skeletonEffect,
);

PaintingEffect _skeletonEffect(Brightness _) =>
    const ShimmerEffect(baseColor: _bone, highlightColor: _boneHighlight);

const _bone = Color(0xFFEDE8FA);
const _boneHighlight = Color(0xFFF8F5FF);
