/// Falhas de domínio: o que as camadas de cima (use cases e presentation)
/// enxergam. Exceções técnicas da camada de dados são convertidas nelas
/// dentro dos repositórios.
sealed class AppFailure {
  const AppFailure(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

final class AuthFailure extends AppFailure {
  const AuthFailure(super.message);
}

final class ValidationFailure extends AppFailure {
  const ValidationFailure(super.message);
}

final class NotFoundFailure extends AppFailure {
  const NotFoundFailure(super.message);
}

final class StorageFailure extends AppFailure {
  const StorageFailure(super.message);
}

/// Nenhuma planilha (banco de dados) foi conectada ainda.
final class NotConnectedFailure extends AppFailure {
  const NotConnectedFailure([super.message = 'Nenhuma planilha conectada']);
}

/// O usuário fechou o seletor de arquivos sem escolher nada.
final class CancelledFailure extends AppFailure {
  const CancelledFailure([super.message = 'Operação cancelada']);
}
