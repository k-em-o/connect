import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/auth/auth_service.dart';
import 'core/auth/auth_scope.dart';
import 'features/auth/providers/auth_provider.dart';
import 'core/config/supabase_config.dart';
import 'core/language/app_language.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Only the bundled translations must be ready for the first frame.
  // Supabase is initialised AFTER runApp, so the launch window is on screen for
  // as short a time as possible; the router keeps everyone on /splash while
  // `auth.status` is `loading` (see buildRouter).
  await EasyLocalization.ensureInitialized();

  final auth = AuthService();
  runApp(
    EasyLocalization(
      supportedLocales: AppLanguage.supported,
      fallbackLocale: AppLanguage.fallback,
      path: AppLanguage.path,
      useOnlyLangCode: true,
      child: ProviderScope(
        overrides: [authProvider.overrideWith((ref) => auth)],
        child: ConnectApp(auth: auth),
      ),
    ),
  );

  // Session restore runs while the splash is on screen; the router redirects
  // out of /splash as soon as this and the minimum splash time are both done.
  unawaited(_boot(auth));
}

Future<void> _boot(AuthService auth) async {
  await dotenv.load(fileName: ".env");

  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
  );
  await auth.start();
}

class ConnectApp extends StatefulWidget {
  const ConnectApp({super.key, required this.auth});

  final AuthService auth;

  @override
  State<ConnectApp> createState() => _ConnectAppState();
}

class _ConnectAppState extends State<ConnectApp> {
  late final GoRouter _router = buildRouter(widget.auth);

  @override
  Widget build(BuildContext context) {
    // Keeps the locale readable from non-widget code (date labels, etc.).
    AppLanguage.code = context.locale.languageCode;
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      builder: (context, child) => AuthScope(
        service: widget.auth,
        // Loading bones: keeps the app's light skeleton colours on a phone
        // that is in dark mode (see [appSkeletonConfig]).
        child: SkeletonizerConfig(
          data: appSkeletonConfig,
          child: MaterialApp.router(
            title: 'Connect',
            theme: buildAppTheme(),
            routerConfig: _router,
            locale: context.locale,
            debugShowCheckedModeBanner: false,
            localizationsDelegates: context.localizationDelegates,
            supportedLocales: context.supportedLocales,
          ),
        ),
      ),
    );
  }
}
