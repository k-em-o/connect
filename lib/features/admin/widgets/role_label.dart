import 'package:easy_localization/easy_localization.dart';

/// Localized label for one of the three account roles.
String adminRoleLabel(String role) => switch (role) {
  'admin' => 'roleAdmin'.tr(),
  'taker' => 'roleTaker'.tr(),
  _ => 'roleStudent'.tr(),
};
