import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../entities/sale.dart';
import '../repositories/sale_repository.dart';
import '../services/sale_validator.dart';

/// Casos de uso do CRUD de vendas.

class GetSales {
  const GetSales(this._repository);

  final SaleRepository _repository;

  Future<Result<List<Sale>>> call() => _repository.getAll();
}

class CreateSale {
  const CreateSale(this._repository, this._validator);

  final SaleRepository _repository;
  final SaleValidator _validator;

  Future<Result<Sale>> call(Sale sale) {
    final error = _validator.validate(sale);
    if (error != null) return Future.value(Failure(ValidationFailure(error)));
    return _repository.create(sale);
  }
}

class UpdateSale {
  const UpdateSale(this._repository, this._validator);

  final SaleRepository _repository;
  final SaleValidator _validator;

  Future<Result<Sale>> call(Sale sale) {
    final error = _validator.validate(sale);
    if (error != null) return Future.value(Failure(ValidationFailure(error)));
    return _repository.update(sale);
  }
}

class DeleteSale {
  const DeleteSale(this._repository);

  final SaleRepository _repository;

  Future<Result<void>> call(String id) => _repository.delete(id);
}
