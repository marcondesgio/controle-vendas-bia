import 'package:flutter/material.dart';

import '../../../../core/formatters/brl_currency.dart';
import '../../domain/services/sales_summary.dart';

/// Indicadores financeiros no topo da listagem.
class SummaryCards extends StatelessWidget {
  const SummaryCards({super.key, required this.summary});

  final SalesSummary summary;

  @override
  Widget build(BuildContext context) {
    final cards = [
      _SummaryCard(
        title: 'Recebido',
        subtitle: 'Pago + Enviado',
        value: BrlCurrency.format(summary.receivedCents),
        icon: Icons.trending_up,
        color: const Color(0xFF2E7D32),
      ),
      _SummaryCard(
        title: 'A receber',
        subtitle: 'Pendente',
        value: BrlCurrency.format(summary.awaitingCents),
        icon: Icons.hourglass_bottom,
        color: const Color(0xFFE65100),
      ),
      _SummaryCard(
        title: 'Perdido',
        subtitle: 'Cancelado + Devolvido',
        value: BrlCurrency.format(summary.lostCents),
        icon: Icons.trending_down,
        color: const Color(0xFFC62828),
      ),
      _SummaryCard(
        title: 'Pedidos',
        subtitle: 'Na seleção atual',
        value: '${summary.orderCount}',
        icon: Icons.receipt_long_outlined,
        color: Theme.of(context).colorScheme.primary,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 1000
            ? 4
            : constraints.maxWidth >= 560
                ? 2
                : 1;
        const spacing = 12.0;
        final width = (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [for (final card in cards) SizedBox(width: width, child: card)],
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String title;
  final String subtitle;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withAlpha(31),
              foregroundColor: color,
              child: Icon(icon),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.labelLarge),
                  Text(
                    value,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
