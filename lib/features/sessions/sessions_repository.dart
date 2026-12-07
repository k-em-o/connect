import 'package:supabase_flutter/supabase_flutter.dart';

import 'models.dart';

/// Thrown for expected/friendly session or attendance failures.
class SessionsException implements Exception {
  const SessionsException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Talks to the Connect attendance backend: `sessions` / `attendance_records` /
/// `qr_tokens` tables and the SECURITY DEFINER RPCs that guard every mutation.
///
/// The QR code simply carries the current rotating token; the server validates
/// it inside `mark_attendance` (expiry + grace + session status).
abstract final class SessionsRepository {
  static const _sessionColumns =
      'id, session_date, status, start_time, end_time, created_by, '
      'title, details, taker_name';

  static SupabaseClient get _db => Supabase.instance.client;

  // ----- session lifecycle (taker / admin) -------------------------------

  /// Today's **latest** session snapshot: id, status and present/total counts.
  ///
  /// A day can hold several sessions now; this returns the newest one for the
  /// signed-in taker (admins see the newest overall). Another taker's session
  /// is never visible here.
  static Future<TodayStats> todayStats() async {
    final res = await _rpc('get_today_stats');
    return TodayStats.fromRow(res);
  }

  /// Opens a brand-new session and returns it.
  ///
  /// Several sessions may share the same day; the server closes the caller's
  /// own still-open session (other takers keep theirs), so each taker has one
  /// live QR. Blank [title]/[details] fall back to sensible defaults.
  static Future<AttendanceSession> startSession({
    String? title,
    String? details,
    String? takerName,
  }) async {
    final res = await _rpc(
      'start_session',
      params: {
        'p_title': title,
        'p_details': details,
        'p_taker_name': takerName,
      },
    );
    return AttendanceSession.fromRow(res);
  }

  static Future<void> closeSession(int sessionId) async {
    await _rpc('close_session', params: {'p_session_id': sessionId});
  }

  static Future<AttendanceSession?> sessionById(int id) async {
    final row = await _db
        .from('sessions')
        .select(_sessionColumns)
        .eq('id', id)
        .maybeSingle();
    return row == null ? null : AttendanceSession.fromRow(row);
  }

  /// Today's session shown to a student before they scan.
  ///
  /// Several takers can now have their own sessions at once, so prefer the
  /// latest still-open session; if none is open, fall back to the latest
  /// session of the day. Null when no session was started today.
  static Future<AttendanceSession?> todaysSession({DateTime? at}) async {
    final rows = await _db
        .from('sessions')
        .select(_sessionColumns)
        .eq('session_date', isoDate(at ?? DateTime.now()))
        .order('start_time', ascending: false)
        .order('id', ascending: false)
        .limit(50);
    if (rows.isEmpty) return null;
    final open = rows.where((r) => r['status'] == 'open');
    final row = open.isNotEmpty ? open.first : rows.first;
    return AttendanceSession.fromRow(Map<String, dynamic>.from(row));
  }

  /// Every session between [from] and [to] (newest first) — used by the taker
  /// dashboard/reports. RLS limits a taker to the sessions they created, while
  /// an admin can see every session.
  static Future<List<AttendanceSession>> sessionsBetween(
    DateTime from,
    DateTime to,
  ) async {
    final rows = await _db
        .from('sessions')
        .select(_sessionColumns)
        .gte('session_date', isoDate(from))
        .lte('session_date', isoDate(to))
        .order('session_date', ascending: false)
        .order('start_time', ascending: false)
        .order('id', ascending: false);
    return rows
        .map((r) => AttendanceSession.fromRow(Map<String, dynamic>.from(r)))
        .toList();
  }

  /// Attendance rows for [sessionIds], used to count present students without
  /// one RPC round-trip per session.
  static Future<List<Map<String, dynamic>>> attendanceFor(
    List<int> sessionIds,
  ) async {
    if (sessionIds.isEmpty) return const [];
    final rows = await _db
        .from('attendance_records')
        .select('session_id, student_id')
        .inFilter('session_id', sessionIds);
    return rows.map((r) => Map<String, dynamic>.from(r)).toList();
  }

