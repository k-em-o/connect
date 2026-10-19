import 'package:easy_localization/easy_localization.dart';

/// Maps repository error codes to a localized message.
String sessionErrorText(String code) => switch (code) {
  'not_allowed' => 'errNotAllowed'.tr(),
  'session_closed' => 'errSessionClosed'.tr(),
  'session_not_found' => 'errSessionNotFound'.tr(),
  'not_authenticated' => 'errNotAuthenticated'.tr(),
  _ => 'errGenericSession'.tr(),
};
