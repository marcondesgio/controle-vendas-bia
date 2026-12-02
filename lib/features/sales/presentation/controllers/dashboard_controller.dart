import 'package:flutter/foundation.dart';

import '../../domain/entities/sale.dart';
import '../../domain/services/revenue_report.dart';
import '../../domain/usecases/sale_usecases.dart';

/// Estado do Dashboard 2.0: filtro de período e relatório calculado.
class DashboardController extends ChangeNotifier {
  DashboardController({required GetSales getSales}) : _getSales = getSales;

  final GetSales _getSales;

  List<Sale> _sales = const [];
  RevenueGranularity _granularity = RevenueGranularity.monthly;
  DateRange? _customRange;
  RevenueReport _report = RevenueReport.empty;
  bool _isLoading = true;
  String? _error;

  RevenueGranularity get granularity => _granularity;
  DateRange? get customRange => _customRange;
  RevenueReport get report => _report;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    final result = await _getSales();
    result.fold(
      onSuccess: (sales) => _sales = sales,
      onFailure: (failure) => _error = failure.message,
    );
    _isLoading = false;
    _rebuild();
  }

  void setGranularity(RevenueGranularity value) {
    _granularity = value;
    _rebuild();
  }

  /// Aplica o intervalo personalizado (e seleciona o filtro "Personalizado").
  void setCustomRange(DateRange range) {
    _customRange = range;
    _granularity = RevenueGranularity.custom;
    _rebuild();
  }

  void _rebuild() {
    _report = RevenueReport.build(
      _sales,
      granularity: _granularity,
      customRange: _customRange,
    );
    notifyListeners();
  }
}
