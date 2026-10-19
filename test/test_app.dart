// Shared widget-test host: wraps a screen in the same shells the real app
// provides (easy_localization, ScreenUtil, Riverpod, AuthScope) so the tests
// exercise production code paths.
import 'dart:convert';
import 'dart:io';

import 'package:connect/core/app_boot.dart';
import 'package:connect/core/auth/auth_providers.dart';
import 'package:connect/core/auth/auth_scope.dart';
import 'package:connect/core/auth/auth_service.dart';
import 'package:connect/core/i18n/app_locale.dart';
import 'package:connect/core/router/app_router.dart';
import 'package:connect/core/theme/app_theme.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// Reads `assets/translations/<lang>.json` straight from the repo, so widget
/// tests never depend on the built asset bundle.
class RepoAssetLoader extends AssetLoader {
  const RepoAssetLoader();

  @override
  Future<Map<String, dynamic>?> load(String path, Locale locale) async {
    final file = File('$path/${locale.languageCode}.json');
    return json.decode(file.readAsStringSync()) as Map<String, dynamic>;
  }
}

/// Hosts [child] the way the app does.
Widget testApp(Widget child, {AuthService? service, Locale? locale}) {
  final auth = service ?? AuthService();
  return EasyLocalization(
    supportedLocales: AppLocale.supported,
    fallbackLocale: AppLocale.fallback,
    startLocale: locale ?? AppLocale.en,
    path: AppLocale.path,
    saveLocale: false,
    useOnlyLangCode: true,
    assetLoader: const RepoAssetLoader(),
    child: ProviderScope(
      overrides: [authProvider.overrideWith((ref) => auth)],
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (context, _) => AuthScope(
          service: auth,
          child: SkeletonizerConfig(
            data: appSkeletonConfig,
            child: MaterialApp(
              locale: context.locale,
              localizationsDelegates: context.localizationDelegates,
              supportedLocales: context.supportedLocales,
              theme: buildAppTheme(),
              home: child,
            ),
          ),
        ),
      ),
    ),
  );
}

/// Pins the test surface to a phone-sized screen.
void usePhoneSurface(WidgetTester tester) {
  tester.view.devicePixelRatio = 3.0;
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  addTearDown(tester.view.reset);
}

/// An [AuthService] with a canned session, so a test can drive the real router
/// without touching Supabase.
class FakeAuthService extends AuthService {
  FakeAuthService(this.role)
    : _profile = AuthProfile(
        id: 'user-1',
        fullName: 'Test User',
        username: 'tester',
        role: role,
        isActive: true,
        mustChangePassword: false,
      );

  /// `'admin' | 'taker' | 'student'`.
  @override
  final String role;
  final AuthProfile _profile;

  @override
  AuthStatus get status => AuthStatus.signedIn;
  @override
  AuthProfile? get profile => _profile;
  @override
  bool get isAdmin => role == 'admin';
  @override
  bool get isStudent => role == 'student';
  @override
  bool get isTaker => role == 'taker';
}

/// Hosts the REAL router in the same shells `main.dart` uses, so a test can
/// walk through the app (tabs, shells, redirects) end to end.
Future<void> pumpRouterApp(WidgetTester tester, AuthService auth) async {
  AppBoot.ready.value = true;
  addTearDown(() => AppBoot.ready.value = false);

  await tester.pumpWidget(
    EasyLocalization(
      supportedLocales: AppLocale.supported,
      fallbackLocale: AppLocale.fallback,
      startLocale: AppLocale.en,
      path: AppLocale.path,
      saveLocale: false,
      useOnlyLangCode: true,
      assetLoader: const RepoAssetLoader(),
      child: ProviderScope(
        overrides: [authProvider.overrideWith((ref) => auth)],
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (context, _) => AuthScope(
            service: auth,
            child: SkeletonizerConfig(
              data: appSkeletonConfig,
              child: MaterialApp.router(
                theme: buildAppTheme(),
                routerConfig: buildRouter(auth),
                locale: context.locale,
                localizationsDelegates: context.localizationDelegates,
                supportedLocales: context.supportedLocales,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
