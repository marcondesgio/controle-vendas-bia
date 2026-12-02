import '../../../../core/config/demo_credentials.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/security/password_hasher.dart';
import '../../../../core/utils/id_generator.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';
import '../models/user_model.dart';

/// Autenticação local: usuários e sessão ficam no armazenamento do
/// navegador, com senha guardada apenas como hash + salt.
///
/// Na primeira execução é criado o usuário de [DemoCredentials].
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthLocalDataSource dataSource,
    required PasswordHasher hasher,
    required IdGenerator idGenerator,
  })  : _dataSource = dataSource,
        _hasher = hasher,
        _idGenerator = idGenerator;

  final AuthLocalDataSource _dataSource;
  final PasswordHasher _hasher;
  final IdGenerator _idGenerator;

  static const AuthFailure _invalidCredentials =
      AuthFailure('E-mail ou senha incorretos');

  @override
  Future<Result<AppUser>> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final users = await _loadUsers();
      final user = _findByEmail(users, email);
      if (user == null) return const Failure(_invalidCredentials);

      final valid = _hasher.verify(
        password: password,
        salt: user.salt,
        expectedHash: user.passwordHash,
      );
      if (!valid) return const Failure(_invalidCredentials);

      await _dataSource.saveSession(user.id);
      return Success(user.toEntity());
    } on StorageException catch (e) {
      return Failure(StorageFailure(e.message));
    }
  }

  @override
  Future<Result<AppUser>> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final users = await _loadUsers();
      if (_findByEmail(users, email) != null) {
        return const Failure(AuthFailure('Já existe uma conta com este e-mail'));
      }
      final user = _buildUser(name: name, email: email, password: password);
      await _dataSource.saveUsers([...users, user]);
      await _dataSource.saveSession(user.id);
      return Success(user.toEntity());
    } on StorageException catch (e) {
      return Failure(StorageFailure(e.message));
    }
  }

  @override
  Future<Result<void>> signOut() async {
    try {
      await _dataSource.clearSession();
      return const Success(null);
    } on StorageException catch (e) {
      return Failure(StorageFailure(e.message));
    }
  }

  @override
  Future<AppUser?> currentUser() async {
    try {
      final id = await _dataSource.getSessionUserId();
      if (id == null) return null;
      final users = await _loadUsers();
      for (final user in users) {
        if (user.id == id) return user.toEntity();
      }
      return null;
    } on StorageException {
      return null;
    }
  }

  Future<List<UserModel>> _loadUsers() async {
    final users = await _dataSource.getUsers();
    if (users.isNotEmpty) return users;

    final demo = _buildUser(
      name: DemoCredentials.name,
      email: DemoCredentials.email,
      password: DemoCredentials.password,
    );
    await _dataSource.saveUsers([demo]);
    return [demo];
  }

  UserModel _buildUser({
    required String name,
    required String email,
    required String password,
  }) {
    final salt = _hasher.generateSalt();
    return UserModel(
      id: _idGenerator.next(),
      name: name,
      email: email,
      passwordHash: _hasher.hash(password, salt),
      salt: salt,
    );
  }

  UserModel? _findByEmail(List<UserModel> users, String email) {
    final normalized = email.trim().toLowerCase();
    for (final user in users) {
      if (user.email.toLowerCase() == normalized) return user;
    }
    return null;
  }
}
