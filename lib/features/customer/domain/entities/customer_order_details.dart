class OrderMoney {
  final String amount;
  final String currencyCode;

  const OrderMoney({required this.amount, required this.currencyCode});
}

class CustomerOrderItem {
  final String title;
  final String? variantTitle;
  final int quantity;
  final OrderMoney total;

  const CustomerOrderItem({
    required this.title,
    required this.variantTitle,
    required this.quantity,
    required this.total,
  });
}

class CustomerOrderDetails {
  final String id;
  final String name;
  final List<CustomerOrderItem> items;
  final OrderMoney? subtotal;
  final OrderMoney shipping;
  final OrderMoney? tax;
  final OrderMoney total;

  const CustomerOrderDetails({
    required this.id,
    required this.name,
    required this.items,
    required this.subtotal,
    required this.shipping,
    required this.tax,
    required this.total,
  });
}
