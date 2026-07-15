import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/data/auth_providers.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/report_repository.dart';
import '../domain/report_draft.dart';

/// Returns the current month formatted as "MM-YYYY".
String _currentMonthYear() {
  final now = DateTime.now();
  final month = now.month.toString().padLeft(2, '0');
  return '$month-${now.year}';
}

/// Combined state for the report form: draft data + submission status.
class ReportFormState {
  final ReportDraft draft;
  final bool isSubmitting;
  final String? errorMessage;
  final bool submitted;

  const ReportFormState({
    required this.draft,
    this.isSubmitting = false,
    this.errorMessage,
    this.submitted = false,
  });

  ReportFormState copyWith({
    ReportDraft? draft,
    bool? isSubmitting,
    String? errorMessage,
    bool? submitted,
    bool clearError = false,
    bool clearSubmitted = false,
  }) {
    return ReportFormState(
      draft: draft ?? this.draft,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      submitted: clearSubmitted ? false : (submitted ?? this.submitted),
    );
  }
}

/// Manages the [ReportDraft] form state and handles submission to Firestore.
///
/// All draft updates are immutable — each setter produces a new [ReportFormState]
/// instance via the `with*` helpers on the model.
class ReportFormController extends Notifier<ReportFormState> {
  @override
  ReportFormState build() {
    return ReportFormState(
      draft: ReportDraft.empty(_currentMonthYear()),
    );
  }

  // ── Draft accessors (convenience) ─────────────────────────

  ReportDraft get _draft => state.draft;

  void _updateDraft(ReportDraft newDraft) {
    state = state.copyWith(draft: newDraft, clearError: true, clearSubmitted: true);
  }

  // ── Manpower ──────────────────────────────────────────────

  /// Update a single field within a manpower category.
  ///
  /// [category] is one of: `ruqafa`, `karkunan`, `circle_karkunan`.
  /// [field] is one of: `total`, `increase`, `decrease`.
  void updateManpower(String category, String field, int value) {
    _updateDraft(_draft.withManpower(category, field, value));
  }

  // ── Activities ────────────────────────────────────────────

  /// Update a single field within an activity category.
  ///
  /// [category] is one of: `circle_meeting`, `dars_e_quran`, `rawabit_party`.
  /// [field] is one of: `planned`, `held`, `attendance_circle`.
  void updateActivity(String category, String field, int value) {
    _updateDraft(_draft.withActivity(category, field, value));
  }

  // ── Statistics ────────────────────────────────────────────

  /// Update a single statistic field.
  ///
  /// [field] is one of: `rawabit_total`, `rawabit_increase`,
  /// `ijtima_aam_attendance`, `library_books`.
  void updateStatistic(String field, int value) {
    _updateDraft(_draft.withStatistic(field, value));
  }

  // ── Comments ──────────────────────────────────────────────

  /// Update a comment field.
  ///
  /// [field] is one of: `programs_attended`, `general_comments`.
  void updateComment(String field, String value) {
    _updateDraft(_draft.withComment(field, value));
  }

  // ── Submission ────────────────────────────────────────────

  /// Submit the current draft to Firestore.
  ///
  /// Reads the current user's `uid` (circleId) and `halqaId` from
  /// [AuthController]. Returns `true` on success, `false` on failure.
  Future<bool> submitReport() async {
    // Read auth state
    final authState = ref.read(authControllerProvider);
    final user = authState.user;

    if (user == null) {
      state = state.copyWith(
        errorMessage: 'You must be logged in to submit a report.',
      );
      return false;
    }

    final circleId = user.uid;
    final halqaId = user.halqaId ?? '';

    // Set loading
    state = state.copyWith(isSubmitting: true, clearError: true);

    try {
      final repository = ref.read(reportRepositoryProvider);

      await repository.submitReport(
        draft: _draft,
        circleId: circleId,
        halqaId: halqaId,
      );

      // Success — reset form to blank state
      state = ReportFormState(
        draft: ReportDraft.empty(_currentMonthYear()),
        submitted: true,
      );
      return true;
    } catch (e) {
      final message = e.toString().replaceFirst('Exception: ', '');
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: 'Submission failed: $message',
      );
      return false;
    }
  }

  // ── Reset ─────────────────────────────────────────────────

  /// Reset the entire form to empty values for the current month.
  void reset() {
    state = ReportFormState(
      draft: ReportDraft.empty(_currentMonthYear()),
    );
  }

  /// Clear the submitted flag (e.g., after showing the success dialog).
  void clearSubmitted() {
    state = state.copyWith(clearSubmitted: true);
  }
}

/// Provider for the [ReportFormController].
final reportFormProvider =
    NotifierProvider<ReportFormController, ReportFormState>(
  ReportFormController.new,
);

/// Provider for the [ReportRepository].
final reportRepositoryProvider = Provider<ReportRepository>((ref) {
  return ReportRepository(firestore: ref.watch(firestoreProvider));
});
