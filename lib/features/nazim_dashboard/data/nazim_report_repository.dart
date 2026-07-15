import 'package:cloud_firestore/cloud_firestore.dart';

import '../../circle_reporting/domain/report_model.dart';

/// Repository handling Firestore read operations for the Nazim's
/// report statistics and review workflows.
class NazimReportRepository {
  final FirebaseFirestore _firestore;

  NazimReportRepository({required FirebaseFirestore firestore})
      : _firestore = firestore;

  /// Returns a real-time stream of submitted reports for the given
  /// [halqaId] and [monthYear].
  ///
  /// Filters by `halqa_id == halqaId` AND `month_year == monthYear`.
  /// Updates automatically when a circle submits or re-submits.
  Stream<List<ReportModel>> getReports(String halqaId, String monthYear) {
    return _firestore
        .collection('reports')
        .where('halqa_id', isEqualTo: halqaId)
        .where('month_year', isEqualTo: monthYear)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ReportModel.fromFirestore(doc))
          .toList();
    });
  }
}
