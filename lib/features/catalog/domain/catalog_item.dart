class CatalogItem {
  const CatalogItem({
    required this.id,
    required this.title,
    required this.categoryId,
    required this.imageUrl,
    required this.price,
    required this.rating,
    required this.restaurant,
    required this.restaurantId,
    required this.cuisine,
    required this.deliveryMin,
    required this.deliveryMax,
    this.badge,
    this.isActive = true,
    this.sortOrder = 0,
  });

  final String id;
  final String title;
  final String categoryId;
  final String imageUrl;
  final double price;
  final double rating;
  final String restaurant;
  final String restaurantId;
  final String cuisine;
  final int deliveryMin;
  final int deliveryMax;
  final String? badge;
  final bool isActive;
  final int sortOrder;

  String get deliveryTimeFormatted => '$deliveryMin-$deliveryMax min';

  factory CatalogItem.fromMap(String id, Map<String, dynamic> map) {
    return CatalogItem(
      id: id,
      title: map['title'] as String? ?? '',
      categoryId: map['categoryId'] as String? ?? '',
      imageUrl: map['imageUrl'] as String? ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      rating: (map['rating'] as num?)?.toDouble() ?? 0.0,
      restaurant: map['restaurant'] as String? ?? '',
      restaurantId: map['restaurantId'] as String? ?? 'restaurant_001',
      cuisine: map['cuisine'] as String? ?? '',
      deliveryMin: (map['deliveryMin'] as num?)?.toInt() ?? 20,
      deliveryMax: (map['deliveryMax'] as num?)?.toInt() ?? 30,
      badge: map['badge'] as String?,
      isActive: map['isActive'] as bool? ?? true,
      sortOrder: (map['sortOrder'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() => {
    'title': title,
    'categoryId': categoryId,
    'imageUrl': imageUrl,
    'price': price,
    'rating': rating,
    'restaurant': restaurant,
    'restaurantId': restaurantId,
    'cuisine': cuisine,
    'deliveryMin': deliveryMin,
    'deliveryMax': deliveryMax,
    'badge': badge,
    'isActive': isActive,
    'sortOrder': sortOrder,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CatalogItem &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
