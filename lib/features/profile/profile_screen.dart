import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/language/app_language.dart';

import '../../core/auth/auth_scope.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/ui_kit.dart';
import 'profile_repository.dart';
import 'widgets/change_password_dialog.dart';
import 'widgets/language_tile.dart';

/// Profile page — available to every role. Shows the read-only identity fields,
/// lets the user rename themselves, change their password and sign out.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _name = TextEditingController();
  bool _initialised = false;
  bool _saving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialised) {
      _name.text = AuthScope.of(context).profile?.fullName ?? '';
      _initialised = true;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final auth = AuthScope.of(context);
    FocusScope.of(context).unfocus();

    final name = _name.text.trim();
    if (name.length < 2) {
      _snack('nameRequired'.tr(), error: true);
      return;
    }
    if (name == (auth.profile?.fullName ?? '')) return;

    setState(() => _saving = true);
    try {
      await ProfileRepository.updateMyName(name);
      await auth.refreshProfile();
      if (!mounted) return;
      _snack('profileSaved'.tr());
    } catch (_) {
      if (!mounted) return;
      _snack('errGeneric'.tr(), error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _snack(String message, {bool error = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: error ? AppColors.error : AppColors.successText,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  String _roleLabel(String? role) => switch (role) {
    'admin' => 'roleAdmin'.tr(),
    'taker' => 'roleTaker'.tr(),
    _ => 'roleStudent'.tr(),
  };

  @override
  Widget build(BuildContext context) {
    // Follows the app language (see [AppLocale.watch]).
    AppLanguage.watch(context);
    final auth = AuthScope.of(context);
    final profile = auth.profile;
    final role = profile?.role;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: DarkTopBar(
        title: 'profile'.tr(),
        subtitle: 'profileSub'.tr(),
        showBack: true,
        showProfile: false,
        showNotifications: role == 'admin' ? false : true,
      ),
      body: ListView(
        padding: EdgeInsets.all(16.w),
        children: [
          _IdentityCard(
            name: profile?.fullName ?? '',
            username: profile?.username ?? '',
            roleLabel: _roleLabel(role),
          ),
          SizedBox(height: 16.h),
          _sectionTitle('personalInfo'.tr()),
          SizedBox(height: 8.h),
          CardBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppTextField(
                  controller: _name,
                  label: 'fullNameLabel'.tr(),
                  hint: 'fullNameHint'.tr(),
                  icon: Icons.badge_outlined,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _save(),
                ),
                SizedBox(height: 14.h),
                ReadOnlyField(
                  label: 'loginIdLabel'.tr(),
                  value: profile?.username ?? '-',
                  icon: Icons.alternate_email,
                ),
                ReadOnlyField(
                  label: 'roleLabel'.tr(),
                  value: _roleLabel(role),
                  icon: Icons.verified_user_outlined,
                ),
                if (role == 'student')
                  ReadOnlyField(
                    label: 'studentNumberLabel'.tr(),
                    value: profile?.studentNumber ?? '-',
                    icon: Icons.numbers_outlined,
                  ),
                SizedBox(height: 16.h),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _saving ? null : _save,
                    child: _saving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: Colors.white,
                            ),
                          )
                        : Text('saveChanges'.tr()),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16.h),
          _sectionTitle('security'.tr()),
          SizedBox(height: 8.h),
          CardBox(
            padding: 6.w,
            child: Material(
              color: Colors.transparent,
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(Icons.lock_outline, color: AppColors.primary),
                    title: Text(
                      'changePasswordAction'.tr(),
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    trailing: Icon(
                      Icons.chevron_right,
                      color: AppColors.outlineVariant,
                    ),
                    onTap: () => showDialog<void>(
                      context: context,
                      builder: (_) => const ChangePasswordDialog(),
                    ),
                  ),
                  Divider(height: 1, color: AppColors.surfaceHigh),
                  ListTile(
                    leading: Icon(
                      profile?.isActive == false
                          ? Icons.block
                          : Icons.check_circle_outline,
                      color: profile?.isActive == false
                          ? AppColors.danger
                          : AppColors.success,
                    ),
                    title: Text(
                      '${'accountStatus'.tr()}: '
                      '${profile?.isActive == false ? 'accountDisabled'.tr() : 'accountActive'.tr()}',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 16.h),
          _sectionTitle('languageLabel'.tr()),
          SizedBox(height: 8.h),
          const LanguageTile(),
          SizedBox(height: 16.h),
          _sectionTitle('accountSection'.tr()),
          SizedBox(height: 8.h),
          const SignOutTile(),
          SizedBox(height: 24.h),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) => Text(
    text,
    style: TextStyle(
      fontSize: 11.sp,
      letterSpacing: 1.1,
      fontWeight: FontWeight.w800,
      color: AppColors.textSecondary,
    ),
  );
}

class _IdentityCard extends StatelessWidget {
  const _IdentityCard({
    required this.name,
    required this.username,
    required this.roleLabel,
  });

  final String name;
  final String username;
  final String roleLabel;

  @override
  Widget build(BuildContext context) {
    return CardBox(
      child: Row(
        children: [
          InitialsAvatar(name.isEmpty ? '?' : name, size: 58, photo: true),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name.isEmpty ? '-' : name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  username.isEmpty ? '-' : username,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5.sp,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                SizedBox(height: 8.h),
                Pill(roleLabel, PillKind.info),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
