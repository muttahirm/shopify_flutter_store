import '../../domain/entities/customer_order.dart';

class CustomerOrderModel {
  final Map<String, dynamic> _json;

  const CustomerOrderModel.fromJson(this._json);

  CustomerOrder toEntity() {
    final total = _json['totalPrice'] as Map<String, dynamic>;

    return CustomerOrder(
      id: _json['id'] as String,
      name: _json['name'] as String,
      processedAt: DateTime.parse(_json['processedAt'] as String),
      totalAmount: total['amount'] as String,
      currencyCode: total['currencyCode'] as String,
      financialStatus: _json['financialStatus'] as String?,
      fulfillmentStatus: _json['fulfillmentStatus'] as String,
    );
  }
}

class CustomerOrdersPageModel {
  final List<CustomerOrderModel> orders;
  final bool hasNextPage;
  final String? endCursor;

  const CustomerOrdersPageModel({
    required this.orders,
    required this.hasNextPage,
    required this.endCursor,
  });

  factory CustomerOrdersPageModel.fromJson(Map<String, dynamic> json) {
    final nodes = json['nodes'] as List<dynamic>;
    final pageInfo = json['pageInfo'] as Map<String, dynamic>;

    return CustomerOrdersPageModel(
      orders: nodes
          .map(
            (node) => CustomerOrderModel.fromJson(node as Map<String, dynamic>),
          )
          .toList(),
      hasNextPage: pageInfo['hasNextPage'] as bool,
      endCursor: pageInfo['endCursor'] as String?,
    );
  }

  CustomerOrdersPage toEntity() {
    return CustomerOrdersPage(
      orders: List.unmodifiable(orders.map((order) => order.toEntity())),
      hasNextPage: hasNextPage,
      endCursor: endCursor,
    );
  }
}
