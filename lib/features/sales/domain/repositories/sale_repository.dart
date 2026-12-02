import '../../../../core/utils/result.dart';
import '../entities/sale.dart';

/// Contrato de persistência das vendas (Repository pattern).
abstract interface class SaleRepository {
  Future<Result<List<Sale>>> getAll();

  /// Cria a venda e devolve a versão salva (com id gerado).
  Future<Result<Sale>> create(Sale sale);

  Future<Result<Sale>> update(Sale sale);

  Future<Result<void>> delete(String id);
}
