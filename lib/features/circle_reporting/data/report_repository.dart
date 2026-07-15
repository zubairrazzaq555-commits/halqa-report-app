import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/report_draft.dart';

/// Repository handling Firestore operations for monthly report submissions.
class ReportRepository {
  final FirebaseFirestore _firestore;

  ReportRepository({required FirebaseFirestore firestore})
      : _firestore = firestore;

  /// Submit a completed [ReportDraft] to the `reports` Firestore collection.
  ///
  /// Generates a Firestore document with:
  /// - All form data (manpower, activities, statistics, comments)
  /// - Metadata: [circleId], [halqaId], month_year, status, submitted_at
  ///
  /// Throws on Firestore failure.
  Future<void> submitReport({
    required ReportDraft draft,
    required String circleId,
    required String halqaId,
  }) async {
    final payload = <String, dynamic>{
      // ── Metadata ──────────────────────────────────────
      'circle_id': circleId,
      'halqa_id': halqaId,
      'month_year': draft.monthYear,
      'status': 'submitted',
      'submitted_at': FieldValue.serverTimestamp(),

      // ── Manpower ──────────────────────────────────────
      'manpower': draft.manpower.map(
        (category, fields) => MapEntry(
          category,
          fields.map((k, v) => MapEntry(k, v)),
        ),
      ),

      // ── Activities ────────────────────────────────────
      'activities': draft.activities.map(
        (category, fields) => MapEntry(
          category,
          fields.map((k, v) => MapEntry(k, v)),
        ),
      ),

      // ── Statistics ────────────────────────────────────
      'statistics': Map<String, dynamic>.from(draft.statistics),

      // ── Comments ──────────────────────────────────────
      'comments': Map<String, dynamic>.from(draft.comments),
    };

    // Use a deterministic doc ID: circleId_monthYear
    // This prevents duplicate submissions for the same month.
    final docId = '${circleId}_${draft.monthYear}';

    await _firestore.collection('reports').doc(docId).set(
          payload,
          SetOptions(merge: false),
        );
  }
}
