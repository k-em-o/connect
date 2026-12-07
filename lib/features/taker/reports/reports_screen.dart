import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/language/app_language.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/csv_file.dart';
import '../../../shared/date_format.dart';
import '../../../shared/widgets/ui_kit.dart';
import '../../sessions/models.dart';
import '../../sessions/sessions_repository.dart';
import 'widgets/report_cards.dart';
import 'widgets/report_range_bar.dart';

/// Taker reports: everything below is aggregated from the real database
/// (`sessions`, `attendance_records` and the `get_attendance_report` RPC).
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  static const _ranges = [7, 30, 180];

  int _range = 0;
  List<SessionSummary> _sessions = const [];
  List<ReportRow> _students = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final days = _ranges[_range];
    final to = DateTime.now();
    final from = startOfDay(to).subtract(Duration(days: days - 1));
    try {
      final sessions = await SessionsRepository.recentSessions(
        days: days,
        limit: 365,
      );
      final students = await SessionsRepository.attendanceReport(from, to);
      if (!mounted) return;
      setState(() {
        _sessions = sessions;
        _students = students;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'generic';
      });
    }
  }

  void _selectRange(int i) {
    if (i == _range) return;
    setState(() => _range = i);
    _load();
  }

  int get _checkIns => _sessions.fold<int>(0, (sum, s) => sum + s.present);

  /// Fair rate: check-ins over each student's *eligible* session slots — a
  /// session that started before the student's account existed is not counted
  /// against them, so a fresh account cannot drag the rate down.
  double get _rate {
    var slots = 0;
    var attended = 0;
    for (final s in _students) {
      slots += s.totalSessions;
      attended += s.presentCount;
    }
    if (slots == 0) return 0;
    return (attended / slots).clamp(0.0, 1.0);
  }

  int get _atRisk =>
      _students.where((s) => s.totalSessions > 0 && s.percentage < 85).length;

  /// Downloads the report as a real `.csv` file (share sheet → Files/Drive/…).
  Future<void> _export() async {
    final to = DateTime.now();
    final from = startOfDay(to).subtract(Duration(days: _ranges[_range] - 1));
    final rows = <List<String>>[
      [
        'csvName'.tr(),
        'csvUsername'.tr(),
        'present'.tr(),
        'csvSessions'.tr(),
        'csvPercentage'.tr(),
      ],
      for (final s in _students)
        [
          s.fullName,
          s.username,
          '${s.presentCount}',
          '${s.totalSessions}',
          s.percentage.toStringAsFixed(1),
        ],
    ];
    try {
      await shareCsvFile(
        fileName: 'connect_report_${isoDate(from)}_${isoDate(to)}.csv',
        rows: rows,
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('exportFailed'.tr())));
    }
  }

  String get _rangeLabel {
    final to = DateTime.now();
    final from = startOfDay(to).subtract(Duration(days: _ranges[_range] - 1));
    return '${formatShortDate(from)} — ${formatShortDate(to)}';
  }

  @override
  Widget build(BuildContext context) {
    // Follows the app language (see [AppLocale.watch]).
    AppLanguage.watch(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: DarkTopBar(
        title: 'reports'.tr(),
        subtitle: 'takerAccess'.tr(),
        actions: [
          IconButton(
            onPressed: _students.isEmpty ? null : _export,
            icon: const Icon(Icons.file_download_outlined, color: Colors.white),
            tooltip: 'downloadFile'.tr(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.all(16.w),
          children: [
            ReportRangeBar(index: _range, onChanged: _selectRange),
            SizedBox(height: 12.h),
            if (_error != null && _sessions.isEmpty && _students.isEmpty)
              EmptyState(
                icon: Icons.error_outline,
                title: 'loadFailed'.tr(),
                danger: true,
                action: FilledButton(
                  onPressed: _load,
                  child: Text('scanAgain'.tr()),
                ),
              )
            else ...[
              ReportSummaryCard(
                rate: _rate,
                sessionsHeld: _sessions.length,
                checkIns: _checkIns,
                studentCount: _students.length,
                atRisk: _atRisk,
                rangeLabel: _rangeLabel,
                loading: _loading,
              ),
              SizedBox(height: 12.h),
              ReportSessionsList(
                rows: _sessions,
                rosterSize: _students.length,
                loading: _loading,
              ),
              SizedBox(height: 12.h),
              StudentPerformanceList(rows: _students, loading: _loading),
            ],
            SizedBox(height: 16.h),
          ],
        ),
      ),
    );
  }
}
