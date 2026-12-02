import 'package:flutter/material.dart';

import '../../../../core/widgets/tag_chip.dart';
import '../../domain/entities/order_status.dart';
import '../../domain/entities/payment_method.dart';

/// Cores e ícones das tags ficam na camada de apresentação: o domínio só
/// conhece o significado (enum), não a aparência.
extension OrderStatusStyle on OrderStatus {
  Color get color => switch (this) {
        OrderStatus.pago => const Color(0xFF2E7D32),
        OrderStatus.pendente => const Color(0xFFE65100),
        OrderStatus.enviado => const Color(0xFF1565C0),
        OrderStatus.cancelado => const Color(0xFF616161),
        OrderStatus.devolvido => const Color(0xFFC62828),
      };

  IconData get icon => switch (this) {
        OrderStatus.pago => Icons.check_circle_outline,
        OrderStatus.pendente => Icons.schedule,
        OrderStatus.enviado => Icons.local_shipping_outlined,
        OrderStatus.cancelado => Icons.block,
        OrderStatus.devolvido => Icons.assignment_return_outlined,
      };

  Widget toChip() => TagChip(label: label, color: color, icon: icon);
}

extension PaymentMethodStyle on PaymentMethod {
  Color get color => switch (this) {
        PaymentMethod.cartao => const Color(0xFF6A1B9A),
        PaymentMethod.dinheiro => const Color(0xFF2E7D32),
        PaymentMethod.transferencia => const Color(0xFF00838F),
        PaymentMethod.pix => const Color(0xFF00897B),
      };

  IconData get icon => switch (this) {
        PaymentMethod.cartao => Icons.credit_card,
        PaymentMethod.dinheiro => Icons.attach_money,
        PaymentMethod.transferencia => Icons.account_balance_outlined,
        PaymentMethod.pix => Icons.pix,
      };

  Widget toChip() => TagChip(label: label, color: color, icon: icon);
}

/// Tag para pedidos antigos sem forma de pagamento informada.
const Widget missingPaymentChip = TagChip(
  label: 'Não informado',
  color: Color(0xFF9E9E9E),
  icon: Icons.help_outline,
);
