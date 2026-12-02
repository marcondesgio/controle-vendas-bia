import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/validators/validators.dart';
import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

/// Casos de uso de autenticação (cada um com uma única responsabilidade).

class SignIn {
  const SignIn(this._repository);

  final AuthRepository _repository;

  Future<Result<AppUser>> call({
    required String email,
    required String password,
  }) {
    final error = Validators.email(email) ?? Validators.required(password, field: 'Senha');
    if (error != null) return Future.value(Failure(ValidationFailure(error)));
    return _repository.signIn(email: email.trim().toLowerCase(), password: password);
  }
}

class SignUp {
  const SignUp(this._repository);

  final AuthRepository _repository;

  Future<Result<AppUser>> call({
    required String name,
    required String email,
    required String password,
  }) {
    final error = Validators.required(name, field: 'Nome') ??
        Validators.email(email) ??
        Validators.password(password);
    if (error != null) return Future.value(Failure(ValidationFailure(error)));
    return _repository.signUp(
      name: name.trim(),
      email: email.trim().toLowerCase(),
      password: password,
    );
  }
}

class SignOut {
  const SignOut(this._repository);

  final AuthRepository _repository;

  Future<Result<void>> call() => _repository.signOut();
}

class GetCurrentUser {
  const GetCurrentUser(this._repository);

  final AuthRepository _repository;

  Future<AppUser?> call() => _repository.currentUser();
}
