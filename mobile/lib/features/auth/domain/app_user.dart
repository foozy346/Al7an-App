/// The two account types supported in Phase 1.
enum AppUserRole {
  admin,
  user;

  static AppUserRole fromDatabase(String? value) {
    return value == 'admin' ? AppUserRole.admin : AppUserRole.user;
  }

  bool get isAdmin => this == AppUserRole.admin;
}

class AppUser {
  const AppUser({
    required this.id,
    required this.email,
    required this.role,
    this.fullName = '',
  });

  final String id;
  final String email;
  final String fullName;
  final AppUserRole role;

  bool get isAdmin => role.isAdmin;

  String get displayName {
    final trimmed = fullName.trim();
    if (trimmed.isNotEmpty) {
      return trimmed;
    }
    final localPart = email.split('@').first.trim();
    return localPart.isEmpty ? email : localPart;
  }
}

enum AuthFailureCode {
  invalidCredentials,
  signInFailed,
  profileLoadFailed,
  generic,
}

class AuthFailure implements Exception {
  const AuthFailure(this.code);

  final AuthFailureCode code;

  @override
  String toString() => 'AuthFailure($code)';
}