  /// The most recent sessions with their check-in counts (newest first).
  static Future<List<SessionSummary>> recentSessions({
    int days = 30,
    int limit = 6,
  }) async {
    final to = DateTime.now();
    final sessions = await sessionsBetween(
      to.subtract(Duration(days: days)),
      to,
    );
    final slice = sessions.take(limit).toList();
    final rows = await attendanceFor(slice.map((s) => s.id).toList());

    final counts = <int, int>{};
    for (final r in rows) {
      final id = r['session_id'];
      if (id is int) counts[id] = (counts[id] ?? 0) + 1;
    }
    return [
      for (final s in slice)
        SessionSummary(session: s, present: counts[s.id] ?? 0),
    ];
  }

  // ----- rotating QR token (taker / admin) -------------------------------

  static Future<QrToken> rotateToken(int sessionId) async {
    final res = await _rpc(
      'rotate_qr_token',
      params: {'p_session_id': sessionId},
    );
    return QrToken.fromRow(res);
  }

  // ----- attendance roster (taker / admin) -------------------------------

  /// Live stream of today's attendance rows, used to refresh counters/rosters
  /// the moment a student checks in. Requires realtime on `attendance_records`.
  static Stream<List<Map<String, dynamic>>> attendanceStream(int sessionId) =>
      _db
          .from('attendance_records')
          .stream(primaryKey: ['id'])
          .eq('session_id', sessionId);

  static Future<List<AttendanceEntry>> sessionAttendance(int sessionId) async {
    final res = await _rpc(
      'get_session_attendance',
      params: {'p_session_id': sessionId},
    );
    return _rows(res).map(AttendanceEntry.fromRow).toList();
  }

  static Future<List<Absentee>> sessionAbsentees(int sessionId) async {
    final res = await _rpc(
      'get_session_absentees',
      params: {'p_session_id': sessionId},
    );
    return _rows(res).map(Absentee.fromRow).toList();
  }

  // ----- check-in (student) ----------------------------------------------

  /// Validates [token] server-side and records the student's attendance.
  static Future<MarkResult> markAttendance(
    String token, {
    String method = 'qr',
  }) async {
    final res = await _rpc(
      'mark_attendance',
      params: {'p_token': token, 'p_method': method},
    );
    return MarkResult.fromRow(res);
  }

  // ----- student history --------------------------------------------------

  static Future<List<MyDay>> myAttendance(DateTime from, DateTime to) async {
    final res = await _rpc(
      'get_my_attendance',
      params: {'p_from': isoDate(from), 'p_to': isoDate(to)},
    );
    return _rows(res).map(MyDay.fromRow).toList();
  }

  static Future<MySummary> mySummary(DateTime from, DateTime to) async {
    final res = await _rpc(
      'get_my_summary',
      params: {'p_from': isoDate(from), 'p_to': isoDate(to)},
    );
    return MySummary.fromRow(res);
  }

  // ----- reports (taker / admin) -----------------------------------------

  static Future<List<ReportRow>> attendanceReport(
    DateTime from,
    DateTime to,
  ) async {
    final res = await _rpc(
      'get_attendance_report',
      params: {'p_from': isoDate(from), 'p_to': isoDate(to)},
    );
    return _rows(res).map(ReportRow.fromRow).toList();
  }

  // ----- helpers ----------------------------------------------------------

  /// Calls an RPC and normalises PostgREST errors into [SessionsException].
  static Future<dynamic> _rpc(String fn, {Map<String, dynamic>? params}) async {
    try {
      return await _db.rpc(fn, params: params);
    } on PostgrestException catch (e) {
      throw SessionsException(_friendly(e));
    }
  }

  static List<Map<String, dynamic>> _rows(dynamic res) {
    if (res is List) {
      return res
          .whereType<Map>()
          .map((r) => Map<String, dynamic>.from(r))
          .toList();
    }
    if (res is Map) return [Map<String, dynamic>.from(res)];
    return const [];
  }

  static String _friendly(PostgrestException e) {
    final msg = e.message.toLowerCase();
    if (msg.contains('not allowed')) return 'not_allowed';
    if (msg.contains('session is closed')) return 'session_closed';
    if (msg.contains('session not found')) return 'session_not_found';
    if (msg.contains('not_authenticated') || e.code == 'PGRST301') {
      return 'not_authenticated';
    }
    return 'generic';
  }
}
