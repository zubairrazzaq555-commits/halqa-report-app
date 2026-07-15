import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/data/auth_providers.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../circle_reporting/domain/report_model.dart';
import '../data/nazim_report_repository.dart';

/// Provider for the [NazimReportRepository].
final nazimReportRepositoryProvider = Provider<NazimReportRepository>((ref) {
  return NazimReportRepository(firestore: ref.watch(firestoreProvider));
});

// ── Month Filter ──────────────────────────────────────────────

/// Returns the current month formatted as "MM-YYYY".
String _currentMonthYear() {
  final now = DateTime.now();
  final month = now.month.toString().padLeft(2, '0');
  return '$month-${now.year}';
}

/// Holds the currently selected month/year filter for the reports view.
/// Default: current system month/year.
final selectedMonthProvider = StateProvider<String>((ref) {
  return _currentMonthYear();
});

// ── Reports Stream ────────────────────────────────────────────

/// Provides a real-time stream of submitted reports for the
/// currently selected month and the logged-in Nazim's halqa.
final nazimReportsProvider = StreamProvider<List<ReportModel>>((ref) {
  final authState = ref.watch(authControllerProvider);
  final halqaId = authState.user?.halqaId;
  final monthYear = ref.watch(selectedMonthProvider);

  if (halqaId == null || halqaId.isEmpty) {
    return Stream.value([]);
  }

  final repository = ref.watch(nazimReportRepositoryProvider);
  return repository.getReports(halqaId, monthYear);
});

// ── Aggregated Statistics ─────────────────────────────────────

/// Aggregated statistics computed from the list of submitted reports.
class ReportStatistics {
  final int totalCircles;
  final int totalRuqafa;
  final int totalKarkunan;
  final int totalCircleKarkunan;
  final int totalRuqafaIncrease;
  final int totalKarkunanIncrease;
  final int totalMeetingsPlanned;
  final int totalMeetingsHeld;
  final int totalDarsPlanned;
  final int totalDarsHeld;
  final int totalRawabitPartyPlanned;
  final int totalRawabitPartyHeld;
  final int totalActivitiesHeld;
  final int totalRawabit;
  final int totalRawabitIncrease;
  final int totalIjtimaAttendance;
  final int totalLibraryBooks;

  const ReportStatistics({
    this.totalCircles = 0,
    this.totalRuqafa = 0,
    this.totalKarkunan = 0,
    this.totalCircleKarkunan = 0,
    this.totalRuqafaIncrease = 0,
    this.totalKarkunanIncrease = 0,
    this.totalMeetingsPlanned = 0,
    this.totalMeetingsHeld = 0,
    this.totalDarsPlanned = 0,
    this.totalDarsHeld = 0,
    this.totalRawabitPartyPlanned = 0,
    this.totalRawabitPartyHeld = 0,
    this.totalActivitiesHeld = 0,
    this.totalRawabit = 0,
    this.totalRawabitIncrease = 0,
    this.totalIjtimaAttendance = 0,
    this.totalLibraryBooks = 0,
  });

  /// Compute aggregated statistics from a list of reports.
  factory ReportStatistics.fromReports(List<ReportModel> reports) {
    int ruqafa = 0,
        karkunan = 0,
        circleKarkunan = 0,
        ruqafaInc = 0,
        karkunanInc = 0;
    int meetingsP = 0,
        meetingsH = 0,
        darsP = 0,
        darsH = 0,
        rawabitPP = 0,
        rawabitPH = 0;
    int rawabit = 0, rawabitInc = 0, ijtima = 0, books = 0;

    for (final r in reports) {
      // Manpower
      ruqafa += r.manpower['ruqafa']?['total'] ?? 0;
      ruqafaInc += r.manpower['ruqafa']?['increase'] ?? 0;
      karkunan += r.manpower['karkunan']?['total'] ?? 0;
      karkunanInc += r.manpower['karkunan']?['increase'] ?? 0;
      circleKarkunan += r.manpower['circle_karkunan']?['total'] ?? 0;

      // Activities
      meetingsP += r.activities['circle_meeting']?['planned'] ?? 0;
      meetingsH += r.activities['circle_meeting']?['held'] ?? 0;
      darsP += r.activities['dars_e_quran']?['planned'] ?? 0;
      darsH += r.activities['dars_e_quran']?['held'] ?? 0;
      rawabitPP += r.activities['rawabit_party']?['planned'] ?? 0;
      rawabitPH += r.activities['rawabit_party']?['held'] ?? 0;

      // Statistics
      rawabit += r.statistics['rawabit_total'] ?? 0;
      rawabitInc += r.statistics['rawabit_increase'] ?? 0;
      ijtima += r.statistics['ijtima_aam_attendance'] ?? 0;
      books += r.statistics['library_books'] ?? 0;
    }

    return ReportStatistics(
      totalCircles: reports.length,
      totalRuqafa: ruqafa,
      totalKarkunan: karkunan,
      totalCircleKarkunan: circleKarkunan,
      totalRuqafaIncrease: ruqafaInc,
      totalKarkunanIncrease: karkunanInc,
      totalMeetingsPlanned: meetingsP,
      totalMeetingsHeld: meetingsH,
      totalDarsPlanned: darsP,
      totalDarsHeld: darsH,
      totalRawabitPartyPlanned: rawabitPP,
      totalRawabitPartyHeld: rawabitPH,
      totalActivitiesHeld: meetingsH + darsH + rawabitPH,
      totalRawabit: rawabit,
      totalRawabitIncrease: rawabitInc,
      totalIjtimaAttendance: ijtima,
      totalLibraryBooks: books,
    );
  }
}

/// Provider that computes aggregated statistics from the reports list.
final reportStatisticsProvider = Provider<ReportStatistics>((ref) {
  final reportsAsync = ref.watch(nazimReportsProvider);
  return reportsAsync.when(
    data: (reports) => ReportStatistics.fromReports(reports),
    loading: () => const ReportStatistics(),
    error: (_, __) => const ReportStatistics(),
  );
});
