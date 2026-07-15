import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../circle_reporting/domain/report_model.dart';
import '../../../../core/router/app_router.dart';
import '../../domain/export_service.dart';
import '../nazim_providers.dart';
import '../statistics_providers.dart';

/// Month names for dropdown display.
const _monthNames = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

/// Generate a list of selectable months (current + past 11 months).
List<String> _generateMonthOptions() {
  final now = DateTime.now();
  final options = <String>[];
  for (int i = 0; i < 12; i++) {
    final date = DateTime(now.year, now.month - i);
    final month = date.month.toString().padLeft(2, '0');
    options.add('$month-${date.year}');
  }
  return options;
}

/// Format "MM-YYYY" to "January 2026".
String _formatMonth(String monthYear) {
  final parts = monthYear.split('-');
  if (parts.length != 2) return monthYear;
  final month = int.tryParse(parts[0]) ?? 1;
  return '${_monthNames[month - 1]} ${parts[1]}';
}

/// Statistics & reports view for the Nazim.
///
/// Shows aggregated statistics for the selected month,
/// a list of submitted reports, and navigation to individual reports.
/// Includes export actions for CSV and PDF.
class NazimReportsView extends ConsumerStatefulWidget {
  const NazimReportsView({super.key});

  @override
  ConsumerState<NazimReportsView> createState() => _NazimReportsViewState();
}

class _NazimReportsViewState extends ConsumerState<NazimReportsView> {
  bool _isExporting = false;

