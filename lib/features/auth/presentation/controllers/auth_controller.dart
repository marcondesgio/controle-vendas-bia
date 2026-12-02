import 'package:flutter/foundation.dart';

import '../../../../core/utils/result.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/usecases/auth_usecases.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

/// Estado de autenticação observado pela UI e pelo roteador (Observer).
class AuthController extends ChangeNotifier {
  AuthController({
    required SignIn signIn,
    required SignUp signUp,
    required SignOut signOut,
    required GetCurrentUser getCurrentUser,
  })  : _signIn = signIn,
        _signUp = signUp,
        _signOut = signOut,
        _getCurrentUser = getCurrentUser;

  final SignIn _signIn;
  final SignUp _signUp;
  final SignOut _signOut;
  final GetCurrentUser _getCurrentUser;

  AuthStatus _status = AuthStatus.unknown;
  AppUser? _user;
  bool _isLoading = false;
  String? _errorMessage;

  AuthStatus get status => _status;
  AppUser? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> restoreSession() async {
    _user = await _getCurrentUser();
    _status = _user == null ? AuthStatus.unauthenticated : AuthStatus.authenticated;
    notifyListeners();
  }

  Future<bool> signIn({required String email, required String password}) =>
      _authenticate(() => _signIn(email: email, password: password));

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) =>
      _authenticate(() => _signUp(name: name, email: email, password: password));

  Future<void> signOut() async {
    await _signOut();
    _user = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> _authenticate(Future<Result<AppUser>> Function() action) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await action();
    final success = result.fold(
      onSuccess: (user) {
        _user = user;
        _status = AuthStatus.authenticated;
        return true;
      },
      onFailure: (failure) {
        _errorMessage = failure.message;
        return false;
      },
    );

    _isLoading = false;
    notifyListeners();
    return success;
  }
}
