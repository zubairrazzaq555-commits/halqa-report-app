import 'package:flutter_test/flutter_test.dart';
import 'package:monthly_reporting/features/circle_reporting/domain/report_model.dart';
import 'package:monthly_reporting/features/nazim_dashboard/presentation/statistics_providers.dart';

/// Helper to create a mock [ReportModel] with specified values.
ReportModel _mockReport({
  String id = 'test',
  String circleId = 'circle-1',
  int ruqafaTotal = 0,
  int ruqafaIncrease = 0,
  int karkunanTotal = 0,
  int karkunanIncrease = 0,
  int circleKarkunanTotal = 0,
  int meetingsPlanned = 0,
  int meetingsHeld = 0,
  int meetingsAttendance = 0,
  int darsPlanned = 0,
  int darsHeld = 0,
  int darsAttendance = 0,
  int rawabitPartyPlanned = 0,
  int rawabitPartyHeld = 0,
  int rawabitPartyAttendance = 0,
  int rawabitTotal = 0,
  int rawabitIncrease = 0,
  int ijtimaAttendance = 0,
  int libraryBooks = 0,
}) {
  return ReportModel(
    id: id,
    circleId: circleId,
    halqaId: 'halqa-1',
    monthYear: '07-2026',
    status: 'submitted',
    submittedAt: DateTime(2026, 7, 5),
    manpower: {
      'ruqafa': {
        'total': ruqafaTotal,
        'increase': ruqafaIncrease,
        'decrease': 0,
      },
      'karkunan': {
        'total': karkunanTotal,
        'increase': karkunanIncrease,
        'decrease': 0,
      },
      'circle_karkunan': {
        'total': circleKarkunanTotal,
        'increase': 0,
        'decrease': 0,
      },
    },
    activities: {
      'circle_meeting': {
        'planned': meetingsPlanned,
        'held': meetingsHeld,
        'attendance_circle': meetingsAttendance,
      },
      'dars_e_quran': {
        'planned': darsPlanned,
        'held': darsHeld,
        'attendance_circle': darsAttendance,
      },
      'rawabit_party': {
        'planned': rawabitPartyPlanned,
        'held': rawabitPartyHeld,
        'attendance_circle': rawabitPartyAttendance,
      },
    },
    statistics: {
      'rawabit_total': rawabitTotal,
      'rawabit_increase': rawabitIncrease,
      'ijtima_aam_attendance': ijtimaAttendance,
      'library_books': libraryBooks,
    },
    comments: {
      'programs_attended': '',
      'general_comments': '',
    },
  );
}

