import '../../../../core/utils/result.dart';
import '../entities/app_user.dart';

/// Contrato de autenticação. A implementação atual é local (navegador);
/// trocar por Firebase Auth ou uma API REST exige apenas uma nova classe
/// que implemente esta interface (OCP + DIP).
abstract interface class AuthRepository {
  Future<Result<AppUser>> signIn({
    required String email,
    required String password,
  });

  Future<Result<AppUser>> signUp({
    required String name,
    required String email,
    required String password,
  });

  Future<Result<void>> signOut();

  Future<AppUser?> currentUser();
}
