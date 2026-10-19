import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/i18n/app_locale.dart';

import '../../core/auth/auth_scope.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/ui_kit.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _busy = false;
  bool _obscure = true;
  bool _obscure_2 = true;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final auth = AuthScope.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });

    final ok = await auth.changePassword(_password.text);
    if (!mounted) return;

    setState(() {
      _busy = false;
      if (!ok) _error = _mapError(auth.error);
    });
  }

  String _mapError(String? code) {
    if (code != null && code.contains('at least 6 characters')) {
      return 'errPasswordShort'.tr();
    }
    return 'errGeneric'.tr();
  }

  @override
  Widget build(BuildContext context) {
    // Follows the app language (see [AppLocale.watch]).
    AppLocale.watch(context);
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(16.w),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: LogoutButton(color: AppColors.primary),
                  ),
                  SizedBox(height: 24.h),
                  Container(
                    width: 64.w,
                    height: 64.w,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: Icon(
                      Icons.lock_reset,
                      size: 32.sp,
                      color: AppColors.primary,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    'changePasswordRequired'.tr(),
                    style: TextStyle(
                      fontSize: 22.sp,
                      fontWeight: FontWeight.w800,
                      height: 1.35,
                    ),
                  ),
                  SizedBox(height: 20.h),
                  AppTextField(
                    controller: _password,
                    label: 'newPasswordPlain'.tr(),
                    pass: true,
                    onPass: () => setState(() => _obscure = !_obscure),
                    icon: Icons.lock_outline,
                    obscure: _obscure,
                    textInputAction: TextInputAction.next,
                    validator: (v) => (v == null || v.isEmpty)
                        ? 'errPasswordShort'.tr()
                        : (v.length < 6 ? 'errPasswordShort'.tr() : null),
                  ),
                  SizedBox(height: 14.h),
                  AppTextField(
                    controller: _confirm,
                    label: 'newPasswordConfirm'.tr(),
                    icon: Icons.lock_outline,
                    pass: true,
                    onPass: () => setState(() => _obscure_2 = !_obscure_2),
                    obscure: _obscure_2,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submit(),
                    validator: (v) =>
                        v == _password.text ? null : 'passwordsDontMatch'.tr(),
                  ),
                  SizedBox(height: 4.h),
                  if (_error != null) ...[
                    SizedBox(height: 12.h),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(12.w),
                      decoration: BoxDecoration(
                        color: AppColors.errorContainer,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Text(
                        _error!,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: AppColors.onErrorContainer,
                        ),
                      ),
                    ),
                  ],
                  SizedBox(height: 20.h),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _busy ? null : _submit,
                      child: _busy
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: Colors.white,
                              ),
                            )
                          : Text('changePassword'.tr()),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
