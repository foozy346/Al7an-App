import 'package:al7an_app/features/auth/data/auth_repository.dart';
import 'package:al7an_app/features/auth/domain/app_user.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({
    this.restoreUser,
    this.signInUser,
    this.signInFailure,
    this.restoreFailure,
  });

  AppUser? restoreUser;
  AppUser? signInUser;
  AuthFailure? signInFailure;
  AuthFailure? restoreFailure;

  int restoreCalls = 0;
  int signInCalls = 0;
  int signOutCalls = 0;

  @override
  Future<AppUser?> restoreSession() async {
    restoreCalls++;
    if (restoreFailure != null) {
      throw restoreFailure!;
    }
    return restoreUser;
  }

  @override
  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    signInCalls++;
    if (signInFailure != null) {
      throw signInFailure!;
    }
    final user = signInUser;
    if (user == null) {
      throw const AuthFailure(AuthFailureCode.signInFailed);
    }
    return user;
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
  }
}

const adminUser = AppUser(
  id: 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
  email: 'admin@al7an.test',
  fullName: 'أدمن الخدمة',
  role: AppUserRole.admin,
);

const regularUser = AppUser(
  id: 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb',
  email: 'user@al7an.test',
  fullName: 'مينا رأفت',
  role: AppUserRole.user,
);
