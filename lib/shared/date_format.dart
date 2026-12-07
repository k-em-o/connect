// Lightweight date/time labels shared by the attendance screens.
//
// The tables below are kept in the app (instead of `intl`'s locale data) so
// the labels are identical everywhere and work in widget tests without any
// locale-data initialisation.
import '../core/language/app_language.dart';

const _monthsEn = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

const _monthsAr = [
  'يناير',
  'فبراير',
  'مارس',
  'أبريل',
  'مايو',
  'يونيو',
  'يوليو',
  'أغسطس',
  'سبتمبر',
  'أكتوبر',
  'نوفمبر',
  'ديسمبر',
];

const _weekdaysEn = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const _weekdaysAr = [
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
  'السبت',
  'الأحد',
];

bool get _isAr => AppLanguage.isArabicCode;

String _month(int m) => (_isAr ? _monthsAr : _monthsEn)[m - 1];
String _weekday(int w) => (_isAr ? _weekdaysAr : _weekdaysEn)[w - 1];

/// `Oct 2026` · `أكتوبر 2026`
String formatMonthTitle(DateTime d) => '${_month(d.month)} ${d.year}';

/// `Thursday` · `الخميس`
String formatWeekday(DateTime? d) => d == null ? '' : _weekday(d.weekday);

/// `Thursday, 18 Oct 2026` · `الخميس، 18 أكتوبر 2026`
String formatDateLine(DateTime? d) {
  if (d == null) return '';
  final sep = _isAr ? '،' : ',';
  return '${_weekday(d.weekday)}$sep ${d.day} ${_month(d.month)} ${d.year}';
}

/// `18 Oct` · `18 أكتوبر`
String formatShortDate(DateTime? d) =>
    d == null ? '' : '${d.day} ${_month(d.month)}';

/// `09:22 AM` · `09:22 ص`
String formatTimeLine(DateTime? d) {
  if (d == null) return '';
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final ap = _isAr ? (d.hour < 12 ? 'ص' : 'م') : (d.hour < 12 ? 'AM' : 'PM');
  return '${h.toString().padLeft(2, '0')}:'
      '${d.minute.toString().padLeft(2, '0')} $ap';
}

/// `09:22 AM - 10:30 AM`
String formatTimeRange(DateTime? from, DateTime? to) {
  final a = formatTimeLine(from);
  final b = formatTimeLine(to);
  if (a.isEmpty) return b;
  if (b.isEmpty) return a;
  return '$a - $b';
}

/// Midnight of [d] (local).
DateTime startOfDay(DateTime d) => DateTime(d.year, d.month, d.day);
