/// Tags de forma de pagamento.
enum PaymentMethod {
  cartao('Cartão'),
  dinheiro('Dinheiro'),
  transferencia('Transferência'),
  pix('Pix');

  const PaymentMethod(this.label);

  final String label;

  static PaymentMethod? tryFromName(String? name) {
    if (name == null) return null;
    for (final method in values) {
      if (method.name == name) return method;
    }
    return null;
  }
}
