class ResourceModel {
  final String id;
  final String name;
  final String category;
  final String description;
  final int stock;
  final String image;
  final double price;
  final bool isActive;

  ResourceModel({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.stock,
    required this.image,
    required this.price,
    this.isActive = true,
  });

  factory ResourceModel.fromJson(Map<String, dynamic> json) {
    return ResourceModel(
      id:          json['id']          ?? '',
      name:        json['name']        ?? '',
      category:    json['category']    ?? '',
      description: json['description'] ?? '',
      stock:       json['stock']       ?? 0,
      image:       json['image']       ?? '',
      price:       double.tryParse(json['price'].toString()) ?? 0.0,
      isActive:    (json['is_active']  ?? 1) == 1,
    );
  }

  Map<String, dynamic> toJson() => {
    'id':          id,
    'name':        name,
    'category':    category,
    'description': description,
    'stock':       stock,
    'image':       image,
    'price':       price,
    'is_active':   isActive ? 1 : 0,
  };

  ResourceModel copyWith({
    String? id,
    String? name,
    String? category,
    String? description,
    int? stock,
    String? image,
    double? price,
    bool? isActive,
  }) {
    return ResourceModel(
      id:          id          ?? this.id,
      name:        name        ?? this.name,
      category:    category    ?? this.category,
      description: description ?? this.description,
      stock:       stock       ?? this.stock,
      image:       image       ?? this.image,
      price:       price       ?? this.price,
      isActive:    isActive    ?? this.isActive,
    );
  }
}