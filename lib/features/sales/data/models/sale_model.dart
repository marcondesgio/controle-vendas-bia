import '../../../../core/formatters/br_date.dart';
import '../../domain/entities/order_status.dart';
import '../../domain/entities/payment_method.dart';
import '../../domain/entities/sale.dart';

/// Mapeamento entre o JSON persistido e a entidade [Sale] (Adapter/Mapper).
abstract final class SaleModel {
  static Sale fromJson(Map<String, dynamic> json) => Sale(
        id: json['id'] as String,
        clientName: json['clientName'] as String,
        product: json['product'] as String,
        quantity: (json['quantity'] as num).toInt(),
        amountInCents: (json['amountInCents'] as num).toInt(),
        status: OrderStatus.fromName(json['status'] as String),
        date: BrDate.fromIso(json['date'] as String),
        paymentMethod: PaymentMethod.tryFromName(json['paymentMethod'] as String?),
        notes: (json['notes'] as String?) ?? '',
      );

  static Map<String, dynamic> toJson(Sale sale) => {
        'id': sale.id,
        'clientName': sale.clientName,
        'product': sale.product,
        'quantity': sale.quantity,
        'amountInCents': sale.amountInCents,
        'status': sale.status.name,
        'date': BrDate.toIso(sale.date),
        'paymentMethod': sale.paymentMethod?.name,
        'notes': sale.notes,
      };
}
