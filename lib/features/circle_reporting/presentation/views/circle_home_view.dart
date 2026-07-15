import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/auth_controller.dart';
import '../form_controller.dart';
import '../widgets/section_card.dart';
import '../widgets/numeric_input_row.dart';
import '../widgets/labeled_text_field.dart';

/// Month names for display.
const _monthNames = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

/// Returns a human-readable month string like "July 2026".
String _formatMonthYear(String monthYear) {
  final parts = monthYear.split('-');
  if (parts.length != 2) return monthYear;
  final month = int.tryParse(parts[0]) ?? 1;
  final year = parts[1];
  return '${_monthNames[month - 1]} $year';
}

/// Main reporting screen for the Circle role.
///
/// Contains four form sections (Manpower, Activities, Statistics, Comments)
/// inside a scrollable layout with a submit button wired to Firestore.
class CircleHomeView extends ConsumerWidget {
  const CircleHomeView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final formState = ref.watch(reportFormProvider);
    final draft = formState.draft;
    final controller = ref.read(reportFormProvider.notifier);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    // ── Reactive listeners for submission results ────────
    ref.listen<ReportFormState>(reportFormProvider, (prev, next) {
      // Show error snackbar
      if (next.errorMessage != null &&
          next.errorMessage != prev?.errorMessage) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(next.errorMessage!),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          );
      }

      // Show success dialog
      if (next.submitted && !(prev?.submitted ?? false)) {
        _showSuccessDialog(context, ref);
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text('Monthly Report — ${_formatMonthYear(draft.monthYear)}'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Sign Out',
            onPressed: () =>
                ref.read(authControllerProvider.notifier).signOut(),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Scrollable form body ─────────────────────────
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + bottomInset),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    children: [
                      // Welcome header
                      _buildWelcomeHeader(
                        context,
                        authState.user?.name ?? 'Circle',
                      ),
                      const SizedBox(height: 20),

                      // Section 1: Manpower
                      _ManpowerSection(draft: draft, controller: controller),
                      const SizedBox(height: 16),

                      // Section 2: Activities
                      _ActivitiesSection(draft: draft, controller: controller),
                      const SizedBox(height: 16),

                      // Section 3: Statistics
                      _StatisticsSection(draft: draft, controller: controller),
                      const SizedBox(height: 16),

                      // Section 4: Comments
                      _CommentsSection(draft: draft, controller: controller),
                      const SizedBox(height: 24),

                      // Submit button
                      _buildSubmitButton(context, ref, formState),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeHeader(BuildContext context, String name) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.edit_note_rounded,
            size: 24,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome, $name',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                'Fill in your monthly report below.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton(
    BuildContext context,
    WidgetRef ref,
    ReportFormState formState,
  ) {
    final isSubmitting = formState.isSubmitting;

    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton.icon(
        onPressed: isSubmitting
            ? null
            : () => ref.read(reportFormProvider.notifier).submitReport(),
        icon: isSubmitting
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
            : const Icon(Icons.send_rounded, size: 20),
        label: Text(isSubmitting ? 'Submitting...' : 'Review & Submit'),
      ),
    );
  }

  void _showSuccessDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          contentPadding: const EdgeInsets.fromLTRB(24, 28, 24, 8),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Success icon
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  size: 44,
                  color: AppColors.success,
                ),
              ),
              const SizedBox(height: 20),

              // Title
              Text(
                'Report Submitted',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.onBackground,
                ),
              ),
              const SizedBox(height: 10),

              // Message
              Text(
                'Your monthly report has been successfully sent '
                'to the Halqa Nazim.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 4),
            ],
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  ref.read(reportFormProvider.notifier).clearSubmitted();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.success,
                ),
                child: const Text('OK'),
              ),
            ),
          ],
          actionsPadding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
        );
      },
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// Section 1: Afradi Quwat (Manpower)
// ═══════════════════════════════════════════════════════════════

class _ManpowerSection extends StatelessWidget {
  final dynamic draft;
  final ReportFormController controller;

