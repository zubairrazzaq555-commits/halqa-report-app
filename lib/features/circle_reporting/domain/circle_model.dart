import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a Circle entity within a Halqa.
///
/// Each circle has a permanent [id] and a dynamic [accessCode]
/// that can be reset by the Halqa Nazim.
class Circle {
  final String id;
  final String circleName;
  final String halqaId;
  final String accessCode;
  final DateTime? lastLogin;

  const Circle({
    required this.id,
    required this.circleName,
    required this.halqaId,
    required this.accessCode,
    this.lastLogin,
  });

  /// Create a [Circle] from a Firestore document snapshot.
  factory Circle.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return Circle(
      id: doc.id,
      circleName: data['name'] as String? ?? '',
      halqaId: data['halqa_id'] as String? ?? '',
      accessCode: data['access_code'] as String? ?? '',
      lastLogin: _parseTimestamp(data['last_login']),
    );
  }

  /// Create a [Circle] from a plain map (e.g., from a query snapshot).
  factory Circle.fromMap(String id, Map<String, dynamic> data) {
    return Circle(
      id: id,
      circleName: data['name'] as String? ?? '',
      halqaId: data['halqa_id'] as String? ?? '',
      accessCode: data['access_code'] as String? ?? '',
      lastLogin: _parseTimestamp(data['last_login']),
    );
  }

  /// Convert to a Firestore-compatible map.
  Map<String, dynamic> toMap() {
    return {
      'name': circleName,
      'halqa_id': halqaId,
      'access_code': accessCode,
      if (lastLogin != null) 'last_login': Timestamp.fromDate(lastLogin!),
    };
  }

  /// Safely parse a Firestore Timestamp or null.
  static DateTime? _parseTimestamp(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }

  Circle copyWith({
    String? id,
    String? circleName,
    String? halqaId,
    String? accessCode,
    DateTime? lastLogin,
  }) {
    return Circle(
      id: id ?? this.id,
      circleName: circleName ?? this.circleName,
      halqaId: halqaId ?? this.halqaId,
      accessCode: accessCode ?? this.accessCode,
      lastLogin: lastLogin ?? this.lastLogin,
    );
  }

  @override
  String toString() =>
      'Circle(id: $id, name: $circleName, halqaId: $halqaId)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Circle &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
