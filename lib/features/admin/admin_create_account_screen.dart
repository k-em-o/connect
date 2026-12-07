import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/language/app_language.dart';

import '../../core/theme/app_theme.dart';
import '../../shared/widgets/ui_kit.dart';
import 'admin_users_api.dart';
import 'widgets/created_account_card.dart';
import 'widgets/role_label.dart';

class AdminCreateAccountScreen extends StatefulWidget {
  const AdminCreateAccountScreen({super.key});

  @override
  State<AdminCreateAccountScreen> createState() =>
      _AdminCreateAccountScreenState();
}

class _AdminCreateAccountScreenState extends State<AdminCreateAccountScreen> {
  static const roles = ['admin', 'taker', 'student'];

  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _username = TextEditingController();
  final _password = TextEditingController();

  String _role = 'student';
  bool _busy = false;
  bool _obscure = true;
  String? _error;
  CreatedAccount? _created;

  @override
  void dispose() {
    _name.dispose();
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  bool get _isStudent => _role == 'student';

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _busy = true;
      _error = null;
      _created = null;
    });

    try {
      final result = await AdminUsersApi.create(
        fullName: _name.text,
        role: _role,
        username: _isStudent ? null : _username.text,
        studentNumber: _isStudent ? _username.text : null,
        password: _password.text,
      );
      if (!mounted) return;
      setState(() {
        _busy = false;
        _created = result;
        _formKey.currentState?.reset();
        _name.clear();
        _username.clear();
        _password.clear();
      });
    } on AdminApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = _mapError(e.message);
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = e.toString();
      });
    }
  }

  String _mapError(String raw) {
    final m = raw.toLowerCase();
    if (m.contains('already been registered') || m.contains('already exists')) {
      return 'errDuplicateUser'.tr();
    }
    if (m.contains('full_name')) return 'errFullName'.tr();
    if (m.contains('student_number')) return 'errStudentNumber'.tr();
    if (m.contains('invalid role')) return 'errInvalidRole'.tr();
    if (m.contains('invalid username')) return 'errUsernameFormat'.tr();
    if (m.contains('at least 6 characters')) return 'errPasswordShort'.tr();
    if (m.contains('forbidden')) return 'errNotAdmin'.tr();
    if (m.contains('unauthorized')) return 'errInvalidCredentials'.tr();
    return 'errGeneric'.tr();
  }

  @override
  Widget build(BuildContext context) {
    // Follows the app language (see [AppLocale.watch]).
    AppLanguage.watch(context);
    return Scaffold(
      appBar: DarkTopBar(
        title: 'adminCreateAccount'.tr(),
        subtitle: 'adminSection'.tr(),
        showNotifications: false,
        showBack: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16.w),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CardBox(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'selectRole'.tr(),
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 10.h),
                      Row(
                        children: [
                          for (final r in roles) ...[
                            Expanded(
                              child: _roleTile(
                                role: r,
                                icon: switch (r) {
                                  'admin' => Icons.shield_outlined,
                                  'taker' => Icons.co_present,
                                  _ => Icons.badge_outlined,
                                },
                                selected: _role == r,
                                onTap: () => setState(() {
                                  _role = r;
                                  _created = null;
                                  _error = null;
                                }),
                              ),
                            ),
                            if (r != roles.last) SizedBox(width: 8.w),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 12.h),
                CardBox(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppTextField(
                        controller: _name,
                        label: 'newFullName'.tr(),
                        hint: 'newFullNameHint'.tr(),
                        icon: Icons.person_outline,
                        textInputAction: TextInputAction.next,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'errFullName'.tr()
                            : null,
                      ),
                      SizedBox(height: 14.h),
                      AppTextField(
                        controller: _username,
                        label: _isStudent
                            ? 'newStudentNumber'.tr()
                            : 'newUsername'.tr(),
                        hint: _isStudent
                            ? 'newStudentNumberHint'.tr()
                            : 'newUsernameHint'.tr(),
                        icon: _isStudent
                            ? Icons.numbers
                            : Icons.alternate_email,
                        textInputAction: TextInputAction.next,
                        onChanged: (_) => setState(() {}),
                        validator: (v) => _validateIdentifier(v),
                      ),
                      SizedBox(height: 14.h),
                      AppTextField(
                        controller: _password,
                        label: 'newPassword'.tr(),
                        pass: true,
                        onPass: () => setState(() => _obscure = !_obscure),
                        obscure: _obscure,
                        hint: 'newPasswordHint'.tr(),
                        icon: Icons.lock_outline,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _submit(),
                        validator: (v) =>
                            (v != null && v.isNotEmpty && v.length < 6)
                            ? 'errPasswordShort'.tr()
                            : null,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 12.h),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 16.sp,
                        color: AppColors.secondary,
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          '${'loginEmailWillBe'.tr()}: ${_loginPreview()}@connect.com',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: AppColors.onSurfaceVariant,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (_error != null) ...[
                  SizedBox(height: 12.h),
                  MessageBanner(
                    icon: Icons.error_outline,
                    title: 'errTitle'.tr(),
                    body: _error!,
                    foreground: AppColors.error,
                    background: AppColors.errorContainer,
                  ),
                ],
                if (_created != null) ...[
                  SizedBox(height: 12.h),
                  CreatedAccountCard(account: _created!),
                ],
                SizedBox(height: 16.h),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _busy ? null : _submit,
                    child: _busy
                        ? SizedBox(
                            width: 20.w,
                            height: 20.w,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: Colors.white,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.person_add_alt_1, size: 18.sp),
                              SizedBox(width: 8.w),
                              Text(
                                _busy ? 'creating'.tr() : 'createAccount'.tr(),
                              ),
                            ],
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _loginPreview() => _username.text.trim().toLowerCase();

  String? _validateIdentifier(String? v) {
    final value = (v ?? '').trim().toLowerCase();
    if (value.isEmpty) {
      return _isStudent ? 'errStudentNumber'.tr() : 'errUsername'.tr();
    }
    if (!RegExp(r'^[a-z0-9._-]{2,32}$').hasMatch(value)) {
      return 'errUsernameFormat'.tr();
    }
    return null;
  }

  Widget _roleTile({
    required String role,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surfaceLow,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 22.sp,
              color: selected ? Colors.white : AppColors.textSecondary,
            ),
            SizedBox(height: 4.h),
            Text(
              adminRoleLabel(role),
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
