import 'package:flutter/foundation.dart';

import '../../shared/date_format.dart';
import '../sessions/sessions_repository.dart';

/// What happened, so the screen can pick the right icon + wording.
enum NotificationKind {
  checkIn,
  missed,
  sessionStarted,
  sessionEnded,
  studentCheckIn,
}

/// A single derived notification. Nothing is stored server-side: the list is
/// built from the real attendance/session data each time it is asked for.
class NotificationEvent {
  const NotificationEvent({
    required this.id,
    required this.kind,
    required this.at,
    this.sessionName,
    this.studentName,
    this.date,
    this.timeLabel,
  });

  /// Stable key for the "already seen" bookkeeping.
  final String id;
  final NotificationKind kind;
  final DateTime at;

  /// Session title (open/close events) or null.
  final String? sessionName;

  /// Student name for `studentCheckIn` events.
  final String? studentName;

  /// Session date for the day-based (student) events.
  final DateTime? date;

  /// Pre-formatted clock label for `studentCheckIn` events.
  final String? timeLabel;
}

/// Builds the notification feed from the attendance backend.
///
/// There is no notifications table, so:
///   * a student sees their own check-ins / missed sessions,
///   * a taker (or admin) sees today's session open/close and every check-in.
///
/// Read state is kept in memory for the running app only.
abstract final class NotificationsRepository {
  /// How many notifications are newer than the last time the page was opened.
  static final ValueNotifier<int> unread = ValueNotifier<int>(0);

  static DateTime? _seenAt;

  /// Every screen's top bar asks for the badge count, so the recompute is
  /// throttled: extra calls inside this window are dropped instead of hitting
  /// the database again.
  static const _unreadThrottle = Duration(seconds: 20);
  static DateTime? _unreadAt;
  static bool _unreadInFlight = false;

  static Future<List<NotificationEvent>> load({required String role}) async {
    final events = role == 'student'
        ? await _studentEvents()
        : await _staffEvents();
    events.sort((a, b) => b.at.compareTo(a.at));
    return events;
  }

  /// Recomputes [unread] for the badge on the top bars. Throttled, and safe to
  /// call while another recompute is already running.
  static Future<void> refreshUnread({
    required String role,
    bool force = false,
  }) async {
    final now = DateTime.now();
    if (_unreadInFlight) return;
    if (!force &&
        _unreadAt != null &&
        now.difference(_unreadAt!) < _unreadThrottle) {
      return;
    }
    _unreadInFlight = true;
    _unreadAt = now;
    try {
      final events = await load(role: role);
      // On a cold start only today's events count, otherwise the badge would
      // show a whole month of history the first time the app is opened.
      final floor = _seenAt ?? startOfDay(DateTime.now());
      unread.value = events.where((e) => e.at.isAfter(floor)).length;
    } catch (_) {
      unread.value = 0;
    } finally {
      _unreadInFlight = false;
    }
  }

  /// Marks everything currently visible as seen.
  static Future<void> markAllRead() async {
    _seenAt = DateTime.now();
    unread.value = 0;
  }

  // ----- student: own attendance ----------------------------------------

  static Future<List<NotificationEvent>> _studentEvents() async {
    final now = DateTime.now();
    final days = await SessionsRepository.myAttendance(
      now.subtract(const Duration(days: 59)),
      now,
    );
    final today = startOfDay(now);
    final out = <NotificationEvent>[];
    for (final d in days) {
      final date = d.sessionDate;
      if (date == null) continue;
      if (!d.attended && !date.isBefore(today)) {
        // Not scanned *yet* today — not a missed session.
        continue;
      }
      out.add(
        NotificationEvent(
          // Two sessions can share a day now — key by session.
          id: 'day-${date.year}-${date.month}-${date.day}'
              '-${d.sessionId ?? 0}',
          kind: d.attended ? NotificationKind.checkIn : NotificationKind.missed,
          at: d.scannedAt ?? d.startTime ?? date,
          date: date,
        ),
      );
    }
    return out;
  }

  // ----- taker / admin: today's session --------------------------------

  static Future<List<NotificationEvent>> _staffEvents() async {
    final stats = await SessionsRepository.todayStats();
    final sessionId = stats.sessionId;
    if (sessionId == null) return const [];

    final name = (stats.title ?? '').trim();
    final out = <NotificationEvent>[];

    final started = stats.startTime;
    if (started != null) {
      out.add(
        NotificationEvent(
          id: 'session-$sessionId-open',
          kind: NotificationKind.sessionStarted,
          at: started,
          sessionName: name.isEmpty ? null : name,
        ),
      );
    }
    final ended = stats.endTime;
    if (ended != null) {
      out.add(
        NotificationEvent(
          id: 'session-$sessionId-close',
          kind: NotificationKind.sessionEnded,
          at: ended,
          sessionName: name.isEmpty ? null : name,
        ),
      );
    }

    final roster = await SessionsRepository.sessionAttendance(sessionId);
    for (final e in roster) {
      out.add(
        NotificationEvent(
          id: 'attend-$sessionId-${e.studentId}',
          kind: NotificationKind.studentCheckIn,
          at: e.scannedAt ?? started ?? DateTime.now(),
          studentName: e.fullName,
          timeLabel: formatTimeLine(e.scannedAt),
        ),
      );
    }
    return out;
  }
}
