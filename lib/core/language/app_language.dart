import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// Locale helpers on top of `easy_localization`.
///
/// Translations live in `assets/translations/<lang>.json`; nothing is code
/// generated, so adding a string is just a JSON edit.
abstract final class AppLanguage {
  static const en = Locale('en');
  static const ar = Locale('ar');

  static const supported = [en, ar];
  static const fallback = en;
  static const path = 'assets/translations';

  /// Last locale seen by the widget tree, kept in sync by the root app widget.
  /// Non-widget helpers (date labels, sorting) read it without a context.
  static String code = en.languageCode;

  static bool get isArabicCode => code == ar.languageCode;

  static bool isArabic(BuildContext context) =>
      context.locale.languageCode == ar.languageCode;

  /// Subscribes the calling widget to the current locale.
  ///
  /// A plain `.tr()` call reads easy_localization's *global* controller, so it
  /// creates no rebuild dependency: a page that only calls `.tr()` keeps the old
  /// strings after a language switch until something else rebuilds it. Calling
  /// this once at the top of a screen's (or shared widget's) `build` makes the
  /// whole subtree follow the switch immediately, without losing state.
  static void watch(BuildContext context) {
    // Reading the locale is what registers the dependency.
    final locale = context.locale;
    code = locale.languageCode;
  }

  /// Switches between English and Arabic (easy_localization persists it).
  static void toggle(BuildContext context) =>
      context.setLocale(isArabic(context) ? en : ar);

  static void setEnglish(BuildContext context) => context.setLocale(en);
}
