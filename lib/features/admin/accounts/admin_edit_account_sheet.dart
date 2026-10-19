import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/i18n/app_locale.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/ui_kit.dart';
import 'admin_users_api.dart';
import 'widgets/role_label.dart';

/// Opens the account editor as a bottom sheet. Resolves to `true` when the
/// account was actually saved (so the caller can refresh its list).
Future<bool> showEditAccountSheet(
  BuildContext context, {
  required Account account,
  required bool isSelf,
}) async {
  final changed = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _EditAccountSheet(account: account, isSelf: isSelf),
  );
  return changed ?? false;
}

class _EditAccountSheet extends StatefulWidget {
  const _EditAccountSheet({required this.account, required this.isSelf});
  final Account account;
  final bool isSelf;

  @override
  State<_EditAccountSheet> createState() => _EditAccountSheetState();
}

class _EditAccountSheetState extends State<_EditAccountSheet> {
  late final TextEditingController _name;
  late final TextEditingController _number;
  late String _role;
  late bool _active;

  bool _busy = false;
  bool _resetting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.account.fullName);
    _number = TextEditingController(text: widget.account.studentNumber ?? '');
    _role = widget.account.role;
    _active = widget.account.isActive;
  }

  @override
  void dispose() {
    _name.dispose();
    _number.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();

    if (_name.text.trim().length < 2) {
      setState(() => _error = 'errFullName'.tr());
      return;
    }
    if (_role == 'student' &&
        _number.text.trim().isEmpty &&
        (widget.account.studentNumber ?? '').isEmpty) {
      setState(() => _error = 'studentNumberNeeded'.tr());
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await AdminUsersApi.update(
        userId: widget.account.id,
        fullName: _name.text,
        role: _role,
        studentNumber: _role == 'student' ? _number.text : null,
      );
      if (_active != widget.account.isActive) {
        await AdminUsersApi.setActive(widget.account.id, _active);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('accountUpdated'.tr()),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.successText,
        ),
      );
      Navigator.of(context).pop(true);
    } on AdminApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = _mapError(e.message);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = 'errGeneric'.tr();
      });
    }
  }

  Future<void> _resetPassword() async {
    setState(() {
      _resetting = true;
      _error = null;
    });
    try {
      final password = await AdminUsersApi.resetPassword(widget.account.id);
      if (!mounted) return;
      setState(() => _resetting = false);
      await _showPassword(password);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _resetting = false;
        _error = e is AdminApiException
            ? _mapError(e.message)
            : 'errGeneric'.tr();
      });
    }
  }

  Future<void> _showPassword(String password) async {
    final login = '${widget.account.username}@connect.com';
    await showDialog<void>(
      context: context,
      builder: (dctx) => AlertDialog(
        title: Text('passwordResetDone'.tr()),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${'loginIdLabel'.tr()}: $login',
              style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 6.h),
            Text(
              'newPasswordIs'.tr(namedArgs: {'password': password}),
              style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w800),
            ),
            SizedBox(height: 8.h),
            Text(
              'credentialsShownOnce'.tr(),
              style: TextStyle(fontSize: 11.sp, color: AppColors.warningText),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: '$login\n$password'));
              if (dctx.mounted) Navigator.of(dctx).pop();
            },
            child: Text('copyCredentials'.tr()),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dctx).pop(),
            child: Text('cancel'.tr()),
          ),
        ],
      ),
    );
  }

  String _mapError(String raw) {
    final m = raw.toLowerCase();
    if (m.contains('cannot_edit_self')) return 'cannotEditSelf'.tr();
    if (m.contains('student_number_required')) return 'studentNumberNeeded'.tr();
    if (m.contains('invalid_name')) return 'errFullName'.tr();
    if (m.contains('invalid_role')) return 'errInvalidRole'.tr();
    if (m.contains('not allowed') || m.contains('forbidden')) {
      return 'errNotAdmin'.tr();
    }
    return 'errGeneric'.tr();
  }

  @override
  Widget build(BuildContext context) {
    AppLocale.watch(context);
    return Material(
      color: AppColors.surfaceLow,
      borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: EdgeInsets.only(
          left: 16.w,
          right: 16.w,
          top: 14.h,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20.h,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: AppColors.outlineVariant,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              SizedBox(height: 14.h),
              Row(
                children: [
                  InitialsAvatar(widget.account.fullName, size: 40),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Text(
                      'editAccount'.tr(),
                      style: TextStyle(
                        fontSize: 17.sp,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              AppTextField(
                controller: _name,
                label: 'fullNameLabel'.tr(),
                hint: 'fullNameHint'.tr(),
                icon: Icons.person_outline,
                textInputAction: TextInputAction.next,
              ),
              SizedBox(height: 14.h),
              Text(
                'roleLabel'.tr(),
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 8.h),
              Row(
                children: [
                  for (final r in const ['admin', 'taker', 'student']) ...[
                    Expanded(child: _roleTile(r)),
                    if (r != 'student') SizedBox(width: 8.w),
                  ],
                ],
              ),
              if (_role == 'student') ...[
                SizedBox(height: 14.h),
                AppTextField(
                  controller: _number,
                  label: 'studentNumberLabel'.tr(),
                  icon: Icons.numbers_outlined,
                  textInputAction: TextInputAction.done,
                ),
              ],
              SizedBox(height: 8.h),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeThumbColor: AppColors.primary,
                value: _active,
                onChanged: widget.isSelf
                    ? null
                    : (v) => setState(() => _active = v),
                title: Text(
                  'accountActiveToggle'.tr(),
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: Text(
                  widget.isSelf
                      ? 'cannotEditSelf'.tr()
                      : 'accountActiveToggleSub'.tr(),
                  style: TextStyle(
                    fontSize: 11.5.sp,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              if (_error != null) ...[
                SizedBox(height: 4.h),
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
              SizedBox(height: 14.h),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _busy ? null : _save,
                  child: _busy
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            color: Colors.white,
                          ),
                        )
                      : Text('saveAccount'.tr()),
                ),
              ),
              SizedBox(height: 8.h),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _resetting ? null : _resetPassword,
                  icon: _resetting
                      ? SizedBox(
                          width: 16.w,
                          height: 16.w,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.primary,
                          ),
                        )
                      : const Icon(Icons.lock_reset, size: 18),
                  label: Text(
                    'resetPasswordFor'.tr(),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _roleTile(String role) {
    final selected = _role == role;
    final icon = switch (role) {
      'admin' => Icons.shield_outlined,
      'taker' => Icons.co_present,
      _ => Icons.badge_outlined,
    };
    return GestureDetector(
      onTap: () => setState(() {
        _role = role;
        _error = null;
      }),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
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
