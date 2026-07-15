import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../circle_reporting/domain/circle_model.dart';

/// Repository handling Firestore operations for the Halqa Nazim.
///
/// Provides real-time circle streams and access code management.
class NazimRepository {
  final FirebaseFirestore _firestore;

  NazimRepository({required FirebaseFirestore firestore})
      : _firestore = firestore;

  /// Characters used for generating random access codes.
  static const _codeChars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  // ── Stream circles by Halqa ────────────────────────────────

  /// Returns a real-time stream of all circles belonging to [halqaId].
  ///
  /// The stream emits a new list whenever any circle document in the
  /// halqa is created, updated, or deleted.
  Stream<List<Circle>> getCirclesByHalqa(String halqaId) {
    return _firestore
        .collection('circles')
        .where('halqa_id', isEqualTo: halqaId)
        .orderBy('name')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Circle.fromFirestore(doc))
          .toList();
    });
  }

  // ── Reset access code ──────────────────────────────────────

  /// Generates a new random 6-character alphanumeric access code
  /// and updates the circle document in Firestore.
  ///
  /// Returns the newly generated code on success.
  /// Throws [Exception] on Firestore failure.
  Future<String> resetCircleAccessCode(String circleId) async {
    final newCode = _generateAccessCode();

    await _firestore.collection('circles').doc(circleId).update({
      'access_code': newCode,
    });

    return newCode;
  }

  /// Generate a secure, random 6-character alphanumeric string.
  ///
  /// Uses [Random.secure] and excludes ambiguous characters
  /// (O, 0, 1, I) for readability.
  String _generateAccessCode([int length = 6]) {
    final random = Random.secure();
    return List.generate(
      length,
      (_) => _codeChars[random.nextInt(_codeChars.length)],
    ).join();
  }
}
