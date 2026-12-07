// Data models for the Connect attendance backend (Supabase RPCs & tables).

/// A rotating QR token returned by `rotate_qr_token`.
class QrToken {
  const QrToken({
    required this.token,
    required this.expiresAt,
    required this.validitySeconds,
  });

  final String token;
  final DateTime expiresAt;
  final int validitySeconds;

  factory QrToken.fromRow(Map<String, dynamic> r) => QrToken(
    token: r['token'] as String,
    expiresAt: _dt(r['expires_at']) ?? DateTime.now(),
    validitySeconds: _int(r['validity_seconds']) ?? 10,
  );
}

/// A row of `public.sessions` (one session per day).
class AttendanceSession {
  const AttendanceSession({
    required this.id,
    this.sessionDate,
    required this.status,
    this.startTime,
    this.endTime,
    this.title,
    this.details,
    this.takerName,
  });

  final int id;
  final DateTime? sessionDate;
  final String status; // 'open' | 'closed'
  final DateTime? startTime;
  final DateTime? endTime;
  final String? title;
  final String? details;
  final String? takerName;

  bool get isOpen => status == 'open';

  factory AttendanceSession.fromRow(Map<String, dynamic> r) =>
      AttendanceSession(
        id: _int(r['id']) ?? 0,
        sessionDate: _date(r['session_date']),
        status: r['status'] as String? ?? 'open',
        startTime: _dt(r['start_time']),
        endTime: _dt(r['end_time']),
        title: r['title'] as String?,
        details: r['details'] as String?,
        takerName: r['taker_name'] as String?,
      );
}

/// Today's session snapshot from `get_today_stats`.
class TodayStats {
  const TodayStats({
    this.sessionId,
    required this.status,
    required this.totalStudents,
    required this.present,
    required this.absent,
    this.title,
    this.details,
    this.takerName,
    this.sessionDate,
    this.startTime,
    this.endTime,
  });

  final int? sessionId;
  final String status; // 'open' | 'closed' | 'none'
  final int totalStudents;
  final int present;
  final int absent;
  final String? title;
  final String? details;
  final String? takerName;
  final DateTime? sessionDate;
  final DateTime? startTime;
  final DateTime? endTime;

  bool get hasSession => sessionId != null;
  bool get isOpen => status == 'open';

  factory TodayStats.fromRow(Map<String, dynamic> r) => TodayStats(
    sessionId: _int(r['session_id']),
    status: r['status'] as String? ?? 'none',
    totalStudents: _int(r['total_students']) ?? 0,
    present: _int(r['present']) ?? 0,
    absent: _int(r['absent']) ?? 0,
    title: r['title'] as String?,
    details: r['details'] as String?,
    takerName: r['taker_name'] as String?,
    sessionDate: _date(r['session_date']),
    startTime: _dt(r['start_time']),
    endTime: _dt(r['end_time']),
  );
}

/// A present student from `get_session_attendance`.
class AttendanceEntry {
  const AttendanceEntry({
    required this.studentId,
    required this.fullName,
    required this.username,
    required this.method,
    this.scannedAt,
  });

  final String studentId;
  final String fullName;
  final String username;
  final String method;
  final DateTime? scannedAt;

  factory AttendanceEntry.fromRow(Map<String, dynamic> r) => AttendanceEntry(
    studentId: r['student_id'] as String? ?? '',
    fullName: r['full_name'] as String? ?? '',
    username: r['username'] as String? ?? '',
    method: r['method'] as String? ?? 'qr',
    scannedAt: _dt(r['scanned_at']),
  );
}

/// An absent student from `get_session_absentees`.
class Absentee {
  const Absentee({
    required this.studentId,
    required this.fullName,
    required this.username,
  });

  final String studentId;
  final String fullName;
  final String username;

  factory Absentee.fromRow(Map<String, dynamic> r) => Absentee(
    studentId: r['student_id'] as String? ?? '',
    fullName: r['full_name'] as String? ?? '',
    username: r['username'] as String? ?? '',
  );
}

enum MarkStatus {
  success,
  duplicate,
  invalid,
  expired,
  closed,
  forbidden,
  error,
}

