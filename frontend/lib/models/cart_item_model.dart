class CartItemModel {
  final String itemId;
  final String itemType; // 'resource' or 'light_cone'
  final String name;
  final String image;
  final double unitPrice;
  int quantity;

  CartItemModel({
    required this.itemId,
    required this.itemType,
    required this.name,
    required this.image,
    required this.unitPrice,
    this.quantity = 1,
  });

  double get subtotal => unitPrice * quantity;

  Map<String, dynamic> toOrderJson() => {
    'item_type': itemType,
    'item_id':   itemId,
    'quantity':  quantity,
  };

  CartItemModel copyWith({int? quantity}) {
    return CartItemModel(
      itemId:    itemId,
      itemType:  itemType,
      name:      name,
      image:     image,
      unitPrice: unitPrice,
      quantity:  quantity ?? this.quantity,
    );
  }
}