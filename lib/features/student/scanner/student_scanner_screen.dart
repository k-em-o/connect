import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../../core/language/app_language.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/date_format.dart';
import '../../../shared/widgets/ui_kit.dart';
import '../../sessions/models.dart';
import '../../sessions/session_errors.dart';
import '../../sessions/sessions_repository.dart';
import 'widgets/recent_checkins_card.dart';
import 'widgets/scan_session_card.dart';
import 'widgets/scanner_frame.dart';

/// Student check-in page.
///
/// The camera is **off** when the page opens (the frame is a big "start
/// scanning" button); it goes live only after the student taps it, and turns
/// into the success panel as soon as the taker's rotating QR is accepted.
class StudentScannerScreen extends StatefulWidget {
  const StudentScannerScreen({super.key});

  @override
  State<StudentScannerScreen> createState() => _StudentScannerScreenState();
}

class _StudentScannerScreenState extends State<StudentScannerScreen> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    formats: const [BarcodeFormat.qrCode],
    autoStart: false,
  );

  AttendanceSession? _session;
  bool _loadingSession = true;
  List<MyDay> _recent = const [];
  bool _loadingRecent = true;
  bool _checkedInToday = false;

  MarkResult? _result;
  String? _hint;
  bool _processing = false;
  bool _paused = false;
  bool _torchOn = false;
  Timer? _hintTimer;

  bool get _live => _result == null && _started;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _hintTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    await Future.wait([_loadSession(), _loadRecent()]);
  }

  Future<void> _loadSession() async {
    try {
      final session = await SessionsRepository.todaysSession();
      if (!mounted) return;
      setState(() {
        _session = session;
        _loadingSession = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingSession = false);
    }
  }

  Future<void> _loadRecent() async {
    try {
      final today = DateTime.now();
      final day = startOfDay(today);
      final list = await SessionsRepository.myAttendance(
        day.subtract(const Duration(days: 29)),
        today,
      );
      if (!mounted) return;
      setState(() {
        _checkedInToday = list.any(
          (d) =>
              d.attended &&
              d.sessionDate != null &&
              !d.sessionDate!.isBefore(day),
        );
        _recent = list.where((d) => d.attended).take(3).toList();
        _loadingRecent = false;
      });
    } catch (_) {
      if (!mounted) return;
      // Best effort — the list is decoration, not core.
      setState(() => _loadingRecent = false);
    }
  }

  void _showHint(String text) {
    _hintTimer?.cancel();
    setState(() => _hint = text);
    _hintTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _hint = null);
    });
  }

  // ----- camera lifecycle -------------------------------------------------

  Future<void> _startCamera() async {
    setState(() {
      _started = true;
      _paused = false;
      _hint = null;
    });
    try {
      await _controller.start();
    } catch (_) {
      if (!mounted) return;
      setState(() => _started = false);
      _showHint('scanInstruction'.tr());
    }
  }

  Future<void> _stopCamera() async {
    try {
      await _controller.stop();
    } catch (_) {
      // camera already gone
    }
    if (!mounted) return;
    setState(() {
      _started = false;
      _paused = false;
      _torchOn = false;
    });
  }

  Future<void> _togglePause() async {
    try {
      if (_paused) {
        await _controller.start();
      } else {
        await _controller.pause();
      }
    } catch (_) {
      return;
    }
    if (mounted) setState(() => _paused = !_paused);
  }

  Future<void> _toggleTorch() async {
    try {
      await _controller.toggleTorch();
      if (mounted) setState(() => _torchOn = !_torchOn);
    } catch (_) {
      // torch unsupported on this device
    }
  }

  Future<void> _scanAgain() async {
    setState(() {
      _result = null;
      _processing = false;
      _hint = null;
    });
    await _startCamera();
  }

  // ----- detection --------------------------------------------------------

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_processing || _result != null) return;
    final raw = capture.barcodes
        .map((b) => b.rawValue)
        .firstWhere(
          (v) => v != null && v.trim().isNotEmpty,
          orElse: () => null,
        );
    if (raw == null) return;

    setState(() => _processing = true);
    try {
      final outcome = await SessionsRepository.markAttendance(raw.trim());
      if (!mounted) return;

      if (outcome.success) {
        setState(() {
          _result = outcome;
          _processing = false;
          _started = false;
          _paused = false;
          _torchOn = false;
        });
        await _controller.stop();
        _loadRecent();
      } else {
        setState(() => _processing = false);
        _showHint(_failureText(outcome.status));
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _processing = false);
      _showHint(
        e is SessionsException
            ? sessionErrorText(e.message)
            : 'errGenericSession'.tr(),
      );
    }
  }

  String _failureText(MarkStatus s) => switch (s) {
    MarkStatus.expired => 'scanExpired'.tr(),
    MarkStatus.closed => 'scanClosed'.tr(),
    MarkStatus.invalid => 'scanInvalid'.tr(),
    MarkStatus.forbidden => 'errStudentsOnly'.tr(),
    _ => 'scanMalformed'.tr(),
  };

  @override
  Widget build(BuildContext context) {
    // Follows the app language (see [AppLocale.watch]).
    AppLanguage.watch(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: DarkTopBar(
        title: 'activeScan'.tr(),
        subtitle: 'studentAccess'.tr(),
        actions: [
          IconButton(
            onPressed: () => context.go('/student/history'),
            icon: const Icon(Icons.history, color: Colors.white),
            tooltip: 'navHistory'.tr(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 24.h),
          children: [
            ScanSessionCard(
              session: _session,
              loading: _loadingSession,
              checkedInToday: _checkedInToday,
            ),
            SizedBox(height: 14.h),
            ScannerFrame(
              state: _result != null
                  ? ScannerState.result
                  : (_live ? ScannerState.live : ScannerState.idle),
              controller: _controller,
              onDetect: _onDetect,
              onStart: _startCamera,
              onStop: _stopCamera,
              onTogglePause: _togglePause,
              onToggleTorch: _toggleTorch,
              onScanAgain: _scanAgain,
              result: _result,
              paused: _paused,
              torchOn: _torchOn,
              processing: _processing,
              hint: _hint,
            ),
            SizedBox(height: 16.h),
            RecentCheckinsCard(rows: _recent, loading: _loadingRecent),
          ],
        ),
      ),
    );
  }
}
