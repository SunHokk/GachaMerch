class OrderItemModel {
  final String id;
  final String orderId;
  final String itemType;
  final String itemId;
  final String itemName;
  final int quantity;
  final double unitPrice;
  final double subtotal;

  OrderItemModel({
    required this.id,
    required this.orderId,
    required this.itemType,
    required this.itemId,
    required this.itemName,
    required this.quantity,
    required this.unitPrice,
    required this.subtotal,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id:        json['id']        ?? '',
      orderId:   json['order_id']  ?? '',
      itemType:  json['item_type'] ?? '',
      itemId:    json['item_id']   ?? '',
      itemName:  json['item_name'] ?? '',
      quantity:  json['quantity']  ?? 1,
      unitPrice: double.tryParse(json['unit_price'].toString()) ?? 0.0,
      subtotal:  double.tryParse(json['subtotal'].toString())   ?? 0.0,
    );
  }
}

class OrderModel {
  final String id;
  final String userId;
  final double totalAmount;
  final String status;
  final DateTime createdAt;
  final List<OrderItemModel> items;

  OrderModel({
    required this.id,
    required this.userId,
    required this.totalAmount,
    required this.status,
    required this.createdAt,
    required this.items,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final itemsList = (json['items'] as List<dynamic>? ?? [])
        .map((i) => OrderItemModel.fromJson(i as Map<String, dynamic>))
        .toList();

    return OrderModel(
      id:          json['id']           ?? '',
      userId:      json['user_id']      ?? '',
      totalAmount: double.tryParse(json['total_amount'].toString()) ?? 0.0,
      status:      json['status']       ?? 'pending',
      createdAt:   DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      items:       itemsList,
    );
  }
}