  const _ManpowerSection({required this.draft, required this.controller});

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Afradi Quwat (Manpower)',
      icon: Icons.people_alt_rounded,
      child: Column(
        children: [
          NumericInputRow(
            title: 'Ruqafa',
            fields: [
              NumericField(
                label: 'Total',
                value: draft.manpower['ruqafa']!['total']!,
                onChanged: (v) =>
                    controller.updateManpower('ruqafa', 'total', v),
              ),
              NumericField(
                label: 'Increase',
                value: draft.manpower['ruqafa']!['increase']!,
                onChanged: (v) =>
                    controller.updateManpower('ruqafa', 'increase', v),
              ),
              NumericField(
                label: 'Decrease',
                value: draft.manpower['ruqafa']!['decrease']!,
                onChanged: (v) =>
                    controller.updateManpower('ruqafa', 'decrease', v),
              ),
            ],
          ),
          NumericInputRow(
            title: 'Karkunan',
            fields: [
              NumericField(
                label: 'Total',
                value: draft.manpower['karkunan']!['total']!,
                onChanged: (v) =>
                    controller.updateManpower('karkunan', 'total', v),
              ),
              NumericField(
                label: 'Increase',
                value: draft.manpower['karkunan']!['increase']!,
                onChanged: (v) =>
                    controller.updateManpower('karkunan', 'increase', v),
              ),
              NumericField(
                label: 'Decrease',
                value: draft.manpower['karkunan']!['decrease']!,
                onChanged: (v) =>
                    controller.updateManpower('karkunan', 'decrease', v),
              ),
            ],
          ),
          NumericInputRow(
            title: 'Circle Karkunan',
            fields: [
              NumericField(
                label: 'Total',
                value: draft.manpower['circle_karkunan']!['total']!,
                onChanged: (v) =>
                    controller.updateManpower('circle_karkunan', 'total', v),
              ),
              NumericField(
                label: 'Increase',
                value: draft.manpower['circle_karkunan']!['increase']!,
                onChanged: (v) =>
                    controller.updateManpower('circle_karkunan', 'increase', v),
              ),
              NumericField(
                label: 'Decrease',
                value: draft.manpower['circle_karkunan']!['decrease']!,
                onChanged: (v) =>
                    controller.updateManpower('circle_karkunan', 'decrease', v),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// Section 2: Sargarmian (Activities)
// ═══════════════════════════════════════════════════════════════

class _ActivitiesSection extends StatelessWidget {
  final dynamic draft;
  final ReportFormController controller;

  const _ActivitiesSection({required this.draft, required this.controller});

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Sargarmian (Activities)',
      icon: Icons.event_note_rounded,
      child: Column(
        children: [
          NumericInputRow(
            title: 'Circle Meeting',
            fields: [
              NumericField(
                label: 'Planned',
                value: draft.activities['circle_meeting']!['planned']!,
                onChanged: (v) =>
                    controller.updateActivity('circle_meeting', 'planned', v),
              ),
              NumericField(
                label: 'Held',
                value: draft.activities['circle_meeting']!['held']!,
                onChanged: (v) =>
                    controller.updateActivity('circle_meeting', 'held', v),
              ),
              NumericField(
                label: 'Attendance',
                value:
                    draft.activities['circle_meeting']!['attendance_circle']!,
                onChanged: (v) => controller.updateActivity(
                    'circle_meeting', 'attendance_circle', v),
              ),
            ],
          ),
          NumericInputRow(
            title: 'Dars-e-Quran',
            fields: [
              NumericField(
                label: 'Planned',
                value: draft.activities['dars_e_quran']!['planned']!,
                onChanged: (v) =>
                    controller.updateActivity('dars_e_quran', 'planned', v),
              ),
              NumericField(
                label: 'Held',
                value: draft.activities['dars_e_quran']!['held']!,
                onChanged: (v) =>
                    controller.updateActivity('dars_e_quran', 'held', v),
              ),
              NumericField(
                label: 'Attendance',
                value:
                    draft.activities['dars_e_quran']!['attendance_circle']!,
                onChanged: (v) => controller.updateActivity(
                    'dars_e_quran', 'attendance_circle', v),
              ),
            ],
          ),
          NumericInputRow(
            title: 'Rawabit Party',
            fields: [
              NumericField(
                label: 'Planned',
                value: draft.activities['rawabit_party']!['planned']!,
                onChanged: (v) =>
                    controller.updateActivity('rawabit_party', 'planned', v),
              ),
              NumericField(
                label: 'Held',
                value: draft.activities['rawabit_party']!['held']!,
                onChanged: (v) =>
                    controller.updateActivity('rawabit_party', 'held', v),
              ),
              NumericField(
                label: 'Attendance',
                value:
                    draft.activities['rawabit_party']!['attendance_circle']!,
                onChanged: (v) => controller.updateActivity(
                    'rawabit_party', 'attendance_circle', v),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// Section 3: Statistics / Literature
// ═══════════════════════════════════════════════════════════════

class _StatisticsSection extends StatelessWidget {
  final dynamic draft;
  final ReportFormController controller;

  const _StatisticsSection({required this.draft, required this.controller});

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Statistics & Literature',
      icon: Icons.bar_chart_rounded,
      child: Column(
        children: [
          NumericInputRow(
            title: 'Rawabit',
            fields: [
              NumericField(
                label: 'Total',
                value: draft.statistics['rawabit_total']!,
                onChanged: (v) =>
                    controller.updateStatistic('rawabit_total', v),
              ),
              NumericField(
                label: 'Increase',
                value: draft.statistics['rawabit_increase']!,
                onChanged: (v) =>
                    controller.updateStatistic('rawabit_increase', v),
              ),
            ],
          ),
          NumericInputRow(
            title: 'Ijtima-e-Aam',
            fields: [
              NumericField(
                label: 'Avg Attendance',
                value: draft.statistics['ijtima_aam_attendance']!,
                onChanged: (v) =>
                    controller.updateStatistic('ijtima_aam_attendance', v),
              ),
            ],
          ),
          NumericInputRow(
            title: 'Library',
            fields: [
              NumericField(
                label: 'Books Count',
                value: draft.statistics['library_books']!,
                onChanged: (v) =>
                    controller.updateStatistic('library_books', v),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// Section 4: Tabsara (Comments)
// ═══════════════════════════════════════════════════════════════

class _CommentsSection extends StatelessWidget {
  final dynamic draft;
  final ReportFormController controller;

  const _CommentsSection({required this.draft, required this.controller});

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Tabsara (Comments)',
      icon: Icons.comment_rounded,
      child: Column(
        children: [
          LabeledTextField(
            label: 'Programs Attended',
            hintText: 'List any programs or events attended this month...',
            value: draft.comments['programs_attended']!,
            onChanged: (v) =>
                controller.updateComment('programs_attended', v),
          ),
          LabeledTextField(
            label: 'General Comments',
            hintText: 'Any additional notes or observations...',
            value: draft.comments['general_comments']!,
            onChanged: (v) =>
                controller.updateComment('general_comments', v),
          ),
        ],
      ),
    );
  }
}
