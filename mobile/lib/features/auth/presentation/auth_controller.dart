import 'package:al7an_app/features/auth/data/auth_repository.dart';
import 'package:al7an_app/features/auth/domain/app_user.dart';
import 'package:flutter/foundation.dart';

class AuthController extends ChangeNotifier {
  AuthController(this._repository);

  final AuthRepository _repository;

  AppUser? _user;
  AuthFailure? _error;
  bool _isInitializing = true;
  bool _isSubmitting = false;
  bool _hasInitialized = false;

  AppUser? get user => _user;
  AuthFailure? get error => _error;
  bool get isInitializing => _isInitializing;
  bool get isSubmitting => _isSubmitting;

  Future<void> initialize() async {
    if (_hasInitialized) {
      return;
    }
    _hasInitialized = true;

    try {
      _user = await _repository.restoreSession();
    } catch (_) {
      _user = null;
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
  }

  Future<bool> signIn({required String email, required String password}) async {
    if (_isSubmitting) {
      return false;
    }

    _isSubmitting = true;
    _error = null;
    notifyListeners();

    try {
      _user = await _repository.signInWithEmail(
        email: email,
        password: password,
      );
      return true;
    } on AuthFailure catch (failure) {
      _error = failure;
      return false;
    } catch (_) {
      _error = const AuthFailure(AuthFailureCode.generic);
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    try {
      await _repository.signOut();
    } catch (_) {
      // The local session is cleared even if the network call fails.
    } finally {
      _user = null;
      _error = null;
      notifyListeners();
    }
  }

  void clearError() {
    if (_error == null) {
      return;
    }
    _error = null;
    notifyListeners();
  }
}
