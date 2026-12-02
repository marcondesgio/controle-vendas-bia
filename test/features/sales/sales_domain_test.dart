import 'package:desafio/core/errors/failures.dart';
import 'package:desafio/core/storage/key_value_storage.dart';
import 'package:desafio/core/utils/id_generator.dart';
import 'package:desafio/core/utils/result.dart';
import 'package:desafio/features/sales/data/datasources/sale_local_datasource.dart';
import 'package:desafio/features/sales/data/datasources/sale_seed_datasource.dart';
import 'package:desafio/features/sales/data/repositories/sale_repository_impl.dart';
import 'package:desafio/features/sales/domain/entities/order_status.dart';
import 'package:desafio/features/sales/domain/entities/payment_method.dart';
import 'package:desafio/features/sales/domain/entities/sale.dart';
import 'package:desafio/features/sales/domain/services/sale_validator.dart';
import 'package:desafio/features/sales/domain/services/sales_summary.dart';
import 'package:desafio/features/sales/domain/usecases/sale_usecases.dart';
import 'package:flutter_test/flutter_test.dart';

/// Dublês de teste: só funcionam porque as classes dependem de abstrações.
class InMemoryStorage implements KeyValueStorage {
  final Map<String, Object> _data = {};

  @override
  String? getString(String key) => _data[key] as String?;
  @override
  Future<void> setString(String key, String value) async => _data[key] = value;
  @override
  bool? getBool(String key) => _data[key] as bool?;
  @override
  Future<void> setBool(String key, {required bool value}) async => _data[key] = value;
  @override
  Future<void> remove(String key) async => _data.remove(key);
}

class FakeSeed implements SaleSeedDataSource {
  FakeSeed(this.sales);
  final List<Sale> sales;
  int calls = 0;

  @override
  Future<List<Sale>> load() async {
    calls++;
    return sales;
  }
}

class SequentialIds implements IdGenerator {
  int _n = 0;
  @override
  String next() => 'id-${++_n}';
}

Sale _sale({
  String id = 's1',
  OrderStatus status = OrderStatus.pago,
  int cents = 1000,
  PaymentMethod? payment = PaymentMethod.pix,
}) =>
    Sale(
      id: id,
      clientName: 'Bianca Dias',
      product: 'Brinco Argola Prata',
      quantity: 1,
      amountInCents: cents,
      status: status,
      date: DateTime(2025, 2, 2),
      paymentMethod: payment,
    );

void main() {
  group('SalesSummary', () {
    test('separa recebido, a receber e perdido pelas tags de status', () {
      final summary = SalesSummary.fromSales([
        _sale(status: OrderStatus.pago, cents: 1000),
        _sale(status: OrderStatus.enviado, cents: 500),
        _sale(status: OrderStatus.pendente, cents: 300),
        _sale(status: OrderStatus.cancelado, cents: 200),
        _sale(status: OrderStatus.devolvido, cents: 100),
      ]);
      expect(summary.orderCount, 5);
      expect(summary.receivedCents, 1500);
      expect(summary.awaitingCents, 300);
      expect(summary.lostCents, 300);
    });
  });

  group('SaleValidator', () {
    const validator = SaleValidator();

    test('exige forma de pagamento', () {
      expect(validator.validate(_sale(payment: null)), isNotNull);
      expect(validator.validate(_sale()), isNull);
    });
  });

  group('SaleRepositoryImpl + use cases', () {
    late FakeSeed seed;
    late SaleRepositoryImpl repository;

    setUp(() {
      seed = FakeSeed([_sale(id: 'planilha-2')]);
      repository = SaleRepositoryImpl(
        local: SaleLocalDataSourceImpl(InMemoryStorage()),
        seed: seed,
        idGenerator: SequentialIds(),
      );
    });

    test('importa a planilha só no primeiro acesso', () async {
      await GetSales(repository)();
      await GetSales(repository)();
      expect(seed.calls, 1);
    });

    test('CRUD completo', () async {
      const validator = SaleValidator();

      final created = await CreateSale(repository, validator)(_sale(id: ''));
      final saved = (created as Success<Sale>).value;
      expect(saved.id, 'id-1');

      final updated = await UpdateSale(repository, validator)(
        saved.copyWith(status: OrderStatus.enviado),
      );
      expect((updated as Success<Sale>).value.status, OrderStatus.enviado);

      await DeleteSale(repository)('planilha-2');
      final all = (await GetSales(repository)()) as Success<List<Sale>>;
      expect(all.value.map((s) => s.id), ['id-1']);
    });

    test('rejeita venda inválida sem tocar no repositório', () async {
      final result = await CreateSale(repository, const SaleValidator())(
        _sale(payment: null),
      );
      expect((result as Failure<Sale>).failure, isA<ValidationFailure>());
      expect(seed.calls, 0);
    });
  });
}
