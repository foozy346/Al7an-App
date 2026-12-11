import 'package:al7an_app/features/auth/domain/app_user.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class AuthRepository {
  Future<AppUser?> restoreSession();

  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  });

  Future<void> signOut();
}

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<AppUser?> restoreSession() async {
    final session = _client.auth.currentSession;
    if (session == null) {
      return null;
    }

    try {
      return await _loadProfile(session.user);
    } on AuthFailure {
      return null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );

      final user = response.user;
      if (user == null) {
        throw const AuthFailure(AuthFailureCode.signInFailed);
      }

      return await _loadProfile(user);
    } on AuthFailure {
      rethrow;
    } on AuthException catch (error) {
      if (error.code == 'invalid_credentials' || error.statusCode == '400') {
        throw const AuthFailure(AuthFailureCode.invalidCredentials);
      }
      throw const AuthFailure(AuthFailureCode.signInFailed);
    } catch (_) {
      throw const AuthFailure(AuthFailureCode.signInFailed);
    }
  }

  @override
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  Future<AppUser> _loadProfile(User user) async {
    Map<String, dynamic>? data;
    try {
      data = await _client
          .from('profiles')
          .select('id, email, full_name, role')
          .eq('id', user.id)
          .maybeSingle();
    } catch (_) {
      throw const AuthFailure(AuthFailureCode.profileLoadFailed);
    }

    if (data == null) {
      throw const AuthFailure(AuthFailureCode.profileLoadFailed);
    }

    return AppUser(
      id: data['id'] as String? ?? user.id,
      email: data['email'] as String? ?? user.email ?? '',
      fullName: data['full_name'] as String? ?? '',
      role: AppUserRole.fromDatabase(data['role'] as String?),
    );
  }
}
