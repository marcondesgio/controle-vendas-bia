import 'package:flutter/material.dart';

import '../../../../core/formatters/br_date.dart';
import '../../../../core/formatters/brl_currency.dart';
import '../../domain/entities/sale.dart';

abstract final class ConfirmDeleteDialog {
  static Future<bool> show(BuildContext context, Sale sale) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.delete_outline),
        title: const Text('Excluir venda?'),
        content: Text(
          '${sale.clientName} • ${sale.product}\n'
          '${BrlCurrency.format(sale.amountInCents)} em ${BrDate.format(sale.date)}\n\n'
          'Esta ação não pode ser desfeita.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }
}
