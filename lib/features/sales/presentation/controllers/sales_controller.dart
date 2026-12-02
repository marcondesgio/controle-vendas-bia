import 'package:flutter/foundation.dart';


import '../../../../core/utils/text_normalizer.dart';
import '../../domain/entities/order_status.dart';
import '../../domain/entities/payment_method.dart';
import '../../domain/entities/sale.dart';
import '../../domain/services/sales_summary.dart';
import '../../domain/usecases/sale_usecases.dart';

enum SaleSortField { date, client, product, quantity, amount, status, payment }

/// Estado da tela de vendas: lista, filtros, ordenação, totais e ações do
/// CRUD. A UI apenas observa e dispara intenções.
class SalesController extends ChangeNotifier {
  SalesController({
    required GetSales getSales,
    required CreateSale createSale,
    required UpdateSale updateSale,
    required DeleteSale deleteSale,
  })  : _getSales = getSales,
        _createSale = createSale,
        _updateSale = updateSale,
        _deleteSale = deleteSale;

  final GetSales _getSales;
  final CreateSale _createSale;
  final UpdateSale _updateSale;
  final DeleteSale _deleteSale;

  List<Sale> _all = const [];
  List<Sale> _visible = const [];
  SalesSummary _summary = SalesSummary.empty;

  bool _isLoading = true;
  String? _loadError;

  String _search = '';
  OrderStatus? _statusFilter;
  PaymentMethod? _paymentFilter;
  SaleSortField _sortField = SaleSortField.date;
  bool _sortAscending = false;
  int _filterVersion = 0;
  List<String> _productNames = const [];
  Map<String, int> _unitPrices = const {};

  List<Sale> get visibleSales => _visible;
  SalesSummary get summary => _summary;
  int get totalCount => _all.length;

  /// Todos os produtos já vendidos, em ordem alfabética (para a combobox).
  List<String> get productNames => _productNames;

  /// Último preço unitário (centavos) de cada produto.
  Map<String, int> get unitPrices => _unitPrices;
  bool get isLoading => _isLoading;
  String? get loadError => _loadError;
  String get search => _search;
  OrderStatus? get statusFilter => _statusFilter;
  PaymentMethod? get paymentFilter => _paymentFilter;
  SaleSortField get sortField => _sortField;
  bool get sortAscending => _sortAscending;

  /// Muda sempre que os filtros mudam; a tabela usa para voltar à página 1.
  int get filterVersion => _filterVersion;

  bool get hasActiveFilters =>
      _search.isNotEmpty || _statusFilter != null || _paymentFilter != null;

  Future<void> load() async {
    _isLoading = true;
    _loadError = null;
    notifyListeners();

    final result = await _getSales();
    result.fold(
      onSuccess: (sales) => _all = sales,
      onFailure: (failure) => _loadError = failure.message,
    );
    _isLoading = false;
    _recompute();
  }

  void setSearch(String value) {
    _search = value.trim();
    _filtersChanged();
  }

  void setStatusFilter(OrderStatus? status) {
    _statusFilter = status;
    _filtersChanged();
  }

  void setPaymentFilter(PaymentMethod? method) {
    _paymentFilter = method;
    _filtersChanged();
  }

  void clearFilters() {
    _search = '';
    _statusFilter = null;
    _paymentFilter = null;
    _filtersChanged();
  }

  void sortBy(SaleSortField field, {required bool ascending}) {
    _sortField = field;
    _sortAscending = ascending;
    _recompute();
  }

  /// Cria ou atualiza. Retorna a mensagem de erro, ou `null` em caso de
  /// sucesso.
  Future<String?> save(Sale sale, {required bool isNew}) async {
    final result = isNew ? await _createSale(sale) : await _updateSale(sale);
    return result.fold(
      onSuccess: (saved) {
        _all = isNew
            ? [saved, ..._all]
            : [for (final s in _all) s.id == saved.id ? saved : s];
        _recompute();
        return null;
      },
      onFailure: (failure) => failure.message,
    );
  }

  Future<String?> delete(Sale sale) async {
    final result = await _deleteSale(sale.id);
    return result.fold(
      onSuccess: (_) {
        _all = _all.where((s) => s.id != sale.id).toList();
        _recompute();
        return null;
      },
      onFailure: (failure) => failure.message,
    );
  }

  void _filtersChanged() {
    _filterVersion++;
    _recompute();
  }

  void _recompute() {
    final query = TextNormalizer.normalize(_search);
    final filtered = _all.where((sale) {
      if (_statusFilter != null && sale.status != _statusFilter) return false;
      if (_paymentFilter != null && sale.paymentMethod != _paymentFilter) return false;
      if (query.isEmpty) return true;
      final haystack = TextNormalizer.normalize(
        '${sale.clientName} ${sale.product} ${sale.notes}',
      );
      return haystack.contains(query);
    }).toList()
      ..sort(_compare);

    _rebuildProducts();
    _visible = List.unmodifiable(filtered);
    _summary = SalesSummary.fromSales(filtered);
    notifyListeners();
  }

  void _rebuildProducts() {
    final byDate = [..._all]..sort((a, b) => a.date.compareTo(b.date));
    final prices = <String, int>{};
    for (final sale in byDate) {
      if (sale.quantity > 0 && sale.amountInCents > 0) {
        prices[sale.product] = (sale.amountInCents / sale.quantity).round();
      }
    }
    _unitPrices = prices;
    _productNames = {for (final s in _all) s.product}.toList()
      ..sort((a, b) => TextNormalizer.normalize(a).compareTo(TextNormalizer.normalize(b)));
  }

  int _compare(Sale a, Sale b) {
    final result = switch (_sortField) {
      SaleSortField.date => a.date.compareTo(b.date),
      SaleSortField.client => TextNormalizer.normalize(a.clientName)
          .compareTo(TextNormalizer.normalize(b.clientName)),
      SaleSortField.product => TextNormalizer.normalize(a.product)
          .compareTo(TextNormalizer.normalize(b.product)),
      SaleSortField.quantity => a.quantity.compareTo(b.quantity),
      SaleSortField.amount => a.amountInCents.compareTo(b.amountInCents),
      SaleSortField.status => a.status.index.compareTo(b.status.index),
      SaleSortField.payment =>
        (a.paymentMethod?.index ?? 99).compareTo(b.paymentMethod?.index ?? 99),
    };
    return _sortAscending ? result : -result;
  }
}
