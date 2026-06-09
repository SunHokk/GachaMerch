class LightConeModel {
  final String id;
  final String name;
  final int starRating;
  final String description;
  final int stock;
  final String image;
  final double price;
  final bool isActive;

  LightConeModel({
    required this.id,
    required this.name,
    required this.starRating,
    required this.description,
    required this.stock,
    required this.image,
    required this.price,
    this.isActive = true,
  });

  factory LightConeModel.fromJson(Map<String, dynamic> json) {
    return LightConeModel(
      id:          json['id']          ?? '',
      name:        json['name']        ?? '',
      starRating:  json['star_rating'] ?? 3,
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
    'star_rating': starRating,
    'description': description,
    'stock':       stock,
    'image':       image,
    'price':       price,
    'is_active':   isActive ? 1 : 0,
  };

  LightConeModel copyWith({
    String? id,
    String? name,
    int? starRating,
    String? description,
    int? stock,
    String? image,
    double? price,
    bool? isActive,
  }) {
    return LightConeModel(
      id:          id          ?? this.id,
      name:        name        ?? this.name,
      starRating:  starRating  ?? this.starRating,
      description: description ?? this.description,
      stock:       stock       ?? this.stock,
      image:       image       ?? this.image,
      price:       price       ?? this.price,
      isActive:    isActive    ?? this.isActive,
    );
  }

  // Full image URL for network images uploaded by admin
  String fullImageUrl(String baseUrl) {
    if (image.startsWith('http')) return image;
    if (image.startsWith('/uploads/')) {
      return '${baseUrl.replaceAll('/api', '')}$image';
    }
    return image;
  }
}