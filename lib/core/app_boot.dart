import 'package:flutter/foundation.dart';

/// Tiny app-level boot flags shared by `main()`, the router and the splash
/// screen. Kept dependency-free so both can import it.
abstract final class AppBoot {
  /// Flips to true once the splash screen has been shown long enough AND the
  /// session has been restored. The router keeps the user on `/splash` until
  /// then, which is what makes the start-up feel deliberate instead of jumpy.
  static final ValueNotifier<bool> ready = ValueNotifier<bool>(false);

  /// Minimum time the splash stays on screen. Short enough to feel instant,
  /// long enough for the gradient + brand text to settle.
  static const splashMinDuration = Duration(milliseconds: 1000);
}
