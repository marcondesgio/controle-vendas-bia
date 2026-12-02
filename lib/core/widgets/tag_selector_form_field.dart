import 'package:flutter/material.dart';

/// Seletor de uma única tag (ChoiceChips) integrado ao [Form], com
/// validação. Genérico: serve para status do pedido, forma de pagamento etc.
class TagSelectorFormField<T> extends FormField<T> {
  TagSelectorFormField({
    super.key,
    required String label,
    required List<T> options,
    required String Function(T option) labelOf,
    required Color Function(T option) colorOf,
    IconData Function(T option)? iconOf,
    super.initialValue,
    super.validator,
    ValueChanged<T?>? onChanged,
  }) : super(
          builder: (state) {
            final theme = Theme.of(state.context);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: theme.textTheme.labelLarge),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final option in options)
                      ChoiceChip(
                        label: Text(labelOf(option)),
                        avatar: iconOf == null
                            ? null
                            : Icon(
                                iconOf(option),
                                size: 18,
                                color: colorOf(option),
                              ),
                        showCheckmark: false,
                        selected: state.value == option,
                        selectedColor: colorOf(option).withAlpha(51),
                        side: BorderSide(
                          color: state.value == option
                              ? colorOf(option)
                              : theme.colorScheme.outlineVariant,
                        ),
                        onSelected: (_) {
                          state.didChange(option);
                          onChanged?.call(option);
                        },
                      ),
                  ],
                ),
                if (state.hasError)
                  Padding(
                    padding: const EdgeInsets.only(top: 6, left: 12),
                    child: Text(
                      state.errorText!,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: theme.colorScheme.error),
                    ),
                  ),
              ],
            );
          },
        );
}