void main() {
  group('ReportStatistics.fromReports', () {
    test('returns zero stats for empty list', () {
      final stats = ReportStatistics.fromReports([]);

      expect(stats.totalCircles, 0);
      expect(stats.totalRuqafa, 0);
      expect(stats.totalKarkunan, 0);
      expect(stats.totalActivitiesHeld, 0);
    });

    test('accurately sums manpower totals across 3 reports', () {
      final reports = [
        _mockReport(
          id: 'r1',
          circleId: 'c1',
          ruqafaTotal: 5,
          ruqafaIncrease: 1,
          karkunanTotal: 10,
          karkunanIncrease: 2,
          circleKarkunanTotal: 3,
        ),
        _mockReport(
          id: 'r2',
          circleId: 'c2',
          ruqafaTotal: 8,
          ruqafaIncrease: 0,
          karkunanTotal: 15,
          karkunanIncrease: 3,
          circleKarkunanTotal: 5,
        ),
        _mockReport(
          id: 'r3',
          circleId: 'c3',
          ruqafaTotal: 12,
          ruqafaIncrease: 4,
          karkunanTotal: 20,
          karkunanIncrease: 1,
          circleKarkunanTotal: 7,
        ),
      ];

      final stats = ReportStatistics.fromReports(reports);

      expect(stats.totalCircles, 3);
      expect(stats.totalRuqafa, 25); // 5 + 8 + 12
      expect(stats.totalRuqafaIncrease, 5); // 1 + 0 + 4
      expect(stats.totalKarkunan, 45); // 10 + 15 + 20
      expect(stats.totalKarkunanIncrease, 6); // 2 + 3 + 1
      expect(stats.totalCircleKarkunan, 15); // 3 + 5 + 7
    });

    test('accurately sums activity totals across 3 reports', () {
      final reports = [
        _mockReport(
          id: 'r1',
          circleId: 'c1',
          meetingsPlanned: 4,
          meetingsHeld: 3,
          darsPlanned: 4,
          darsHeld: 4,
          rawabitPartyPlanned: 2,
          rawabitPartyHeld: 2,
        ),
        _mockReport(
          id: 'r2',
          circleId: 'c2',
          meetingsPlanned: 4,
          meetingsHeld: 2,
          darsPlanned: 4,
          darsHeld: 3,
          rawabitPartyPlanned: 2,
          rawabitPartyHeld: 1,
        ),
        _mockReport(
          id: 'r3',
          circleId: 'c3',
          meetingsPlanned: 4,
          meetingsHeld: 4,
          darsPlanned: 4,
          darsHeld: 2,
          rawabitPartyPlanned: 2,
          rawabitPartyHeld: 0,
        ),
      ];

      final stats = ReportStatistics.fromReports(reports);

      expect(stats.totalMeetingsPlanned, 12); // 4 + 4 + 4
      expect(stats.totalMeetingsHeld, 9); // 3 + 2 + 4
      expect(stats.totalDarsPlanned, 12); // 4 + 4 + 4
      expect(stats.totalDarsHeld, 9); // 4 + 3 + 2
      expect(stats.totalRawabitPartyPlanned, 6); // 2 + 2 + 2
      expect(stats.totalRawabitPartyHeld, 3); // 2 + 1 + 0
      expect(stats.totalActivitiesHeld, 21); // 9 + 9 + 3
    });

    test('accurately sums statistics fields across 3 reports', () {
      final reports = [
        _mockReport(
          id: 'r1',
          circleId: 'c1',
          rawabitTotal: 10,
          rawabitIncrease: 2,
          ijtimaAttendance: 30,
          libraryBooks: 5,
        ),
        _mockReport(
          id: 'r2',
          circleId: 'c2',
          rawabitTotal: 15,
          rawabitIncrease: 3,
          ijtimaAttendance: 25,
          libraryBooks: 8,
        ),
        _mockReport(
          id: 'r3',
          circleId: 'c3',
          rawabitTotal: 7,
          rawabitIncrease: 0,
          ijtimaAttendance: 40,
          libraryBooks: 3,
        ),
      ];

      final stats = ReportStatistics.fromReports(reports);

      expect(stats.totalRawabit, 32); // 10 + 15 + 7
      expect(stats.totalRawabitIncrease, 5); // 2 + 3 + 0
      expect(stats.totalIjtimaAttendance, 95); // 30 + 25 + 40
      expect(stats.totalLibraryBooks, 16); // 5 + 8 + 3
    });

    test('handles reports with missing map keys gracefully', () {
      // Simulate a report with incomplete data (missing keys)
      final sparseReport = ReportModel(
        id: 'sparse',
        circleId: 'c-sparse',
        halqaId: 'h1',
        monthYear: '07-2026',
        status: 'submitted',
        manpower: {}, // No manpower data
        activities: {
          'circle_meeting': {'held': 2}, // Only held, no planned
        },
        statistics: {},
        comments: {},
      );

      final stats = ReportStatistics.fromReports([sparseReport]);

      expect(stats.totalCircles, 1);
      expect(stats.totalRuqafa, 0); // Missing → 0
      expect(stats.totalMeetingsHeld, 2);
      expect(stats.totalMeetingsPlanned, 0); // Missing → 0
      expect(stats.totalActivitiesHeld, 2); // Only meetings held
    });

    test('comprehensive end-to-end aggregation', () {
      final reports = [
        _mockReport(
          id: 'full-1',
          circleId: 'c1',
          ruqafaTotal: 5,
          ruqafaIncrease: 1,
          karkunanTotal: 10,
          karkunanIncrease: 2,
          circleKarkunanTotal: 3,
          meetingsPlanned: 4,
          meetingsHeld: 3,
          darsPlanned: 4,
          darsHeld: 4,
          rawabitPartyPlanned: 2,
          rawabitPartyHeld: 2,
          rawabitTotal: 10,
          rawabitIncrease: 2,
          ijtimaAttendance: 30,
          libraryBooks: 5,
        ),
        _mockReport(
          id: 'full-2',
          circleId: 'c2',
          ruqafaTotal: 3,
          ruqafaIncrease: 0,
          karkunanTotal: 8,
          karkunanIncrease: 1,
          circleKarkunanTotal: 2,
          meetingsPlanned: 4,
          meetingsHeld: 4,
          darsPlanned: 4,
          darsHeld: 3,
          rawabitPartyPlanned: 2,
          rawabitPartyHeld: 1,
          rawabitTotal: 5,
          rawabitIncrease: 1,
          ijtimaAttendance: 20,
          libraryBooks: 10,
        ),
      ];

      final stats = ReportStatistics.fromReports(reports);

      // Manpower
      expect(stats.totalRuqafa, 8);
      expect(stats.totalKarkunan, 18);
      expect(stats.totalCircleKarkunan, 5);

      // Activities
      expect(stats.totalMeetingsHeld, 7);
      expect(stats.totalDarsHeld, 7);
      expect(stats.totalRawabitPartyHeld, 3);
      expect(stats.totalActivitiesHeld, 17); // 7 + 7 + 3

      // Statistics
      expect(stats.totalRawabit, 15);
      expect(stats.totalLibraryBooks, 15);
      expect(stats.totalIjtimaAttendance, 50);
    });
  });
}
