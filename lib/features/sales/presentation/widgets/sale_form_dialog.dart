import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/formatters/br_date.dart';
import '../../../../core/formatters/brl_currency.dart';
import '../../../../core/validators/validators.dart';
import '../../../../core/widgets/currency_form_field.dart';
import '../../../../core/widgets/date_picker_form_field.dart';
import '../../../../core/widgets/tag_selector_form_field.dart';
import '../../domain/entities/order_status.dart';
import '../../domain/entities/payment_method.dart';
import '../../domain/entities/sale.dart';
import '../styles/tag_styles.dart';
import 'product_combo_field.dart';

/// Formulário de criação/edição de venda.
///
/// Recebe uma função [onSubmit] que persiste a venda e devolve a mensagem de
/// erro (ou `null`). O diálogo só fecha quando a gravação dá certo.
class SaleFormDialog extends StatefulWidget {
  const SaleFormDialog({
    super.key,
    this.initial,
    this.products = const [],
    this.unitPrices = const {},
    required this.onSubmit,
  });

  /// `null` = nova venda.
  final Sale? initial;

  /// Produtos exibidos na combobox.
  final List<String> products;

  /// Último preço unitário (centavos) de cada produto, para sugerir o valor.
  final Map<String, int> unitPrices;
  final Future<String?> Function(Sale sale) onSubmit;

  static Future<bool?> show(
    BuildContext context, {
    Sale? initial,
    List<String> products = const [],
    Map<String, int> unitPrices = const {},
    required Future<String?> Function(Sale sale) onSubmit,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => SaleFormDialog(
        initial: initial,
        products: products,
        unitPrices: unitPrices,
        onSubmit: onSubmit,
      ),
    );
  }

  @override
  State<SaleFormDialog> createState() => _SaleFormDialogState();
}

class _SaleFormDialogState extends State<SaleFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _clientController;
  late final TextEditingController _productController;
  late final TextEditingController _quantityController;
  late final TextEditingController _amountController;
  late final TextEditingController _dateController;
  late final TextEditingController _notesController;

  OrderStatus? _status;
  PaymentMethod? _payment;
  bool _saving = false;
  String? _error;

  bool get _isNew => widget.initial == null;

  @override
  void initState() {
    super.initState();
    final sale = widget.initial;
    _clientController = TextEditingController(text: sale?.clientName ?? '');
    _productController = TextEditingController(text: sale?.product ?? '');
    _quantityController = TextEditingController(text: '${sale?.quantity ?? 1}');
    _amountController = TextEditingController(
      text: sale == null ? '' : BrlCurrency.format(sale.amountInCents),
    );
    _dateController = TextEditingController(
      text: BrDate.format(sale?.date ?? DateTime.now()),
    );
    _notesController = TextEditingController(text: sale?.notes ?? '');
    _status = sale?.status ?? OrderStatus.pendente;
    _payment = sale?.paymentMethod;
  }

  @override
  void dispose() {
    _clientController.dispose();
    _productController.dispose();
    _quantityController.dispose();
    _amountController.dispose();
    _dateController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  /// Ao escolher um produto com o valor vazio, sugere último preço × quantidade.
  void _onProductSelected(String product) {
    final unit = widget.unitPrices[product];
    if (unit == null || BrlCurrency.parseToCents(_amountController.text) > 0) return;
    final quantity = int.tryParse(_quantityController.text) ?? 1;
    _amountController.text = BrlCurrency.format(unit * (quantity < 1 ? 1 : quantity));
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final sale = Sale(
      id: widget.initial?.id ?? '',
      clientName: _clientController.text.trim(),
      product: _productController.text.trim(),
      quantity: int.parse(_quantityController.text),
      amountInCents: BrlCurrency.parseToCents(_amountController.text),
      status: _status!,
      date: BrDate.tryParse(_dateController.text)!,
      paymentMethod: _payment,
      notes: _notesController.text.trim(),
    );

    setState(() {
      _saving = true;
      _error = null;
    });
    final error = await widget.onSubmit(sale);
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _saving = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      title: Text(_isNew ? 'Nova venda' : 'Editar venda'),
      content: SizedBox(
        width: 560,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 4),
                TextFormField(
                  controller: _clientController,
                  decoration: const InputDecoration(
                    labelText: 'Nome do cliente',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  textCapitalization: TextCapitalization.words,
                  validator: (v) => Validators.required(v, field: 'Nome do cliente'),
                ),
                const SizedBox(height: 16),
                ProductComboField(
                  controller: _productController,
                  products: widget.products,
                  onSelected: _onProductSelected,
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 110,
                      child: TextFormField(
                        controller: _quantityController,
                        decoration: const InputDecoration(labelText: 'Qtd'),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(4),
                        ],
                        validator: (v) {
                          final n = int.tryParse(v ?? '');
                          return (n == null || n < 1) ? 'Mín. 1' : null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CurrencyFormField(
                        controller: _amountController,
                        label: 'Valor total',
                        validator: (v) =>
                            Validators.required(v, field: 'Valor'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                DatePickerFormField(controller: _dateController),
                const SizedBox(height: 20),
                TagSelectorFormField<OrderStatus>(
                  label: 'Status do pedido',
                  options: OrderStatus.values,
                  initialValue: _status,
                  labelOf: (s) => s.label,
                  colorOf: (s) => s.color,
                  iconOf: (s) => s.icon,
                  validator: (v) => v == null ? 'Selecione o status' : null,
                  onChanged: (v) => _status = v,
                ),
                const SizedBox(height: 20),
                TagSelectorFormField<PaymentMethod>(
                  label: 'Forma de pagamento',
                  options: PaymentMethod.values,
                  initialValue: _payment,
                  labelOf: (p) => p.label,
                  colorOf: (p) => p.color,
                  iconOf: (p) => p.icon,
                  validator: (v) =>
                      v == null ? 'Selecione a forma de pagamento' : null,
                  onChanged: (v) => _payment = v,
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _notesController,
                  decoration: const InputDecoration(
                    labelText: 'Observações',
                    prefixIcon: Icon(Icons.notes_outlined),
                  ),
                  maxLines: 2,
                ),
                if (_error != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    _error!,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _saving ? null : _submit,
          child: _saving
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(_isNew ? 'Cadastrar' : 'Salvar'),
        ),
      ],
    );
  }
}
