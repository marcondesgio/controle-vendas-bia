import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/router/app_routes.dart';

import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../domain/entities/sale.dart';
import '../controllers/sales_controller.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/sale_form_dialog.dart';
import '../widgets/sales_filter_bar.dart';
import '../widgets/sales_table.dart';
import '../widgets/summary_cards.dart';

/// Tela principal: listagem (CRUD) das vendas.
class SalesPage extends StatelessWidget {
  const SalesPage({super.key});

  Future<void> _create(BuildContext context) async {
    final controller = context.read<SalesController>();
    final saved = await SaleFormDialog.show(
      context,
      products: controller.productNames,
      unitPrices: controller.unitPrices,
      onSubmit: (sale) => controller.save(sale, isNew: true),
    );
    if (saved == true && context.mounted) _toast(context, 'Venda cadastrada');
  }

  Future<void> _edit(BuildContext context, Sale sale) async {
    final controller = context.read<SalesController>();
    final saved = await SaleFormDialog.show(
      context,
      initial: sale,
      products: controller.productNames,
      unitPrices: controller.unitPrices,
      onSubmit: (updated) => controller.save(updated, isNew: false),
    );
    if (saved == true && context.mounted) _toast(context, 'Venda atualizada');
  }

  Future<void> _delete(BuildContext context, Sale sale) async {
    final controller = context.read<SalesController>();
    final confirmed = await ConfirmDeleteDialog.show(context, sale);
    if (!confirmed || !context.mounted) return;
    final error = await controller.delete(sale);
    if (context.mounted) _toast(context, error ?? 'Venda excluída');
  }

  void _toast(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final controller = context.watch<SalesController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Controle de Vendas'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: FilledButton.tonalIcon(
              onPressed: () => context.go(AppRoutes.dashboard),
              icon: const Icon(Icons.insights),
              label: const Text('Dashboard 2.0'),
            ),
          ),
          if (auth.user != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Center(child: Text('Olá, ${auth.user!.firstName}')),
            ),
          IconButton(
            tooltip: 'Sair',
            icon: const Icon(Icons.logout),
            onPressed: auth.signOut,
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: controller.isLoading ? null : () => _create(context),
        icon: const Icon(Icons.add),
        label: const Text('Nova venda'),
      ),
      body: _buildBody(context, controller),
    );
  }

  Widget _buildBody(BuildContext context, SalesController controller) {
    if (controller.isLoading && controller.totalCount == 0) {
      return const Center(child: CircularProgressIndicator());
    }
    if (controller.loadError != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(controller.loadError!),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: controller.load,
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 96),
      children: [
        SummaryCards(summary: controller.summary),
        const SizedBox(height: 24),
        SalesFilterBar(controller: controller),
        const SizedBox(height: 16),
        if (controller.visibleSales.isEmpty)
          _EmptyState(hasFilters: controller.hasActiveFilters)
        else
          SalesTable(
            controller: controller,
            onEdit: (sale) => _edit(context, sale),
            onDelete: (sale) => _delete(context, sale),
          ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.hasFilters});

  final bool hasFilters;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 56,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 12),
          Text(
            hasFilters
                ? 'Nenhuma venda encontrada com esses filtros.'
                : 'Nenhuma venda cadastrada ainda.',
          ),
        ],
      ),
    );
  }
}
