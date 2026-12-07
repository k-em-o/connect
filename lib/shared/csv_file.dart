// Turns tabular data (rosters, reports) into a real CSV file the taker can
// download / share, instead of copying text to the clipboard.
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Builds an RFC-4180 CSV document from [rows] (the first row is the header).
///
/// * every field is quoted, and `"` is doubled inside a value;
/// * rows end with CRLF so Excel/LibreOffice split them correctly;
/// * the document starts with a UTF-8 BOM, otherwise Excel renders Arabic
///   names as mojibake.
String buildCsv(List<List<String>> rows) {
  final out = StringBuffer('\uFEFF');
  for (final row in rows) {
    out.write(row.map(_field).join(','));
    out.write('\r\n');
  }
  return out.toString();
}

String _field(String value) => '"${value.replaceAll('"', '""')}"';

/// `2026-10-19 09:22` — Excel-friendly timestamp used inside exported files.
String csvStamp(DateTime? d) {
  if (d == null) return '';
  String two(int v) => v.toString().padLeft(2, '0');
  return '${d.year}-${two(d.month)}-${two(d.day)} '
      '${two(d.hour)}:${two(d.minute)}';
}

/// Writes [rows] to a `.csv` file and opens the platform share sheet, where the
/// taker can save it to Files / Drive, mail it or send it on WhatsApp.
///
/// Uses the app's temporary directory, so no storage permission is needed.
Future<ShareResult> shareCsvFile({
  required String fileName,
  required List<List<String>> rows,
  String? subject,
}) async {
  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/$fileName');
  await file.writeAsString(buildCsv(rows), flush: true);
  return SharePlus.instance.share(
    ShareParams(
      files: [XFile(file.path, mimeType: 'text/csv', name: fileName)],
      subject: subject ?? fileName,
    ),
  );
}
