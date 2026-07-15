import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../circle_reporting/domain/report_model.dart';
import '../../../circle_reporting/presentation/widgets/section_card.dart';
import '../nazim_providers.dart';

/// Month names for display.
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

/// Read-only detail view for a single submitted circle report.
///
/// Reuses the [SectionCard] aesthetic from the circle form,
/// but replaces input fields with styled text displays.
class ReportDetailView extends ConsumerWidget {
  final ReportModel report;

  const ReportDetailView({super.key, required this.report});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Try to resolve circle name from the circles provider
    final circlesAsync = ref.watch(circlesProvider);
    String circleName = report.circleId;
    circlesAsync.whenData((circles) {
      for (final c in circles) {
        if (c.id == report.circleId) {
          circleName = c.circleName;
          break;
        }
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(circleName),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              children: [
                // ── Report header ─────────────────────────
                _ReportHeader(
                  circleName: circleName,
                  report: report,
                ),
                const SizedBox(height: 20),

                // ── Section 1: Manpower ───────────────────
                _ManpowerDetail(report: report),
                const SizedBox(height: 16),

                // ── Section 2: Activities ─────────────────
                _ActivitiesDetail(report: report),
                const SizedBox(height: 16),

                // ── Section 3: Statistics ─────────────────
                _StatisticsDetail(report: report),
                const SizedBox(height: 16),

                // ── Section 4: Comments ───────────────────
                _CommentsDetail(report: report),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// Report Header
// ═══════════════════════════════════════════════════════════════

class _ReportHeader extends StatelessWidget {
  final String circleName;
  final ReportModel report;

  const _ReportHeader({required this.circleName, required this.report});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outline, width: 0.5),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.check_circle_rounded,
              size: 26,
              color: AppColors.success,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _formatMonth(report.monthYear),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  report.submittedAt != null
                      ? 'Submitted on ${_formatDateTime(report.submittedAt!)}'
                      : 'Submitted',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              report.status.toUpperCase(),
              style: theme.textTheme.labelSmall?.copyWith(
                color: AppColors.success,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime dt) {
    final day = dt.day.toString().padLeft(2, '0');
    final month = dt.month.toString().padLeft(2, '0');
    final year = dt.year;
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$day/$month/$year at $hour:$minute';
  }
}

// ═══════════════════════════════════════════════════════════════
// Read-Only Data Row
// ═══════════════════════════════════════════════════════════════

/// A read-only row displaying a category title and its field values.
class _DataRow extends StatelessWidget {
  final String title;
  final List<_FieldValue> fields;

  const _DataRow({required this.title, required this.fields});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.onBackground,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (int i = 0; i < fields.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        Text(
                          fields[i].label,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.onSurfaceVariant,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${fields[i].value}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _FieldValue {
  final String label;
  final int value;
  const _FieldValue(this.label, this.value);
}

// ═══════════════════════════════════════════════════════════════
// Section Details
// ═══════════════════════════════════════════════════════════════

class _ManpowerDetail extends StatelessWidget {
  final ReportModel report;
  const _ManpowerDetail({required this.report});

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Afradi Quwat (Manpower)',
      icon: Icons.people_alt_rounded,
      child: Column(
        children: [
          _DataRow(title: 'Ruqafa', fields: [
            _FieldValue('Total', report.manpower['ruqafa']?['total'] ?? 0),
            _FieldValue(
                'Increase', report.manpower['ruqafa']?['increase'] ?? 0),
            _FieldValue(
                'Decrease', report.manpower['ruqafa']?['decrease'] ?? 0),
          ]),
          _DataRow(title: 'Karkunan', fields: [
            _FieldValue('Total', report.manpower['karkunan']?['total'] ?? 0),
            _FieldValue(
                'Increase', report.manpower['karkunan']?['increase'] ?? 0),
            _FieldValue(
                'Decrease', report.manpower['karkunan']?['decrease'] ?? 0),
          ]),
          _DataRow(title: 'Circle Karkunan', fields: [
            _FieldValue(
                'Total', report.manpower['circle_karkunan']?['total'] ?? 0),
            _FieldValue('Increase',
                report.manpower['circle_karkunan']?['increase'] ?? 0),
            _FieldValue('Decrease',
                report.manpower['circle_karkunan']?['decrease'] ?? 0),
          ]),
        ],
      ),
    );
  }
}

class _ActivitiesDetail extends StatelessWidget {
  final ReportModel report;
  const _ActivitiesDetail({required this.report});

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Sargarmian (Activities)',
      icon: Icons.event_note_rounded,
      child: Column(
        children: [
          _DataRow(title: 'Circle Meeting', fields: [
            _FieldValue('Planned',
                report.activities['circle_meeting']?['planned'] ?? 0),
            _FieldValue(
                'Held', report.activities['circle_meeting']?['held'] ?? 0),
            _FieldValue('Attendance',
                report.activities['circle_meeting']?['attendance_circle'] ?? 0),
          ]),
          _DataRow(title: 'Dars-e-Quran', fields: [
            _FieldValue(
                'Planned', report.activities['dars_e_quran']?['planned'] ?? 0),
            _FieldValue(
                'Held', report.activities['dars_e_quran']?['held'] ?? 0),
            _FieldValue('Attendance',
                report.activities['dars_e_quran']?['attendance_circle'] ?? 0),
          ]),
          _DataRow(title: 'Rawabit Party', fields: [
            _FieldValue(
                'Planned', report.activities['rawabit_party']?['planned'] ?? 0),
            _FieldValue(
                'Held', report.activities['rawabit_party']?['held'] ?? 0),
            _FieldValue('Attendance',
                report.activities['rawabit_party']?['attendance_circle'] ?? 0),
          ]),
        ],
      ),
    );
  }
}

class _StatisticsDetail extends StatelessWidget {
  final ReportModel report;
  const _StatisticsDetail({required this.report});

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Statistics & Literature',
      icon: Icons.bar_chart_rounded,
      child: Column(
        children: [
          _DataRow(title: 'Rawabit', fields: [
            _FieldValue('Total', report.statistics['rawabit_total'] ?? 0),
            _FieldValue('Increase', report.statistics['rawabit_increase'] ?? 0),
          ]),
          _DataRow(title: 'Ijtima-e-Aam', fields: [
            _FieldValue(
                'Avg Attendance',
                report.statistics['ijtima_aam_attendance'] ?? 0),
          ]),
          _DataRow(title: 'Library', fields: [
            _FieldValue('Books Count', report.statistics['library_books'] ?? 0),
          ]),
        ],
      ),
    );
  }
}

class _CommentsDetail extends StatelessWidget {
  final ReportModel report;
  const _CommentsDetail({required this.report});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final programs = report.comments['programs_attended'] ?? '';
    final general = report.comments['general_comments'] ?? '';

    return SectionCard(
      title: 'Tabsara (Comments)',
      icon: Icons.comment_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CommentBlock(
            label: 'Programs Attended',
            text: programs.isEmpty ? 'No programs listed.' : programs,
          ),
          const SizedBox(height: 16),
          _CommentBlock(
            label: 'General Comments',
            text: general.isEmpty ? 'No comments.' : general,
          ),
        ],
      ),
    );
  }
}

class _CommentBlock extends StatelessWidget {
  final String label;
  final String text;

  const _CommentBlock({required this.label, required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.onBackground,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.onSurface,
              height: 1.6,
            ),
          ),
        ),
      ],
    );
  }
}
