// lib/models/models.dart

class UserModel {
  final int id;
  final String username;
  final String email;
  final String role;

  UserModel({
    required this.id,
    required this.username,
    required this.email,
    required this.role,
  });

  bool get isAdmin => role == 'admin';

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json['id'],
    username: json['username'],
    email: json['email'],
    role: json['role'],
  );
}

class ResourceModel {
  final int id;
  final String name;
  final String type;
  final String? description;
  final int stock;
  final String? image;
  final double price;

  ResourceModel({
    required this.id,
    required this.name,
    required this.type,
    this.description,
    required this.stock,
    this.image,
    required this.price,
  });

  factory ResourceModel.fromJson(Map<String, dynamic> json) => ResourceModel(
    id: json['id'],
    name: json['name'],
    type: json['type'],
    description: json['description'],
    stock: json['stock'],
    image: json['image'],
    price: double.parse(json['price'].toString()),
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'type': type,
    'description': description,
    'stock': stock,
    'image': image,
    'price': price,
  };
}

class CartItemModel {
  final int id;
  final int resourceId;
  final String name;
  final String type;
  final double price;
  final String? image;
  final int quantity;
  final double subtotal;

  CartItemModel({
    required this.id,
    required this.resourceId,
    required this.name,
    required this.type,
    required this.price,
    this.image,
    required this.quantity,
    required this.subtotal,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) => CartItemModel(
    id: json['id'],
    resourceId: json['resource_id'],
    name: json['name'],
    type: json['type'],
    price: double.parse(json['price'].toString()),
    image: json['image'],
    quantity: json['quantity'],
    subtotal: double.parse(json['subtotal'].toString()),
  );
}
