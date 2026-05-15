import 'menu_item_entity.dart';
import 'review_entity.dart';

class RestaurantEntity {
  final String id;
  final String name;
  final String address;
  final String imageUrl;
  final double rating;
  final int reviewCount;
  final String? openingHours;
  final String? phoneNumber;
  final double latitude;
  final double longitude;
  final String? parkingType;
  final List<String> facilities;
  final String? capacity;
  final List<String> vibes;
  final String? cuisineType;
  final List<String> dietaryTags;
  final String? origin;
  final String? priceRange;
  final List<MenuItemEntity> menu;
  final List<ReviewEntity> reviews;
  final String? ownerId;
  final String? status;
  final List<String> gallery;
  final int views;

  RestaurantEntity({
    required this.id,
    required this.name,
    required this.address,
    required this.imageUrl,
    required this.rating,
    required this.reviewCount,
    this.openingHours,
    this.phoneNumber,
    required this.latitude,
    required this.longitude,
    this.parkingType,
    this.facilities = const [],
    this.capacity,
    this.vibes = const [],
    this.cuisineType,
    this.dietaryTags = const [],
    this.origin,
    this.priceRange,
    this.menu = const [],
    this.reviews = const [],
    this.ownerId,
    this.status,
    this.gallery = const [],
    this.views = 0,
  });
}
