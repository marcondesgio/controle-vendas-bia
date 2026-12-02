import 'package:flutter/material.dart';

import '../../../../core/formatters/br_date.dart';
import '../../../../core/formatters/brl_currency.dart';
import '../../domain/entities/sale.dart';
import '../controllers/sales_controller.dart';
import '../styles/tag_styles.dart';

/// Tabela paginada e ordenável das vendas, com ações de editar e excluir.
class SalesTable extends StatefulWidget {
  const SalesTable({
    super.key,
    required this.controller,
    required this.onEdit,
    required this.onDelete,
  });

  final SalesController controller;
  final ValueChanged<Sale> onEdit;
  final ValueChanged<Sale> onDelete;

  @override
  State<SalesTable> createState() => _SalesTableState();
}

class _SalesTableState extends State<SalesTable> {
  static const List<int> _pageSizes = [10, 20, 50];
  int _rowsPerPage = _pageSizes[1];

  /// Ordem das colunas ordenáveis (o índice é o da DataColumn).
  static const List<SaleSortField?> _columnFields = [
    SaleSortField.date,
    SaleSortField.client,
    SaleSortField.product,
    SaleSortField.quantity,
    SaleSortField.amount,
    SaleSortField.status,
    SaleSortField.payment,
    null, // Observações
    null, // Ações
  ];

  DataColumn _column(String label, int index, {bool numeric = false}) {
    final field = _columnFields[index];
    return DataColumn(
      label: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
      numeric: numeric,
      onSort: field == null
          ? null
          : (_, ascending) => widget.controller.sortBy(field, ascending: ascending),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final sortIndex = _columnFields.indexOf(controller.sortField);

    return PaginatedDataTable(
      // Volta para a primeira página quando os filtros mudam.
      key: ValueKey(controller.filterVersion),
      header: Text('Vendas (${controller.visibleSales.length})'),
      rowsPerPage: _rowsPerPage,
      availableRowsPerPage: _pageSizes,
      onRowsPerPageChanged: (value) {
        if (value != null) setState(() => _rowsPerPage = value);
      },
      sortColumnIndex: sortIndex < 0 ? null : sortIndex,
      sortAscending: controller.sortAscending,
      showFirstLastButtons: true,
      columnSpacing: 24,
      columns: [
        _column('Data', 0),
        _column('Cliente', 1),
        _column('Produto', 2),
        _column('Qtd', 3, numeric: true),
        _column('Valor', 4, numeric: true),
        _column('Status', 5),
        _column('Pagamento', 6),
        _column('Observações', 7),
        _column('Ações', 8),
      ],
      source: _SalesDataSource(
        sales: controller.visibleSales,
        onEdit: widget.onEdit,
        onDelete: widget.onDelete,
      ),
    );
  }
}

class _SalesDataSource extends DataTableSource {
  _SalesDataSource({
    required this.sales,
    required this.onEdit,
    required this.onDelete,
  });

  final List<Sale> sales;
  final ValueChanged<Sale> onEdit;
  final ValueChanged<Sale> onDelete;

  @override
  DataRow? getRow(int index) {
    if (index >= sales.length) return null;
    final sale = sales[index];
    return DataRow.byIndex(
      index: index,
      cells: [
        DataCell(Text(BrDate.format(sale.date))),
        DataCell(Text(sale.clientName)),
        DataCell(Text(sale.product)),
        DataCell(Text('${sale.quantity}')),
        DataCell(Text(BrlCurrency.format(sale.amountInCents))),
        DataCell(sale.status.toChip()),
        DataCell(sale.paymentMethod?.toChip() ?? missingPaymentChip),
        DataCell(
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 220),
            child: Text(
              sale.notes,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ),
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'Editar',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => onEdit(sale),
              ),
              IconButton(
                tooltip: 'Excluir',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => onDelete(sale),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  bool get isRowCountApproximate => false;

  @override
  int get rowCount => sales.length;

  @override
  int get selectedRowCount => 0;
}
