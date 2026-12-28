import '../../domain/entities/customer_order_details.dart';

class CustomerOrderDetailsModel {
  final Map<String, dynamic> _json;

  const CustomerOrderDetailsModel.fromJson(this._json);

  static OrderMoney _money(dynamic value) {
    final json = value as Map<String, dynamic>;

    return OrderMoney(
      amount: json['amount'] as String,
      currencyCode: json['currencyCode'] as String,
    );
  }

  CustomerOrderDetails toEntity() {
    final connection = _json['lineItems'] as Map<String, dynamic>;
    final nodes = connection['nodes'] as List<dynamic>;

    return CustomerOrderDetails(
      id: _json['id'] as String,
      name: _json['name'] as String,
      items: List.unmodifiable(
        nodes.map((value) {
          final item = value as Map<String, dynamic>;

          return CustomerOrderItem(
            title: item['title'] as String,
            variantTitle: item['variantTitle'] as String?,
            quantity: item['quantity'] as int,
            total: _money(item['totalPrice']),
          );
        }),
      ),
      subtotal: _json['subtotal'] == null ? null : _money(_json['subtotal']),
      shipping: _money(_json['totalShipping']),
      tax: _json['totalTax'] == null ? null : _money(_json['totalTax']),
      total: _money(_json['totalPrice']),
    );
  }
}
