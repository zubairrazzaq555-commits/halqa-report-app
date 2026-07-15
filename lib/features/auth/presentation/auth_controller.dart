import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/app_user.dart';
import '../data/auth_providers.dart';
import '../data/auth_repository.dart';

/// Represents the current state of the authentication flow.
class AuthState {
  final AppUser? user;
  final bool isLoading;
  final String? errorMessage;

  const AuthState({
    this.user,
    this.isLoading = false,
    this.errorMessage,
  });

  bool get isAuthenticated => user != null;

  AuthState copyWith({
    AppUser? user,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    bool clearUser = false,
  }) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// Manages the authentication state for the entire application.
///
/// Exposes methods for email/password login, circle code login,
/// sign out, and initial auth status checks.
class AuthController extends StateNotifier<AuthState> {
  final AuthRepository _repository;

  AuthController(this._repository) : super(const AuthState());

  /// Check for an existing session (Firebase user or persisted circle).
  /// Called once at app startup from the splash screen.
  Future<void> checkAuthStatus() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await _repository.checkAuthStatus();
      state = AuthState(user: user, isLoading: false);
    } catch (e) {
      state = AuthState(isLoading: false, errorMessage: _parseError(e));
    }
  }

  /// Sign in an admin or nazim with email and password.
  Future<void> signInWithEmail(String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      state = state.copyWith(
        errorMessage: 'Please enter both email and password.',
        clearError: false,
      );
      return;
    }

    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await _repository.loginWithEmail(email, password);
      state = AuthState(user: user, isLoading: false);
    } catch (e) {
      state = AuthState(isLoading: false, errorMessage: _parseError(e));
    }
  }

  /// Sign in a circle with its permanent ID and dynamic access code.
  Future<void> signInWithCircle(String circleId, String accessCode) async {
    if (circleId.isEmpty || accessCode.isEmpty) {
      state = state.copyWith(
        errorMessage: 'Please enter both Circle ID and Access Code.',
        clearError: false,
      );
      return;
    }

    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await _repository.loginWithCircleCode(circleId, accessCode);
      state = AuthState(user: user, isLoading: false);
    } catch (e) {
      state = AuthState(isLoading: false, errorMessage: _parseError(e));
    }
  }

  /// Sign out and clear all session data.
  Future<void> signOut() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _repository.logout();
      state = const AuthState();
    } catch (e) {
      state = AuthState(isLoading: false, errorMessage: _parseError(e));
    }
  }

  /// Clear the current error message (e.g., when user starts typing).
  void clearError() {
    if (state.errorMessage != null) {
      state = state.copyWith(clearError: true);
    }
  }

  /// Parse various exception types into user-friendly messages.
  String _parseError(Object error) {
    if (error is Exception) {
      final message = error.toString();

      // Firebase Auth error codes
      if (message.contains('user-not-found')) {
        return 'No account found with this email.';
      }
      if (message.contains('wrong-password') ||
          message.contains('invalid-credential')) {
        return 'Incorrect password. Please try again.';
      }
      if (message.contains('invalid-email')) {
        return 'Please enter a valid email address.';
      }
      if (message.contains('user-disabled')) {
        return 'This account has been disabled. Contact your administrator.';
      }
      if (message.contains('too-many-requests')) {
        return 'Too many attempts. Please try again later.';
      }
      if (message.contains('network-request-failed')) {
        return 'Network error. Please check your internet connection.';
      }

      // Custom exceptions from AuthRepository
      if (message.contains('Circle not found')) {
        return 'Circle not found. Please check the Circle ID.';
      }
      if (message.contains('Invalid access code')) {
        return 'Invalid access code. Please try again.';
      }
      if (message.contains('User profile not found')) {
        return 'User profile not found. Contact your administrator.';
      }

      // Strip the "Exception: " prefix if present
      return message.replaceFirst('Exception: ', '');
    }
    return 'An unexpected error occurred. Please try again.';
  }
}

/// Provider for the [AuthController].
final authControllerProvider =
    StateNotifierProvider<AuthController, AuthState>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return AuthController(repository);
});
