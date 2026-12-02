import 'dart:convert';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/storage/key_value_storage.dart';
import '../../domain/entities/sale.dart';
import '../models/sale_model.dart';

/// Banco de dados local: as vendas ficam salvas no navegador (localStorage),
/// sem depender de servidor. Cada navegador/visitante tem a sua própria base.
abstract interface class SaleLocalDataSource {
  /// `null` quando nunca houve gravação (primeiro acesso).
  Future<List<Sale>?> read();
  Future<void> write(List<Sale> sales);
}

class SaleLocalDataSourceImpl implements SaleLocalDataSource {
  const SaleLocalDataSourceImpl(this._storage);

  static const String _key = 'sales.items.v2';

  final KeyValueStorage _storage;

  @override
  Future<List<Sale>?> read() async {
    final raw = _storage.getString(_key);
    if (raw == null) return null;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((e) => SaleModel.fromJson(e as Map<String, dynamic>)).toList();
    } on Object catch (e) {
      throw StorageException('Não foi possível ler as vendas salvas', e);
    }
  }

  @override
  Future<void> write(List<Sale> sales) async {
    try {
      await _storage.setString(_key, jsonEncode(sales.map(SaleModel.toJson).toList()));
    } on Object catch (e) {
      throw StorageException('Não foi possível salvar as vendas', e);
    }
  }
}
