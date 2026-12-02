import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../formatters/brl_currency.dart';

/// Campo de valor em Real com máscara R$ 0,00.
class CurrencyFormField extends StatelessWidget {
  const CurrencyFormField({
    super.key,
    required this.controller,
    this.label = 'Valor',
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        hintText: BrlCurrency.format(0),
        prefixIcon: const Icon(Icons.payments_outlined),
      ),
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        const CurrencyInputFormatter(),
      ],
      validator: validator,
    );
  }
}
