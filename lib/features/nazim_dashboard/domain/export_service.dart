import 'dart:io';
import 'dart:typed_data';

import 'package:csv/csv.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../../circle_reporting/domain/report_model.dart';
import '../presentation/statistics_providers.dart';

/// Month names for display in exported documents.
const _monthNames = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

String _formatMonth(String monthYear) {
  final parts = monthYear.split('-');
  if (parts.length != 2) return monthYear;
  final month = int.tryParse(parts[0]) ?? 1;
  return '${_monthNames[month - 1]} ${parts[1]}';
}

/// Service for exporting reports to CSV and PDF formats.
class ExportService {
  ExportService();

  // ── CSV Export ─────────────────────────────────────────────

  /// Exports the list of reports to a CSV file.
  ///
  /// On desktop (Windows/macOS/Linux), saves to the downloads directory.
  /// On mobile, uses share_plus to share the file.
  /// Returns the file path (desktop) or a success message (mobile).
  Future<String> exportToCsv(
    List<ReportModel> reports,
    String monthYear, {
    Map<String, String>? circleNames,
  }) async {
    // Build the header row
    final headers = [
      'Circle ID',
      'Circle Name',
      'Status',
      'Submitted At',
      'Ruqafa Total',
      'Ruqafa Increase',
      'Ruqafa Decrease',
      'Karkunan Total',
      'Karkunan Increase',
      'Karkunan Decrease',
      'Circle Karkunan Total',
      'Circle Karkunan Increase',
      'Circle Karkunan Decrease',
      'Circle Meetings Planned',
      'Circle Meetings Held',
      'Circle Meetings Attendance',
      'Dars-e-Quran Planned',
      'Dars-e-Quran Held',
      'Dars-e-Quran Attendance',
      'Rawabit Party Planned',
      'Rawabit Party Held',
      'Rawabit Party Attendance',
      'Rawabit Total',
      'Rawabit Increase',
      'Ijtima-e-Aam Attendance',
      'Library Books',
      'Programs Attended',
      'General Comments',
    ];

    // Build data rows
    final rows = <List<dynamic>>[headers];
    for (final r in reports) {
      rows.add([
        r.circleId,
        circleNames?[r.circleId] ?? r.circleId,
        r.status,
        r.submittedAt?.toIso8601String() ?? '',
        r.manpower['ruqafa']?['total'] ?? 0,
        r.manpower['ruqafa']?['increase'] ?? 0,
        r.manpower['ruqafa']?['decrease'] ?? 0,
        r.manpower['karkunan']?['total'] ?? 0,
        r.manpower['karkunan']?['increase'] ?? 0,
        r.manpower['karkunan']?['decrease'] ?? 0,
        r.manpower['circle_karkunan']?['total'] ?? 0,
        r.manpower['circle_karkunan']?['increase'] ?? 0,
        r.manpower['circle_karkunan']?['decrease'] ?? 0,
        r.activities['circle_meeting']?['planned'] ?? 0,
        r.activities['circle_meeting']?['held'] ?? 0,
        r.activities['circle_meeting']?['attendance_circle'] ?? 0,
        r.activities['dars_e_quran']?['planned'] ?? 0,
        r.activities['dars_e_quran']?['held'] ?? 0,
        r.activities['dars_e_quran']?['attendance_circle'] ?? 0,
        r.activities['rawabit_party']?['planned'] ?? 0,
        r.activities['rawabit_party']?['held'] ?? 0,
        r.activities['rawabit_party']?['attendance_circle'] ?? 0,
        r.statistics['rawabit_total'] ?? 0,
        r.statistics['rawabit_increase'] ?? 0,
        r.statistics['ijtima_aam_attendance'] ?? 0,
        r.statistics['library_books'] ?? 0,
        r.comments['programs_attended'] ?? '',
        r.comments['general_comments'] ?? '',
      ]);
    }

    final csvString = const ListToCsvConverter().convert(rows);
    final fileName = 'reports_$monthYear.csv';

    // Save or share
    if (_isDesktop) {
      return _saveFileDesktop(fileName, csvString);
    } else {
      return _shareFile(fileName, Uint8List.fromList(csvString.codeUnits));
    }
  }

