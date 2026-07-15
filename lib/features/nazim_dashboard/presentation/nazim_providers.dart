import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/data/auth_providers.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../circle_reporting/domain/circle_model.dart';
import '../data/nazim_repository.dart';

/// Provider for the [NazimRepository].
final nazimRepositoryProvider = Provider<NazimRepository>((ref) {
  return NazimRepository(firestore: ref.watch(firestoreProvider));
});

/// Provides a real-time stream of circles belonging to the
/// currently logged-in Nazim's halqa.
///
/// Returns an empty list if:
/// - The user is not logged in
/// - The user has no halqaId assigned
final circlesProvider = StreamProvider<List<Circle>>((ref) {
  final authState = ref.watch(authControllerProvider);
  final halqaId = authState.user?.halqaId;

  if (halqaId == null || halqaId.isEmpty) {
    return Stream.value([]);
  }

  final repository = ref.watch(nazimRepositoryProvider);
  return repository.getCirclesByHalqa(halqaId);
});

/// Manages the loading/result state when resetting a circle's access code.
///
/// Tracks which specific circle ID is currently being reset so the UI
/// can show a loading indicator on the correct card.
class ResetCodeNotifier extends StateNotifier<ResetCodeState> {
  final NazimRepository _repository;

  ResetCodeNotifier(this._repository) : super(const ResetCodeState());

  /// Reset the access code for [circleId].
  ///
  /// Sets [resettingCircleId] during the operation so the UI can
  /// show a spinner on the specific card. Clears it on completion.
  Future<String?> resetCode(String circleId) async {
    state = ResetCodeState(resettingCircleId: circleId);
    try {
      final newCode = await _repository.resetCircleAccessCode(circleId);
      state = ResetCodeState(
        lastResetCircleId: circleId,
        lastNewCode: newCode,
      );
      return newCode;
    } catch (e) {
      final message = e.toString().replaceFirst('Exception: ', '');
      state = ResetCodeState(errorMessage: message);
      return null;
    }
  }

  /// Clear any error or result state.
  void clear() {
    state = const ResetCodeState();
  }
}

/// State for the access code reset operation.
class ResetCodeState {
  /// The circle ID currently being reset (null if idle).
  final String? resettingCircleId;

  /// The circle ID that was just successfully reset.
  final String? lastResetCircleId;

  /// The newly generated code after a successful reset.
  final String? lastNewCode;

  /// Error message if the reset failed.
  final String? errorMessage;

  const ResetCodeState({
    this.resettingCircleId,
    this.lastResetCircleId,
    this.lastNewCode,
    this.errorMessage,
  });

  bool get isResetting => resettingCircleId != null;
}

/// Provider for the [ResetCodeNotifier].
final resetCodeProvider =
    StateNotifierProvider<ResetCodeNotifier, ResetCodeState>((ref) {
  final repository = ref.watch(nazimRepositoryProvider);
  return ResetCodeNotifier(repository);
});
