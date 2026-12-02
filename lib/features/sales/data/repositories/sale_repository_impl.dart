import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/id_generator.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/sale.dart';
import '../../domain/repositories/sale_repository.dart';
import '../datasources/sale_local_datasource.dart';
import '../datasources/sale_seed_datasource.dart';

class SaleRepositoryImpl implements SaleRepository {
  SaleRepositoryImpl({
    required SaleLocalDataSource local,
    required SaleSeedDataSource seed,
    required IdGenerator idGenerator,
  })  : _local = local,
        _seed = seed,
        _idGenerator = idGenerator;

  final SaleLocalDataSource _local;
  final SaleSeedDataSource _seed;
  final IdGenerator _idGenerator;

  /// Cache em memória para não decodificar o JSON a cada operação.
  List<Sale>? _cache;

  @override
  Future<Result<List<Sale>>> getAll() => _guard<List<Sale>>(() async {
        return List<Sale>.unmodifiable(await _items());
      });

  @override
  Future<Result<Sale>> create(Sale sale) => _guard(() async {
        final items = await _items();
        final saved = sale.copyWith(id: _idGenerator.next());
        await _persist([saved, ...items]);
        return saved;
      });

  @override
  Future<Result<Sale>> update(Sale sale) => _guard(() async {
        final items = await _items();
        final index = items.indexWhere((s) => s.id == sale.id);
        if (index < 0) throw const _NotFound();
        final updated = [...items]..[index] = sale;
        await _persist(updated);
        return sale;
      });

  @override
  Future<Result<void>> delete(String id) => _guard<void>(() async {
        final items = await _items();
        final remaining = items.where((s) => s.id != id).toList();
        if (remaining.length == items.length) throw const _NotFound();
        await _persist(remaining);
      });

  Future<List<Sale>> _items() async {
    final cached = _cache;
    if (cached != null) return cached;

    final stored = await _local.read();
    if (stored != null) return _cache = stored;

    // Primeiro acesso: importa os pedidos da planilha.
    final seeded = await _seed.load();
    await _persist(seeded);
    return seeded;
  }

  Future<void> _persist(List<Sale> items) async {
    await _local.write(items);
    _cache = items;
  }

  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Success(await action());
    } on _NotFound {
      return const Failure(NotFoundFailure('Venda não encontrada'));
    } on StorageException catch (e) {
      return Failure(StorageFailure(e.message));
    }
  }
}

class _NotFound implements Exception {
  const _NotFound();
}
