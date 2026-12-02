import 'package:flutter/material.dart';

import '../formatters/br_date.dart';

/// Campo de data no padrão dd/mm/aaaa.
///
/// Aceita digitação (com máscara) e também abre o seletor de data do
/// Material pelo ícone de calendário. Em ambos os casos o texto do campo
/// fica no formato dd/MM/yyyy.
class DatePickerFormField extends StatelessWidget {
  const DatePickerFormField({
    super.key,
    required this.controller,
    this.label = 'Data',
    this.firstDate,
    this.lastDate,
  });

  final TextEditingController controller;
  final String label;
  final DateTime? firstDate;
  final DateTime? lastDate;

  DateTime get _first => firstDate ?? DateTime(2000);
  DateTime get _last => lastDate ?? DateTime(2100, 12, 31);

  Future<void> _openPicker(BuildContext context) async {
    final typed = BrDate.tryParse(controller.text) ?? DateTime.now();
    final initial = typed.isBefore(_first)
        ? _first
        : (typed.isAfter(_last) ? _last : typed);

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: _first,
      lastDate: _last,
      locale: const Locale('pt', 'BR'),
      helpText: 'Selecione a data',
      cancelText: 'Cancelar',
      confirmText: 'Confirmar',
      fieldHintText: BrDate.hint,
      fieldLabelText: label,
      errorFormatText: 'Use o formato ${BrDate.hint}',
      errorInvalidText: 'Data fora do intervalo permitido',
    );
    if (picked != null) controller.text = BrDate.format(picked);
  }

  String? _validate(String? value) {
    if (value == null || value.trim().isEmpty) return 'Data é obrigatória';
    final date = BrDate.tryParse(value);
    if (date == null) return 'Data inválida (use ${BrDate.hint})';
    if (date.isBefore(_first) || date.isAfter(_last)) {
      return 'Data fora do intervalo permitido';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.datetime,
      inputFormatters: const [DateInputFormatter()],
      decoration: InputDecoration(
        labelText: label,
        hintText: BrDate.hint,
        prefixIcon: const Icon(Icons.event_outlined),
        suffixIcon: IconButton(
          tooltip: 'Abrir calendário',
          icon: const Icon(Icons.calendar_month),
          onPressed: () => _openPicker(context),
        ),
      ),
      validator: _validate,
    );
  }
}
