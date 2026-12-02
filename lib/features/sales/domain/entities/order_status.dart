/// Tags de status do pedido.
enum OrderStatus {
  pago('Pago'),
  pendente('Pendente'),
  enviado('Enviado'),
  cancelado('Cancelado'),
  devolvido('Devolvido');

  const OrderStatus(this.label);

  final String label;

  /// Dinheiro já recebido (pedido pago ou já enviado ao cliente).
  bool get isReceived => this == pago || this == enviado;

  /// Valor ainda a receber.
  bool get isAwaitingPayment => this == pendente;

  /// Venda que não gerou receita.
  bool get isLost => this == cancelado || this == devolvido;

  static OrderStatus fromName(String name) =>
      values.firstWhere((s) => s.name == name);
}
