import 'package:firebase_database/firebase_database.dart';
import '../../domain/entities/restaurant_entity.dart';
import '../../domain/entities/review_entity.dart';
import '../../domain/repositories/restaurant_repository.dart';
import '../models/restaurant_model.dart';

class RealtimeRestaurantRepository implements RestaurantRepository {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref('restaurants');

  @override
  Future<List<RestaurantEntity>> getRestaurants() async {
    final snapshot = await _dbRef.get();
    if (snapshot.exists) {
      final data = Map<String, dynamic>.from(snapshot.value as Map);
      return data.values.map((v) => RestaurantModel.fromJson(Map<String, dynamic>.from(v))).toList();
    }
    return [];
  }

  @override
  Future<List<RestaurantEntity>> searchRestaurants(String query) async {
    final restaurants = await getRestaurants();
    if (query.isEmpty) return restaurants;
    return restaurants
        .where((r) => r.name.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  @override
  Future<RestaurantEntity?> getRestaurantById(String id) async {
    final snapshot = await _dbRef.child(id).get();
    if (snapshot.exists) {
      final data = Map<String, dynamic>.from(snapshot.value as Map);
      return RestaurantModel.fromJson(data);
    }
    return null;
  }

  @override
  Future<void> addRestaurant(RestaurantEntity restaurant) async {
    final model = restaurant as RestaurantModel;
    await _dbRef.child(model.id).set(model.toJson());
  }

  @override
  Future<void> updateRestaurant(RestaurantEntity restaurant) async {
    final model = restaurant as RestaurantModel;
    await _dbRef.child(model.id).update(model.toJson());
  }

  @override
  Future<void> deleteRestaurant(String id) async {
    await _dbRef.child(id).remove();
  }

  @override
  Future<void> addReview(String restaurantId, ReviewEntity review) async {
    final snapshot = await _dbRef.child(restaurantId).get();
    if (snapshot.exists) {
      final restaurant = RestaurantModel.fromJson(Map<String, dynamic>.from(snapshot.value as Map));
      final updatedReviews = List<ReviewEntity>.from(restaurant.reviews)..add(review);
      
      final newRating = (restaurant.rating * restaurant.reviewCount + review.rating) / (restaurant.reviewCount + 1);
      
      final updatedModel = RestaurantModel(
        id: restaurant.id,
        name: restaurant.name,
        address: restaurant.address,
        imageUrl: restaurant.imageUrl,
        rating: newRating,
        reviewCount: restaurant.reviewCount + 1,
        openingHours: restaurant.openingHours,
        phoneNumber: restaurant.phoneNumber,
        latitude: restaurant.latitude,
        longitude: restaurant.longitude,
        parkingType: restaurant.parkingType,
        facilities: restaurant.facilities,
        capacity: restaurant.capacity,
        vibes: restaurant.vibes,
        cuisineType: restaurant.cuisineType,
        dietaryTags: restaurant.dietaryTags,
        origin: restaurant.origin,
        priceRange: restaurant.priceRange,
        menu: restaurant.menu,
        reviews: updatedReviews,
        ownerId: restaurant.ownerId,
        status: restaurant.status,
        gallery: restaurant.gallery,
        views: restaurant.views,
      );
      
      await _dbRef.child(restaurantId).set(updatedModel.toJson());
    }
  }
}
