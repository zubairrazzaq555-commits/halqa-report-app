import 'package:cloud_firestore/cloud_firestore.dart';

/// Read-only model representing a submitted monthly report
/// fetched from the Firestore `reports` collection.
class ReportModel {
  final String id;
  final String circleId;
  final String halqaId;
  final String monthYear;
  final String status;
  final DateTime? submittedAt;
  final Map<String, Map<String, int>> manpower;
  final Map<String, Map<String, int>> activities;
  final Map<String, int> statistics;
  final Map<String, String> comments;

  const ReportModel({
    required this.id,
    required this.circleId,
    required this.halqaId,
    required this.monthYear,
    required this.status,
    this.submittedAt,
    required this.manpower,
    required this.activities,
    required this.statistics,
    required this.comments,
  });

  /// Parse a Firestore document snapshot into a [ReportModel].
  factory ReportModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data()!;
    return ReportModel.fromMap(doc.id, data);
  }

  /// Parse a plain map (e.g., from a query snapshot) into a [ReportModel].
  factory ReportModel.fromMap(String id, Map<String, dynamic> data) {
    return ReportModel(
      id: id,
      circleId: data['circle_id'] as String? ?? '',
      halqaId: data['halqa_id'] as String? ?? '',
      monthYear: data['month_year'] as String? ?? '',
      status: data['status'] as String? ?? 'unknown',
      submittedAt: _parseTimestamp(data['submitted_at']),
      manpower: _parseNestedIntMap(data['manpower']),
      activities: _parseNestedIntMap(data['activities']),
      statistics: _parseFlatIntMap(data['statistics']),
      comments: _parseFlatStringMap(data['comments']),
    );
  }

  // ── Parsing helpers ─────────────────────────────────────────

  static DateTime? _parseTimestamp(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }

  /// Parse `Map<String, Map<String, int>>` from Firestore dynamic maps.
  static Map<String, Map<String, int>> _parseNestedIntMap(dynamic raw) {
    if (raw is! Map) return {};
    final result = <String, Map<String, int>>{};
    for (final entry in raw.entries) {
      final key = entry.key as String;
      final inner = entry.value;
      if (inner is Map) {
        result[key] = inner.map(
          (k, v) => MapEntry(k as String, (v as num?)?.toInt() ?? 0),
        );
      }
    }
    return result;
  }

  /// Parse `Map<String, int>` from Firestore dynamic map.
  static Map<String, int> _parseFlatIntMap(dynamic raw) {
    if (raw is! Map) return {};
    return raw.map(
      (k, v) => MapEntry(k as String, (v as num?)?.toInt() ?? 0),
    );
  }

  /// Parse `Map<String, String>` from Firestore dynamic map.
  static Map<String, String> _parseFlatStringMap(dynamic raw) {
    if (raw is! Map) return {};
    return raw.map(
      (k, v) => MapEntry(k as String, (v as String?) ?? ''),
    );
  }

  @override
  String toString() =>
      'ReportModel(id: $id, circle: $circleId, month: $monthYear)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReportModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