/// Result of `mark_attendance`.
class MarkResult {
  const MarkResult({
    required this.status,
    required this.message,
    this.sessionId,
    this.scannedAt,
  });

  final MarkStatus status;
  final String message;
  final int? sessionId;
  final DateTime? scannedAt;

  bool get success =>
      status == MarkStatus.success || status == MarkStatus.duplicate;

  factory MarkResult.fromRow(Map<String, dynamic> r) {
    final raw = r['status'] as String? ?? 'error';
    final status = switch (raw) {
      'success' => MarkStatus.success,
      'duplicate' => MarkStatus.duplicate,
      'invalid' => MarkStatus.invalid,
      'expired' => MarkStatus.expired,
      'closed' => MarkStatus.closed,
      'forbidden' => MarkStatus.forbidden,
      _ => MarkStatus.error,
    };
    return MarkResult(
      status: status,
      message: r['message'] as String? ?? '',
      sessionId: _int(r['session_id']),
      scannedAt: _dt(r['scanned_at']),
    );
  }
}

/// One session from `get_my_attendance` (a day may hold several).
class MyDay {
  const MyDay({
    this.sessionId,
    required this.sessionDate,
    required this.attended,
    this.method,
    this.scannedAt,
    this.title,
    this.startTime,
  });

  final int? sessionId;
  final DateTime? sessionDate;
  final bool attended;
  final String? method;
  final DateTime? scannedAt;

  /// Session name chosen by the taker (may be empty).
  final String? title;

  /// When the session started — shown next to the date so two sessions of the
  /// same day are distinguishable.
  final DateTime? startTime;

  factory MyDay.fromRow(Map<String, dynamic> r) => MyDay(
    sessionId: _int(r['session_id']),
    sessionDate: _date(r['session_date']),
    attended: r['attended'] as bool? ?? false,
    method: r['method'] as String?,
    scannedAt: _dt(r['scanned_at']),
    title: r['title'] as String?,
    startTime: _dt(r['start_time']),
  );
}

/// From `get_my_summary`.
class MySummary {
  const MySummary({
    required this.present,
    required this.total,
    required this.percentage,
  });

  final int present;
  final int total;
  final double percentage;

  factory MySummary.fromRow(Map<String, dynamic> r) => MySummary(
    present: _int(r['present']) ?? 0,
    total: _int(r['total']) ?? 0,
    percentage: _num(r['percentage']),
  );
}

/// A session plus how many students checked in — used by the taker dashboard
/// and the reports screen instead of one RPC per row.
class SessionSummary {
  const SessionSummary({required this.session, required this.present});

  final AttendanceSession session;
  final int present;

  String get title {
    final t = (session.title ?? '').trim();
    return t.isEmpty ? '' : t;
  }

  bool get isOpen => session.isOpen;
}

/// From `get_attendance_report`.
class ReportRow {  const ReportRow({
    required this.studentId,
    required this.fullName,
    required this.username,
    required this.presentCount,
    required this.totalSessions,
    required this.percentage,
  });

  final String studentId;
  final String fullName;
  final String username;
  final int presentCount;
  final int totalSessions;
  final double percentage;

  factory ReportRow.fromRow(Map<String, dynamic> r) => ReportRow(
    studentId: r['student_id'] as String? ?? '',
    fullName: r['full_name'] as String? ?? '',
    username: r['username'] as String? ?? '',
    presentCount: _int(r['present_count']) ?? 0,
    totalSessions: _int(r['total_sessions']) ?? 0,
    percentage: _num(r['percentage']),
  );
}

int? _int(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v.toString());
}

double _num(dynamic v) {
  if (v == null) return 0;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString()) ?? 0;
}

DateTime? _dt(dynamic v) {
  if (v == null) return null;
  final raw = v.toString();
  // date-only values (yyyy-MM-dd) → local midnight
  if (raw.length == 10) {
    final d = DateTime.tryParse(raw);
    return d;
  }
  return DateTime.tryParse(raw)?.toLocal();
}

DateTime? _date(dynamic v) => _dt(v);

/// Formats a date as an ISO `yyyy-MM-dd` string for RPC date parameters.
String isoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';
