class MenuItemEntity {
  final String id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final String? category;
  final double? calories;
  final bool isAvailable;

  MenuItemEntity({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    this.category,
    this.calories,
    this.isAvailable = true,
  });
}