  Future<void> _exportCsv(
    List<ReportModel> reports,
    String monthYear,
    Map<String, String> circleNames,
  ) async {
    if (_isExporting) return;
    setState(() => _isExporting = true);
    try {
      final service = ExportService();
      final result = await service.exportToCsv(
        reports,
        monthYear,
        circleNames: circleNames,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              result.startsWith('/')
                  ? 'CSV saved to: $result'
                  : result.contains('\\')
                      ? 'CSV saved to: $result'
                      : 'CSV exported successfully!',
            ),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Export failed: $e'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _exportPdf(
    List<ReportModel> reports,
    String monthYear,
  ) async {
    if (_isExporting) return;
    setState(() => _isExporting = true);
    try {
      final service = ExportService();
      await service.exportSummaryToPdf(reports, monthYear);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('PDF export failed: $e'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedMonth = ref.watch(selectedMonthProvider);
    final reportsAsync = ref.watch(nazimReportsProvider);
    final stats = ref.watch(reportStatisticsProvider);
    final circles = ref.watch(circlesProvider);

    // Build a circle name lookup map
    final circleNames = <String, String>{};
    circles.whenData((list) {
      for (final c in list) {
        circleNames[c.id] = c.circleName;
      }
    });

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Month selector + Export menu ─────────────
              Row(
                children: [
                  Expanded(
                    child: _MonthSelector(
                      selected: selectedMonth,
                      onChanged: (v) =>
                          ref.read(selectedMonthProvider.notifier).state = v,
                    ),
                  ),
                  const SizedBox(width: 12),
                  _ExportMenu(
                    isExporting: _isExporting,
                    onExportCsv: () {
                      final reports = reportsAsync.valueOrNull ?? [];
                      if (reports.isEmpty) {
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              content: const Text(
                                  'No reports to export for this month.'),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          );
                        return;
                      }
                      _exportCsv(reports, selectedMonth, circleNames);
                    },
                    onExportPdf: () {
                      final reports = reportsAsync.valueOrNull ?? [];
                      if (reports.isEmpty) {
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              content: const Text(
                                  'No reports to export for this month.'),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          );
                        return;
                      }
                      _exportPdf(reports, selectedMonth);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // ── Summary cards ──────────────────────────────
              reportsAsync.when(
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(40),
                    child:
                        CircularProgressIndicator(color: AppColors.primary),
                  ),
                ),
                error: (error, _) => _buildError(context, ref, error),
                data: (reports) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SummaryGrid(stats: stats),
                    const SizedBox(height: 24),

                    // ── Reports list ─────────────────────────
                    Text(
                      'Submitted Reports (${reports.length})',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 12),

                    if (reports.isEmpty)
                      _buildEmptyReports(context)
                    else
                      _ReportsList(
                        reports: reports,
                        circleNames: circleNames,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildError(BuildContext context, WidgetRef ref, Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded,
                size: 56, color: AppColors.error),
            const SizedBox(height: 16),
            Text('Failed to load reports',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              error.toString().replaceFirst('Exception: ', ''),
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () => ref.invalidate(nazimReportsProvider),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyReports(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outline, width: 0.5),
      ),
      child: Column(
        children: [
          Icon(Icons.inbox_rounded, size: 48, color: AppColors.disabled),
          const SizedBox(height: 12),
          Text(
            'No reports submitted for this month yet.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// Export Menu Button
// ═══════════════════════════════════════════════════════════════

class _ExportMenu extends StatelessWidget {
  final bool isExporting;
  final VoidCallback onExportCsv;
  final VoidCallback onExportPdf;

  const _ExportMenu({
    required this.isExporting,
    required this.onExportCsv,
    required this.onExportPdf,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.outline, width: 0.5),
      ),
      child: isExporting
          ? const SizedBox(
              width: 48,
              height: 48,
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: AppColors.primary,
                  ),
                ),
              ),
            )
          : PopupMenuButton<String>(
              icon: const Icon(
                Icons.file_download_rounded,
                color: AppColors.primary,
              ),
              tooltip: 'Export Reports',
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              onSelected: (value) {
                if (value == 'csv') {
                  onExportCsv();
                } else if (value == 'pdf') {
                  onExportPdf();
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'csv',
                  child: Row(
                    children: [
                      Icon(Icons.table_chart_rounded,
                          size: 20, color: AppColors.primary),
                      const SizedBox(width: 12),
                      const Text('Export to Excel (CSV)'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'pdf',
                  child: Row(
                    children: [
                      Icon(Icons.picture_as_pdf_rounded,
                          size: 20, color: AppColors.error),
                      const SizedBox(width: 12),
                      const Text('Export Summary to PDF'),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// Month Selector Dropdown
// ═══════════════════════════════════════════════════════════════

class _MonthSelector extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;

  const _MonthSelector({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final months = _generateMonthOptions();
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.outline, width: 0.5),
      ),
      child: Row(
        children: [
          const Icon(Icons.calendar_month_rounded,
              size: 20, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: selected,
                isExpanded: true,
                icon: const Icon(Icons.keyboard_arrow_down_rounded),
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.onBackground,
                ),
                items: months.map((m) {
                  return DropdownMenuItem(
                    value: m,
                    child: Text(_formatMonth(m)),
                  );
                }).toList(),
                onChanged: (v) {
                  if (v != null) onChanged(v);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// Summary Statistics Grid
// ═══════════════════════════════════════════════════════════════

class _SummaryGrid extends StatelessWidget {
  final ReportStatistics stats;

  const _SummaryGrid({required this.stats});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final crossAxisCount =
        screenWidth >= 1200 ? 4 : (screenWidth >= 800 ? 3 : 2);

    final cards = [
      _StatData('Reports', '${stats.totalCircles}', Icons.description_rounded),
      _StatData('Ruqafa', '${stats.totalRuqafa}', Icons.people_rounded),
      _StatData('Karkunan', '${stats.totalKarkunan}', Icons.groups_rounded),
      _StatData('Activities Held', '${stats.totalActivitiesHeld}',
          Icons.event_available_rounded),
      _StatData('Meetings Held', '${stats.totalMeetingsHeld}',
          Icons.meeting_room_rounded),
      _StatData(
          'Dars Held', '${stats.totalDarsHeld}', Icons.menu_book_rounded),
      _StatData('Rawabit', '${stats.totalRawabit}',
          Icons.connect_without_contact_rounded),
      _StatData('Library Books', '${stats.totalLibraryBooks}',
          Icons.local_library_rounded),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.5,
      ),
      itemCount: cards.length,
      itemBuilder: (context, index) => _StatCard(data: cards[index]),
    );
  }
}

class _StatData {
  final String label;
  final String value;
  final IconData icon;
  const _StatData(this.label, this.value, this.icon);
}

class _StatCard extends StatefulWidget {
  final _StatData data;

  const _StatCard({required this.data});

  @override
  State<_StatCard> createState() => _StatCardState();
}

class _StatCardState extends State<_StatCard> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        transform:
            _hovering ? (Matrix4.identity()..scale(1.03)) : Matrix4.identity(),
        transformAlignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _hovering
                ? [AppColors.primaryLight, AppColors.primary]
                : [AppColors.primary, AppColors.primaryLight],
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: _hovering
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(widget.data.icon, size: 22, color: Colors.white70),
            const Spacer(),
            Text(
              widget.data.value,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              widget.data.label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: Colors.white70,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// Submitted Reports List
// ═══════════════════════════════════════════════════════════════

class _ReportsList extends StatelessWidget {
  final List<ReportModel> reports;
  final Map<String, String> circleNames;

  const _ReportsList({required this.reports, required this.circleNames});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: reports.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final report = reports[index];
        return _ReportListItem(
          report: report,
          circleName: circleNames[report.circleId] ?? report.circleId,
        );
      },
    );
  }
}

class _ReportListItem extends StatefulWidget {
  final ReportModel report;
  final String circleName;

  const _ReportListItem({required this.report, required this.circleName});

  @override
  State<_ReportListItem> createState() => _ReportListItemState();
}

class _ReportListItemState extends State<_ReportListItem> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: _hovering
              ? AppColors.primary.withValues(alpha: 0.04)
              : AppColors.cardBackground,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: _hovering ? AppColors.primary.withValues(alpha: 0.3) : AppColors.outline,
            width: _hovering ? 1.0 : 0.5,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            splashFactory: NoSplash.splashFactory,
            onTap: () {
              context.push(AppRoutes.reportDetail, extra: widget.report);
            },
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.check_circle_outline_rounded,
                      size: 22,
                      color: AppColors.success,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.circleName,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.report.submittedAt != null
                              ? 'Submitted ${_formatDate(widget.report.submittedAt!)}'
                              : 'Submitted',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: _hovering
                        ? AppColors.primary
                        : AppColors.disabled,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final day = dt.day.toString().padLeft(2, '0');
    final month = dt.month.toString().padLeft(2, '0');
    return '$day/$month/${dt.year}';
  }
}
