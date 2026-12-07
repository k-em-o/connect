import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../../core/language/app_language.dart';

import '../../core/auth/auth_scope.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/ui_kit.dart';
import 'admin_edit_account_sheet.dart';
import 'admin_users_api.dart';
import 'widgets/account_tile.dart';
import 'widgets/role_label.dart';

/// Admin home: every account in the system, searchable, openable for editing.
class AdminAccountsListScreen extends StatefulWidget {
  const AdminAccountsListScreen({super.key});

  @override
  State<AdminAccountsListScreen> createState() =>
      _AdminAccountsListScreenState();
}

class _AdminAccountsListScreenState extends State<AdminAccountsListScreen> {
  static const _roles = ['all', 'student', 'taker', 'admin'];

  final _search = TextEditingController();

  List<Account> _all = const [];
  bool _loading = true;
  bool _failed = false;
  String _query = '';
  String _role = 'all';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load({bool quiet = false}) async {
    setState(() {
      // A quiet reload keeps the current rows on screen. In particular it must
      // not turn a failed background refresh into the full-page error state,
      // because the edit already succeeded and was applied optimistically.
      if (!quiet) {
        _loading = true;
        _failed = false;
      }
    });
    try {
      final rows = await AdminUsersApi.list();
      if (!mounted) return;
      setState(() {
        _all = rows;
        _loading = false;
        _failed = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        if (!quiet) _failed = true;
      });
    }
  }

  List<Account> get _filtered {
    final q = _query.trim().toLowerCase();
    return _all.where((a) {
      if (_role != 'all' && a.role != _role) return false;
      if (q.isEmpty) return true;
      return a.fullName.toLowerCase().contains(q) ||
          a.username.toLowerCase().contains(q) ||
          (a.studentNumber ?? '').toLowerCase().contains(q);
    }).toList();
  }

  Future<void> _create() async {
    await context.push('/admin/accounts/new');
    if (mounted) _load();
  }

  Future<void> _edit(Account account) async {
    final myId = AuthScope.of(context).profile?.id;
    final result = await showEditAccountSheet(
      context,
      account: account,
      isSelf: account.id == myId,
    );
    if (result == null || !mounted) return;

    if (result.deleted) {
      // Remove the row immediately; the quiet reload reconciles in the
      // background and keeps this state if it fails.
      setState(() {
        _all = [
          for (final a in _all)
            if (a.id != result.account.id) a,
        ];
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('accountDeleted'.tr()),
          behavior: SnackBarBehavior.floating,
        ),
      );
      await _load(quiet: true);
      return;
    }

    final updated = result.account;

    // Show the RPC's row immediately, then reconcile with the server without
    // flashing the skeleton over the list.
    setState(() {
      _all = [
        for (final a in _all)
          if (a.id == updated.id) updated else a,
      ];
    });
    // A self-rename must also refresh the cached AuthScope profile used by the
    // profile page and the dashboard greeting. Apply the server row locally
    // (the RPC already saved it) instead of a network refresh that could sign
    // the admin out on a blip.
    if (account.id == myId) {
      AuthScope.of(context).updateCachedFullName(updated.fullName);
    }
    await _load(quiet: true);
  }

  @override
  Widget build(BuildContext context) {
    // Follows the app language (see [AppLocale.watch]).
    AppLanguage.watch(context);
    final rows = _filtered;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: DarkTopBar(
        title: 'adminAccounts'.tr(),
        subtitle: 'adminSection'.tr(),
        showNotifications: false,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _create,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add_alt_1),
        label: Text('newAccount'.tr()),
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 8.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 10.w),
                  child: TextField(
                    controller: _search,
                    onChanged: (v) => setState(() => _query = v),
                    style: TextStyle(color: AppColors.onSurface),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      icon: const Icon(
                        Icons.search,
                        color: AppColors.secondary,
                      ),
                      hintText: 'searchAccountsHint'.tr(),
                      hintStyle: const TextStyle(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 10.h),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final r in _roles) ...[
                        _filterChip(r),
                        SizedBox(width: 8.w),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Row(
              children: [
                Text(
                  'accountsCount'.tr(namedArgs: {'count': '${rows.length}'}),
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: _list(rows)),
        ],
      ),
    );
  }

  Widget _list(List<Account> rows) {
    if (_failed) {
      return EmptyState(
        icon: Icons.cloud_off_outlined,
        title: 'loadFailed'.tr(),
        danger: true,
        action: FilledButton(onPressed: _load, child: Text('scanAgain'.tr())),
      );
    }
    if (!_loading && rows.isEmpty) {
      return EmptyState(
        icon: Icons.person_search_outlined,
        title: 'noAccountsFound'.tr(),
      );
    }

    final items = _loading ? _stubAccounts() : rows;
    return RefreshIndicator(
      onRefresh: _load,
      child: Skeletonizer(
        enabled: _loading,
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 96.h),
          itemCount: items.length,
          separatorBuilder: (_, _) => SizedBox(height: 10.h),
          itemBuilder: (_, i) => AccountTile(
            account: items[i],
            onTap: _loading ? () {} : () => _edit(items[i]),
          ),
        ),
      ),
    );
  }

  /// Six rows of fake accounts so the skeleton matches the real list.
  List<Account> _stubAccounts() => List.generate(
    6,
    (i) => Account(
      id: 'stub-$i',
      fullName: 'Student Name',
      username: 'STU-00000',
      role: 'student',
      isActive: true,
      mustChangePassword: false,
      studentNumber: 'STU-00000',
    ),
  );

  Widget _filterChip(String role) {
    final selected = _role == role;
    final label = role == 'all' ? 'allLabel'.tr() : adminRoleLabel(role);
    return GestureDetector(
      onTap: () => setState(() => _role = role),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 7.h),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surfaceHigh,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppColors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
