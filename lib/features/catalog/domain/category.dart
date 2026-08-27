class Category {
  const Category({
    required this.id,
    required this.name,
    required this.imageUrl,
    this.itemCount = 0,
    this.sortOrder = 0,
    this.isActive = true,
  });

  final String id;
  final String name;
  final String imageUrl;
  final int itemCount;
  final int sortOrder;
  final bool isActive;

  factory Category.fromMap(String id, Map<String, dynamic> map) {
    return Category(
      id: id,
      name: map['name'] as String? ?? '',
      imageUrl: map['imageUrl'] as String? ?? '',
      itemCount: (map['itemCount'] as num?)?.toInt() ?? 0,
      sortOrder: (map['sortOrder'] as num?)?.toInt() ?? 0,
      isActive: map['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'imageUrl': imageUrl,
    'itemCount': itemCount,
    'sortOrder': sortOrder,
    'isActive': isActive,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Category && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
