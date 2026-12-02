import 'package:flutter/material.dart';

import '../../../../core/utils/text_normalizer.dart';
import '../../../../core/validators/validators.dart';

/// Combobox de produtos: abre a lista de todos os produtos cadastrados,
/// filtra enquanto digita (ignorando acentos) e também aceita um produto novo.
class ProductComboField extends StatefulWidget {
  const ProductComboField({
    super.key,
    required this.controller,
    required this.products,
    this.onSelected,
  });

  final TextEditingController controller;
  final List<String> products;
  final ValueChanged<String>? onSelected;

  @override
  State<ProductComboField> createState() => _ProductComboFieldState();
}

class _ProductComboFieldState extends State<ProductComboField> {
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  Iterable<String> _options(TextEditingValue value) {
    final query = TextNormalizer.normalize(value.text.trim());
    if (query.isEmpty) return widget.products;
    // Produto já escolhido exatamente: mostra a lista inteira de novo.
    if (widget.products.any((p) => TextNormalizer.normalize(p) == query)) {
      return widget.products;
    }
    return widget.products.where((p) => TextNormalizer.normalize(p).contains(query));
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => RawAutocomplete<String>(
        textEditingController: widget.controller,
        focusNode: _focusNode,
        optionsBuilder: _options,
        onSelected: widget.onSelected,
        fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
          return TextFormField(
            controller: controller,
            focusNode: focusNode,
            decoration: InputDecoration(
              labelText: 'Produto',
              helperText: 'Escolha da lista ou digite um produto novo',
              prefixIcon: const Icon(Icons.inventory_2_outlined),
              suffixIcon: IconButton(
                tooltip: 'Ver todos os produtos',
                icon: const Icon(Icons.arrow_drop_down),
                onPressed: () {
                  if (focusNode.hasFocus) {
                    focusNode.unfocus();
                  } else {
                    focusNode.requestFocus();
                  }
                },
              ),
            ),
            onFieldSubmitted: (_) => onFieldSubmitted(),
            validator: (v) => Validators.required(v, field: 'Produto'),
          );
        },
        optionsViewBuilder: (context, onSelected, options) {
          final theme = Theme.of(context);
          return Align(
            alignment: Alignment.topLeft,
            child: Material(
              elevation: 4,
              borderRadius: BorderRadius.circular(8),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: 280,
                  maxWidth: constraints.maxWidth,
                ),
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  shrinkWrap: true,
                  itemCount: options.length,
                  itemBuilder: (context, index) {
                    final option = options.elementAt(index);
                    final selected = option == widget.controller.text;
                    return ListTile(
                      dense: true,
                      title: Text(option),
                      trailing: selected
                          ? Icon(Icons.check, size: 18, color: theme.colorScheme.primary)
                          : null,
                      onTap: () => onSelected(option),
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
