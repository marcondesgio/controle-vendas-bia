/// Exceções técnicas lançadas pela camada de dados (datasources).
class StorageException implements Exception {
  const StorageException(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() => 'StorageException: $message${cause == null ? '' : ' ($cause)'}';
}
