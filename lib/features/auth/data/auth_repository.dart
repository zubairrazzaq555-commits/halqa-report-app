import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/app_user.dart';

/// Keys for SharedPreferences circle session persistence.
class _PrefKeys {
  static const circleId = 'circle_session_id';
  static const circleName = 'circle_session_name';
  static const circleHalqaId = 'circle_session_halqa_id';
}

/// Repository handling all authentication logic.
///
/// Supports two auth flows:
/// 1. Firebase Auth (email/password) for admins and nazims.
/// 2. Firestore-based circle code verification with local session persistence.
class AuthRepository {
  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;
  final SharedPreferences _prefs;

  AuthRepository({
    required FirebaseAuth firebaseAuth,
    required FirebaseFirestore firestore,
    required SharedPreferences prefs,
  })  : _firebaseAuth = firebaseAuth,
        _firestore = firestore,
        _prefs = prefs;

  // ── Email/Password Login (Admin & Nazim) ────────────────

  /// Sign in with email and password via Firebase Auth.
  ///
  /// After successful authentication, fetches the user profile from
  /// the `users` Firestore collection to determine their role.
  ///
  /// Throws [FirebaseAuthException] on auth failure.
  /// Throws [Exception] if user profile document is missing.
  Future<AppUser> loginWithEmail(String email, String password) async {
    final credential = await _firebaseAuth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final uid = credential.user?.uid;
    if (uid == null) {
      throw Exception('Authentication failed: no user returned.');
    }

    // Fetch user profile from Firestore
    final userDoc = await _firestore.collection('users').doc(uid).get();
    if (!userDoc.exists || userDoc.data() == null) {
      // Sign out since we can't determine the role
      await _firebaseAuth.signOut();
      throw Exception('User profile not found. Contact your administrator.');
    }

    return AppUser.fromFirestore(uid, userDoc.data()!);
  }

  // ── Circle Code Login ───────────────────────────────────

  /// Authenticate a circle using its permanent ID and dynamic access code.
  ///
  /// Verifies the code against the `circles` Firestore collection.
  /// On success, updates `last_login` and persists the session locally.
  ///
  /// Throws [Exception] if the circle is not found or code is wrong.
  Future<AppUser> loginWithCircleCode(String circleId, String accessCode) async {
    final trimmedId = circleId.trim();
    final trimmedCode = accessCode.trim();

    // Fetch the circle document by its ID
    final circleDoc = await _firestore
        .collection('circles')
        .doc(trimmedId)
        .get();

    if (!circleDoc.exists || circleDoc.data() == null) {
      throw Exception('Circle not found. Please check the Circle ID.');
    }

    final data = circleDoc.data()!;
    final storedCode = data['access_code'] as String? ?? '';

    if (storedCode != trimmedCode) {
      throw Exception('Invalid access code. Please try again.');
    }

    // Update last_login timestamp
    await _firestore.collection('circles').doc(trimmedId).update({
      'last_login': FieldValue.serverTimestamp(),
    });

    final name = data['name'] as String? ?? 'Circle $trimmedId';
    final halqaId = data['halqa_id'] as String?;

    // Persist circle session locally
    await _prefs.setString(_PrefKeys.circleId, trimmedId);
    await _prefs.setString(_PrefKeys.circleName, name);
    if (halqaId != null) {
      await _prefs.setString(_PrefKeys.circleHalqaId, halqaId);
    }

    return AppUser.circle(
      circleId: trimmedId,
      name: name,
      halqaId: halqaId,
    );
  }

  // ── Logout ──────────────────────────────────────────────

  /// Sign out from all auth providers and clear local session data.
  Future<void> logout() async {
    await _firebaseAuth.signOut();
    await _prefs.remove(_PrefKeys.circleId);
    await _prefs.remove(_PrefKeys.circleName);
    await _prefs.remove(_PrefKeys.circleHalqaId);
  }

  // ── Auth Status Check ──────────────────────────────────

  /// Check if a session exists (Firebase user OR persisted circle).
  ///
  /// Returns the corresponding [AppUser] or `null` if no session found.
  Future<AppUser?> checkAuthStatus() async {
    // 1. Check Firebase Auth first
    final firebaseUser = _firebaseAuth.currentUser;
    if (firebaseUser != null) {
      try {
        final userDoc = await _firestore
            .collection('users')
            .doc(firebaseUser.uid)
            .get();

        if (userDoc.exists && userDoc.data() != null) {
          return AppUser.fromFirestore(firebaseUser.uid, userDoc.data()!);
        }
      } catch (_) {
        // If Firestore fetch fails, sign out the orphaned Firebase user
        await _firebaseAuth.signOut();
      }
    }

    // 2. Check for a persisted circle session
    final circleId = _prefs.getString(_PrefKeys.circleId);
    if (circleId != null && circleId.isNotEmpty) {
      final circleName = _prefs.getString(_PrefKeys.circleName) ?? 'Circle $circleId';
      final halqaId = _prefs.getString(_PrefKeys.circleHalqaId);

      return AppUser.circle(
        circleId: circleId,
        name: circleName,
        halqaId: halqaId,
      );
    }

    return null;
  }
}
