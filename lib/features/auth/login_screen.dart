import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/language/app_language.dart';

import '../../features/auth/providers/auth_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/ui_kit.dart';
import 'widgets/login_header.dart';

/// Sign-in page: username + password. The role comes from the account itself,
/// so the screen no longer asks the user to pick one.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _identifier = TextEditingController();
  final _password = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _busy = false;
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final auth = ref.read(authProvider);
    setState(() {
      _busy = true;
      _error = null;
    });

    final ok = await auth.signIn(_identifier.text, _password.text);
    if (!mounted) return;

    if (!ok) {
      setState(() {
        _busy = false;
        _error = _mapError(auth.error);
      });
      return;
    }
    // Success: the router redirects once auth.profile is available.
  }

  String _mapError(String? code) => switch (code) {
    'account_disabled' => 'errAccountDisabled'.tr(),
    'profile_unavailable' => 'errProfileUnavailable'.tr(),
    'empty_credentials' => 'errEmptyCredentials'.tr(),
    _ => 'errInvalidCredentials'.tr(),
  };

  @override
  Widget build(BuildContext context) {
    // Follows the app language (see [AppLocale.watch]).
    AppLanguage.watch(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16.w),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const LoginHeader(),
                SizedBox(height: 26.h),
                AppTextField(
                  controller: _identifier,
                  label: 'loginUsername'.tr(),
                  hint: 'loginUsernameHint'.tr(),
                  icon: Icons.badge_outlined,
                  textInputAction: TextInputAction.next,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'errUsername'.tr()
                      : null,
                ),
                SizedBox(height: 12.h),
                AppTextField(
                  controller: _password,
                  label: 'loginPassword'.tr(),
                  pass: true,
                  onPass: () => setState(() => _obscure = !_obscure),
                  icon: Icons.lock_outline,
                  obscure: _obscure,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _signIn(),
                  validator: (v) => (v == null || v.isEmpty)
                      ? 'errInvalidCredentials'.tr()
                      : null,
                ),
                if (_error != null) ...[
                  SizedBox(height: 12.h),
                  _ErrorBanner(message: _error!),
                ],
                SizedBox(height: 14.h),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _busy ? null : _signIn,
                    child: _busy
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: Colors.white,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('signIn'.tr()),
                              SizedBox(width: 8.w),
                              const Icon(Icons.arrow_forward),
                            ],
                          ),
                  ),
                ),
                SizedBox(height: 12.h),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'secureNote'.tr(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: AppColors.onSurfaceVariant,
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
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: AppColors.errorContainer,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.error_outline,
            size: 18.sp,
            color: AppColors.onErrorContainer,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 12.sp,
                height: 1.3,
                color: AppColors.onErrorContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
