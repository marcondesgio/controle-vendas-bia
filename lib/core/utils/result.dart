import '../errors/failures.dart';

/// Resultado de uma operação que pode falhar, sem usar exceções para
/// controle de fluxo entre camadas.
sealed class Result<T> {
  const Result();

  /// Executa [onSuccess] ou [onFailure] conforme o caso.
  R fold<R>({
    required R Function(T value) onSuccess,
    required R Function(AppFailure failure) onFailure,
  }) {
    final self = this;
    return switch (self) {
      Success<T>(:final value) => onSuccess(value),
      Failure<T>(:final failure) => onFailure(failure),
    };
  }

  bool get isSuccess => this is Success<T>;
}

final class Success<T> extends Result<T> {
  const Success(this.value);

  final T value;
}

final class Failure<T> extends Result<T> {
  const Failure(this.failure);

  final AppFailure failure;
}
