import '../../domain/entities/restaurant_entity.dart';
import 'menu_item_model.dart';
import 'review_model.dart';

class RestaurantModel extends RestaurantEntity {
  RestaurantModel({
    required super.id,
    required super.name,
    required super.address,
    required super.imageUrl,
    required super.rating,
    required super.reviewCount,
    super.openingHours,
    super.phoneNumber,
    required super.latitude,
    required super.longitude,
    super.parkingType,
    super.facilities,
    super.capacity,
    super.vibes,
    super.cuisineType,
    super.dietaryTags,
    super.origin,
    super.priceRange,
    super.menu,
    super.reviews,
  });

  factory RestaurantModel.fromJson(Map<String, dynamic> json) {
    return RestaurantModel(
      id: json['id'],
      name: json['name'],
      address: json['address'],
      imageUrl: json['imageUrl'],
      rating: (json['rating'] as num).toDouble(),
      reviewCount: json['reviewCount'] as int,
      openingHours: json['openingHours'],
      phoneNumber: json['phoneNumber'],
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      parkingType: json['parkingType'],
      facilities: List<String>.from(json['facilities'] ?? []),
      capacity: json['capacity'],
      vibes: List<String>.from(json['vibes'] ?? []),
      cuisineType: json['cuisineType'],
      dietaryTags: List<String>.from(json['dietaryTags'] ?? []),
      origin: json['origin'],
      priceRange: json['priceRange'],
      menu: (json['menu'] as List?)
              ?.map((i) => MenuItemModel.fromJson(Map<String, dynamic>.from(i as Map)))
              .toList() ??
          [],
      reviews: (json['reviews'] as List?)
              ?.map((i) => ReviewModel.fromJson(Map<String, dynamic>.from(i as Map)))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'imageUrl': imageUrl,
      'rating': rating,
      'reviewCount': reviewCount,
      'openingHours': openingHours,
      'phoneNumber': phoneNumber,
      'latitude': latitude,
      'longitude': longitude,
      'parkingType': parkingType,
      'facilities': facilities,
      'capacity': capacity,
      'vibes': vibes,
      'cuisineType': cuisineType,
      'dietaryTags': dietaryTags,
      'origin': origin,
      'priceRange': priceRange,
      'menu': menu.map((i) => (i as MenuItemModel).toJson()).toList(),
      'reviews': reviews.map((i) => (i as ReviewModel).toJson()).toList(),
    };
  }
}
