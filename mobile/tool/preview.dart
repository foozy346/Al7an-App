// Dev-only preview entrypoint. It bypasses Supabase so the UI can be explored
// without credentials. Run it with:
//
//   flutter run -d chrome -t tool/preview.dart
//
// Sign in with admin@al7an.test for the admin experience, or any other valid
// email (for example user@al7an.test) with any non-empty password for the
// regular user experience.
import 'package:al7an_app/app.dart';
import 'package:al7an_app/features/auth/data/auth_repository.dart';
import 'package:al7an_app/features/auth/domain/app_user.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(Al7anApp(authRepository: PreviewAuthRepository()));
}

class PreviewAuthRepository implements AuthRepository {
  AppUser? _session;

  @override
  Future<AppUser?> restoreSession() async => _session;

  @override
  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (password.trim().isEmpty) {
      throw const AuthFailure(AuthFailureCode.invalidCredentials);
    }

    if (normalizedEmail.contains('admin')) {
      _session = const AppUser(
        id: 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
        email: 'admin@al7an.test',
        fullName: 'أدمن الخدمة',
        role: AppUserRole.admin,
      );
    } else {
      _session = const AppUser(
        id: 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb',
        email: 'user@al7an.test',
        fullName: 'مينا رأفت',
        role: AppUserRole.user,
      );
    }

    return _session!;
  }

  @override
  Future<void> signOut() async {
    _session = null;
  }
}
