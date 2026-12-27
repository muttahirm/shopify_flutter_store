class CustomerOrder {
  final String id;
  final String name;
  final DateTime processedAt;
  final String totalAmount;
  final String currencyCode;
  final String? financialStatus;
  final String fulfillmentStatus;

  const CustomerOrder({
    required this.id,
    required this.name,
    required this.processedAt,
    required this.totalAmount,
    required this.currencyCode,
    required this.financialStatus,
    required this.fulfillmentStatus,
  });
}

class CustomerOrdersPage {
  final List<CustomerOrder> orders;
  final bool hasNextPage;
  final String? endCursor;

  const CustomerOrdersPage({
    required this.orders,
    required this.hasNextPage,
    required this.endCursor,
  });
}
