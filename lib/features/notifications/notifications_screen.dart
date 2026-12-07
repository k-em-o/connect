import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../../core/language/app_language.dart';

import '../../core/auth/auth_scope.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/ui_kit.dart';
import 'notifications_repository.dart';
import 'widgets/notification_card.dart';

/// In-app notification feed. Nothing is persisted server-side — the list is
/// derived from today's session / the student's own attendance at read time.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<NotificationEvent> _events = const [];
  bool _loading = true;
  bool _failed = false;
  String? _role;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final role = AuthScope.of(context).role;
    if (role != null && role != _role) {
      _role = role;
      _load(role);
    }
  }

  Future<void> _load(String role) async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final events = await NotificationsRepository.load(role: role);
      if (!mounted) return;
      setState(() {
        _events = events;
        _loading = false;
      });
      await NotificationsRepository.markAllRead();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Follows the app language (see [AppLocale.watch]).
    AppLanguage.watch(context);
    final subtitle = switch (_role) {
      'admin' => 'adminSection'.tr(),
      'taker' => 'takerAccess'.tr(),
      _ => 'studentAccess'.tr(),
    };
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: DarkTopBar(
        title: 'notifications'.tr(),
        subtitle: subtitle,
        showBack: true,
        showNotifications: false,
      ),
      body: RefreshIndicator(
        onRefresh: () => _load(_role ?? 'student'),
        child: _body(),
      ),
    );
  }

  Widget _body() {
    if (_loading) return const _FeedSkeleton();

    if (_failed) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: 60.h),
          EmptyState(
            icon: Icons.cloud_off_outlined,
            title: 'loadFailed'.tr(),
            danger: true,
            action: FilledButton(
              onPressed: () => _load(_role ?? 'student'),
              child: Text('scanAgain'.tr()),
            ),
          ),
        ],
      );
    }

    if (_events.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: 40.h),
          EmptyState(
            icon: Icons.inbox_outlined,
            title: 'notificationsEmpty'.tr(),
            subtitle: 'notificationsEmptySub'.tr(),
          ),
        ],
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.all(16.w),
      itemCount: _events.length,
      separatorBuilder: (_, _) => SizedBox(height: 10.h),
      itemBuilder: (_, i) => NotificationCard(event: _events[i]),
    );
  }
}

/// Three placeholder cards while the feed loads.
class _FeedSkeleton extends StatelessWidget {
  const _FeedSkeleton();

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(16.w),
        children: const [
          _FeedSkeletonCard(),
          SizedBox(height: 10),
          _FeedSkeletonCard(),
          SizedBox(height: 10),
          _FeedSkeletonCard(),
        ],
      ),
    );
  }
}

class _FeedSkeletonCard extends StatelessWidget {
  const _FeedSkeletonCard();

  @override
  Widget build(BuildContext context) {
    return CardBox(
      padding: 14.w,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38.w,
            height: 38.w,
            decoration: BoxDecoration(
              color: AppColors.surfaceHigh,
              borderRadius: BorderRadius.circular(11.r),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Attendance recorded',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  'You checked in on 18 Oct.',
                  style: TextStyle(fontSize: 12.5.sp),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
