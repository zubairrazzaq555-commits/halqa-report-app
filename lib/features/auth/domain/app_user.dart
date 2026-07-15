/// Represents the role of the authenticated entity.
enum UserRole {
  admin,
  nazim,
  circle;

  /// Parse a role string from Firestore into a [UserRole].
  static UserRole fromString(String value) {
    switch (value.toLowerCase()) {
      case 'admin':
        return UserRole.admin;
      case 'nazim':
        return UserRole.nazim;
      case 'circle':
        return UserRole.circle;
      default:
        throw ArgumentError('Unknown role: $value');
    }
  }
}

/// Unified model representing the currently authenticated entity.
/// Can be a Firebase-auth user (admin/nazim) or a circle with local session.
class AppUser {
  final String uid;
  final UserRole role;
  final String name;
  final String? halqaId;

  const AppUser({
    required this.uid,
    required this.role,
    required this.name,
    this.halqaId,
  });

  /// Create an [AppUser] from a Firestore user document.
  factory AppUser.fromFirestore(String uid, Map<String, dynamic> data) {
    return AppUser(
      uid: uid,
      role: UserRole.fromString(data['role'] as String? ?? 'nazim'),
      name: data['name'] as String? ?? '',
      halqaId: data['halqa_id'] as String?,
    );
  }

  /// Create an [AppUser] for a circle session.
  factory AppUser.circle({
    required String circleId,
    required String name,
    String? halqaId,
  }) {
    return AppUser(
      uid: circleId,
      role: UserRole.circle,
      name: name,
      halqaId: halqaId,
    );
  }

  AppUser copyWith({
    String? uid,
    UserRole? role,
    String? name,
    String? halqaId,
  }) {
    return AppUser(
      uid: uid ?? this.uid,
      role: role ?? this.role,
      name: name ?? this.name,
      halqaId: halqaId ?? this.halqaId,
    );
  }

  @override
  String toString() => 'AppUser(uid: $uid, role: $role, name: $name, halqaId: $halqaId)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppUser &&
          runtimeType == other.runtimeType &&
          uid == other.uid &&
          role == other.role;

  @override
  int get hashCode => uid.hashCode ^ role.hashCode;
}
