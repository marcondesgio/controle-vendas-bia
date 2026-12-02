import 'dart:convert';

import 'package:flutter/services.dart';

import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/sale.dart';
import '../models/sale_model.dart';

/// Carga inicial: pedidos da planilha "Operação da Loja - Cosméticos BIA",
/// já padronizados com as tags de status e forma de pagamento.
abstract interface class SaleSeedDataSource {
  Future<List<Sale>> load();
}

class AssetSaleSeedDataSource implements SaleSeedDataSource {
  const AssetSaleSeedDataSource(this._bundle, {this.assetPath = defaultAsset});

  static const String defaultAsset = 'assets/data/sales_seed.json';

  final AssetBundle _bundle;
  final String assetPath;

  @override
  Future<List<Sale>> load() async {
    try {
      final raw = await _bundle.loadString(assetPath);
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((e) => SaleModel.fromJson(e as Map<String, dynamic>)).toList();
    } on Object catch (e) {
      throw StorageException('Não foi possível carregar os dados iniciais', e);
    }
  }
}
