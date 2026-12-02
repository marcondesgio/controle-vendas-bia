import 'package:flutter/material.dart';

import '../../domain/entities/order_status.dart';
import '../../domain/entities/payment_method.dart';
import '../controllers/sales_controller.dart';
import '../styles/tag_styles.dart';

/// Busca por texto + filtros por tag de status e forma de pagamento.
class SalesFilterBar extends StatefulWidget {
  const SalesFilterBar({super.key, required this.controller});

  final SalesController controller;

  @override
  State<SalesFilterBar> createState() => _SalesFilterBarState();
}

class _SalesFilterBarState extends State<SalesFilterBar> {
  late final TextEditingController _searchController =
      TextEditingController(text: widget.controller.search);

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearAll() {
    _searchController.clear();
    widget.controller.clearFilters();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Buscar por cliente, produto ou observação',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Limpar busca',
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            setState(_searchController.clear);
                            controller.setSearch('');
                          },
                        ),
                ),
                onChanged: (value) {
                  setState(() {}); // atualiza o botão de limpar
                  controller.setSearch(value);
                },
              ),
            ),
            if (controller.hasActiveFilters) ...[
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: _clearAll,
                icon: const Icon(Icons.filter_alt_off_outlined),
                label: const Text('Limpar filtros'),
              ),
            ],
          ],
        ),
        const SizedBox(height: 12),
        Text('Status do pedido', style: theme.textTheme.labelMedium),
        const SizedBox(height: 6),
        _FilterChips<OrderStatus>(
          options: OrderStatus.values,
          selected: controller.statusFilter,
          labelOf: (s) => s.label,
          colorOf: (s) => s.color,
          iconOf: (s) => s.icon,
          onSelected: controller.setStatusFilter,
        ),
        const SizedBox(height: 10),
        Text('Forma de pagamento', style: theme.textTheme.labelMedium),
        const SizedBox(height: 6),
        _FilterChips<PaymentMethod>(
          options: PaymentMethod.values,
          selected: controller.paymentFilter,
          labelOf: (p) => p.label,
          colorOf: (p) => p.color,
          iconOf: (p) => p.icon,
          onSelected: controller.setPaymentFilter,
        ),
      ],
    );
  }
}

class _FilterChips<T> extends StatelessWidget {
  const _FilterChips({
    required this.options,
    required this.selected,
    required this.labelOf,
    required this.colorOf,
    required this.iconOf,
    required this.onSelected,
  });

  final List<T> options;
  final T? selected;
  final String Function(T) labelOf;
  final Color Function(T) colorOf;
  final IconData Function(T) iconOf;
  final ValueChanged<T?> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final option in options)
          FilterChip(
            label: Text(labelOf(option)),
            avatar: Icon(iconOf(option), size: 18, color: colorOf(option)),
            showCheckmark: false,
            selected: selected == option,
            selectedColor: colorOf(option).withAlpha(51),
            side: BorderSide(
              color: selected == option
                  ? colorOf(option)
                  : Theme.of(context).colorScheme.outlineVariant,
            ),
            // Clicar de novo na tag selecionada remove o filtro.
            onSelected: (isSelected) => onSelected(isSelected ? option : null),
          ),
      ],
    );
  }
}