  // ── PDF Export ─────────────────────────────────────────────

  /// Generates and exports a PDF summary of the monthly reports.
  ///
  /// Uses the `printing` package to display the system print/share dialog.
  Future<void> exportSummaryToPdf(
    List<ReportModel> reports,
    String monthYear,
  ) async {
    final stats = ReportStatistics.fromReports(reports);
    final pdf = pw.Document();
    final formattedMonth = _formatMonth(monthYear);

    // Define colors
    final primaryColor = PdfColor.fromHex('#0A5C36');
    final headerBg = PdfColor.fromHex('#0A5C36');
    final altRow = PdfColor.fromHex('#F5F7FA');

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        header: (context) => _buildPdfHeader(formattedMonth, primaryColor),
        footer: (context) => _buildPdfFooter(context, primaryColor),
        build: (context) => [
          // ── Summary Statistics Table ─────────────────
          pw.SizedBox(height: 20),
          _buildPdfSectionTitle('Summary Statistics', primaryColor),
          pw.SizedBox(height: 10),
          _buildStatsSummaryTable(stats, headerBg, altRow),

          // ── Manpower Breakdown ──────────────────────
          pw.SizedBox(height: 24),
          _buildPdfSectionTitle('Manpower Breakdown', primaryColor),
          pw.SizedBox(height: 10),
          _buildManpowerTable(stats, headerBg, altRow),

          // ── Activities Breakdown ────────────────────
          pw.SizedBox(height: 24),
          _buildPdfSectionTitle('Activities Breakdown', primaryColor),
          pw.SizedBox(height: 10),
          _buildActivitiesTable(stats, headerBg, altRow),

          // ── Per-Circle Summary ──────────────────────
          if (reports.isNotEmpty) ...[
            pw.SizedBox(height: 24),
            _buildPdfSectionTitle(
                'Per-Circle Details (${reports.length} circles)', primaryColor),
            pw.SizedBox(height: 10),
            _buildPerCircleTable(reports, headerBg, altRow),
          ],
        ],
      ),
    );

    // Use the printing package to show system print/share dialog
    await Printing.layoutPdf(
      onLayout: (format) => pdf.save(),
      name: 'Halqa_Report_$monthYear',
    );
  }

  // ── PDF Building Helpers ──────────────────────────────────

  pw.Widget _buildPdfHeader(String formattedMonth, PdfColor color) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(bottom: 12),
      decoration: pw.BoxDecoration(
        border: pw.Border(
          bottom: pw.BorderSide(color: color, width: 2),
        ),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Halqa Monthly Report',
                style: pw.TextStyle(
                  fontSize: 20,
                  fontWeight: pw.FontWeight.bold,
                  color: color,
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                formattedMonth,
                style: pw.TextStyle(
                  fontSize: 14,
                  color: PdfColors.grey700,
                ),
              ),
            ],
          ),
          pw.Text(
            'SUMMARY',
            style: pw.TextStyle(
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
              color: color,
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildPdfFooter(pw.Context context, PdfColor color) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(top: 8),
      decoration: pw.BoxDecoration(
        border: pw.Border(
          top: pw.BorderSide(color: PdfColors.grey300, width: 0.5),
        ),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            'Generated on ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
            style: pw.TextStyle(fontSize: 9, color: PdfColors.grey500),
          ),
          pw.Text(
            'Page ${context.pageNumber} of ${context.pagesCount}',
            style: pw.TextStyle(fontSize: 9, color: PdfColors.grey500),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildPdfSectionTitle(String title, PdfColor color) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: pw.BoxDecoration(
        color: PdfColor.fromHex('#E8F5E9'),
        borderRadius: pw.BorderRadius.circular(4),
      ),
      child: pw.Text(
        title,
        style: pw.TextStyle(
          fontSize: 13,
          fontWeight: pw.FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  pw.Widget _buildStatsSummaryTable(
    ReportStatistics stats,
    PdfColor headerBg,
    PdfColor altRow,
  ) {
    final data = [
      ['Metric', 'Value'],
      ['Total Reports', '${stats.totalCircles}'],
      ['Total Ruqafa', '${stats.totalRuqafa}'],
      ['Total Karkunan', '${stats.totalKarkunan}'],
      ['Total Circle Karkunan', '${stats.totalCircleKarkunan}'],
      ['Total Activities Held', '${stats.totalActivitiesHeld}'],
      ['Total Rawabit', '${stats.totalRawabit}'],
      ['Total Ijtima Attendance', '${stats.totalIjtimaAttendance}'],
      ['Total Library Books', '${stats.totalLibraryBooks}'],
    ];
    return _buildTable(data, headerBg, altRow);
  }

  pw.Widget _buildManpowerTable(
    ReportStatistics stats,
    PdfColor headerBg,
    PdfColor altRow,
  ) {
    final data = [
      ['Category', 'Total', 'Increase'],
      ['Ruqafa', '${stats.totalRuqafa}', '${stats.totalRuqafaIncrease}'],
      ['Karkunan', '${stats.totalKarkunan}', '${stats.totalKarkunanIncrease}'],
      ['Circle Karkunan', '${stats.totalCircleKarkunan}', '-'],
    ];
    return _buildTable(data, headerBg, altRow);
  }

  pw.Widget _buildActivitiesTable(
    ReportStatistics stats,
    PdfColor headerBg,
    PdfColor altRow,
  ) {
    final data = [
      ['Activity', 'Planned', 'Held'],
      [
        'Circle Meetings',
        '${stats.totalMeetingsPlanned}',
        '${stats.totalMeetingsHeld}'
      ],
      [
        'Dars-e-Quran',
        '${stats.totalDarsPlanned}',
        '${stats.totalDarsHeld}'
      ],
      [
        'Rawabit Party',
        '${stats.totalRawabitPartyPlanned}',
        '${stats.totalRawabitPartyHeld}'
      ],
    ];
    return _buildTable(data, headerBg, altRow);
  }

  pw.Widget _buildPerCircleTable(
    List<ReportModel> reports,
    PdfColor headerBg,
    PdfColor altRow,
  ) {
    final data = <List<String>>[
      ['Circle ID', 'Ruqafa', 'Karkunan', 'Meetings', 'Dars', 'Status'],
    ];

    for (final r in reports) {
      data.add([
        r.circleId,
        '${r.manpower['ruqafa']?['total'] ?? 0}',
        '${r.manpower['karkunan']?['total'] ?? 0}',
        '${r.activities['circle_meeting']?['held'] ?? 0}',
        '${r.activities['dars_e_quran']?['held'] ?? 0}',
        r.status,
      ]);
    }

    return _buildTable(data, headerBg, altRow);
  }

  pw.Widget _buildTable(
    List<List<String>> data,
    PdfColor headerBg,
    PdfColor altRow,
  ) {
    return pw.TableHelper.fromTextArray(
      headers: data.first,
      data: data.skip(1).toList(),
      headerStyle: pw.TextStyle(
        fontWeight: pw.FontWeight.bold,
        fontSize: 10,
        color: PdfColors.white,
      ),
      headerDecoration: pw.BoxDecoration(color: headerBg),
      headerAlignment: pw.Alignment.centerLeft,
      cellAlignment: pw.Alignment.centerLeft,
      cellStyle: const pw.TextStyle(fontSize: 10),
      cellPadding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      headerPadding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      oddRowDecoration: pw.BoxDecoration(color: altRow),
      border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
    );
  }

  // ── File Helpers ──────────────────────────────────────────

  bool get _isDesktop =>
      !kIsWeb && (Platform.isWindows || Platform.isMacOS || Platform.isLinux);

  Future<String> _saveFileDesktop(String fileName, String content) async {
    final dir = await getDownloadsDirectory() ??
        await getApplicationDocumentsDirectory();
    final file = File('${dir.path}${Platform.pathSeparator}$fileName');
    await file.writeAsString(content);
    return file.path;
  }

  Future<String> _shareFile(String fileName, Uint8List bytes) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}${Platform.pathSeparator}$fileName');
    await file.writeAsBytes(bytes);
    await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path)]),
    );
    return 'Shared successfully';
  }
}
