import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../../../core/language/app_language.dart';

import '../../../core/auth/auth_scope.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/ui_kit.dart';
import '../../sessions/models.dart';
import '../../sessions/session_errors.dart';
import '../../sessions/sessions_repository.dart';

/// Bottom sheet the taker uses to open a new attendance session.
///
/// A day can hold several sessions: every start creates a new one and the
/// server closes whatever was still open. Lets the taker name the session, add
/// details and set the taker name.
/// Returns the opened [AttendanceSession], or null if dismissed.
Future<AttendanceSession?> showCreateSessionSheet(BuildContext context) {
  return showModalBottomSheet<AttendanceSession>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
    ),
    builder: (_) => const _CreateSessionSheet(),
  );
}

class _CreateSessionSheet extends StatefulWidget {
  const _CreateSessionSheet();

  @override
  State<_CreateSessionSheet> createState() => _CreateSessionSheetState();
}

class _CreateSessionSheetState extends State<_CreateSessionSheet> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _details = TextEditingController();
  final _taker = TextEditingController();

  bool _prefilled = false;
  bool _loading = true;
  bool _submitting = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_prefilled) return;
    _prefilled = true;
    _taker.text = AuthScope.of(context).profile?.fullName ?? '';
    _prefill();
  }

  @override
  void dispose() {
    _name.dispose();
    _details.dispose();
    _taker.dispose();
    super.dispose();
  }

  /// Pre-fills the form with today's session when one already exists.
  Future<void> _prefill() async {
    try {
      final s = await SessionsRepository.todayStats();
      if (!mounted) return;
      setState(() {
        _name.text = s.title ?? '';
        _details.text = s.details ?? '';
        if ((s.takerName ?? '').isNotEmpty) _taker.text = s.takerName!;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  Future<void> _submit() async {
    if (_submitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _submitting = true);
    try {
      final session = await SessionsRepository.startSession(
        title: _name.text,
        details: _details.text,
        takerName: _taker.text,
      );
      if (!mounted) return;
      Navigator.of(context).pop(session);
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      final msg = e is SessionsException
          ? sessionErrorText(e.message)
          : 'errGenericSession'.tr();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  @override
  Widget build(BuildContext context) {
    AppLanguage.watch(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 24.h),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 44.w,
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
                    Container(
                      width: 40.w,
                      height: 40.w,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Icon(
                        Icons.play_circle_outline,
                        color: Colors.white,
                        size: 22.sp,
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Text(
                        'createSessionTitle'.tr(),
                        style: TextStyle(
                          fontSize: 19.sp,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                Text(
                  'newSessionHint'.tr(),
                  style: TextStyle(
                    fontSize: 12.sp,
                    height: 1.4,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                SizedBox(height: 16.h),
                Skeletonizer(
                  enabled: _loading,
                  child: IgnorePointer(
                    ignoring: _loading,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppTextField(
                          controller: _name,
                          label: 'sessionNameLabel'.tr(),
                          hint: 'sessionNameHint'.tr(),
                          icon: Icons.title,
                          textInputAction: TextInputAction.next,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'sessionNameRequired'.tr()
                              : null,
                        ),
                        SizedBox(height: 14.h),
                        AppTextField(
                          controller: _details,
                          label: 'sessionDetailsLabel'.tr(),
                          hint: 'sessionDetailsHint'.tr(),
                          icon: Icons.notes_outlined,
                          textInputAction: TextInputAction.next,
                        ),
                        SizedBox(height: 14.h),
                        AppTextField(
                          controller: _taker,
                          label: 'takerNameLabel'.tr(),
                          hint: 'takerNameHint'.tr(),
                          icon: Icons.person_outline,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _submit(),
                        ),
                        SizedBox(height: 20.h),
                        SizedBox(
                          height: 52.h,
                          child: FilledButton(
                            onPressed: _submitting ? null : _submit,
                            child: Text(
                              _submitting
                                  ? 'creatingSession'.tr()
                                  : 'createSession'.tr(),
                            ),
                          ),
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
}
