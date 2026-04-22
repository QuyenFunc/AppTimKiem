import '../../domain/entities/restaurant_entity.dart';
import '../../domain/entities/review_entity.dart';
import '../../domain/repositories/restaurant_repository.dart';
import '../datasources/mock_data.dart';
import '../models/restaurant_model.dart';

class MockRestaurantRepository implements RestaurantRepository {
  @override
  Future<List<RestaurantEntity>> getRestaurants() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return MockData.restaurants;
  }

  @override
  Future<List<RestaurantEntity>> searchRestaurants(String query) async {
    await Future.delayed(const Duration(milliseconds: 500));
    if (query.isEmpty) return MockData.restaurants;
    return MockData.restaurants
        .where((r) => r.name.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  @override
  Future<RestaurantEntity?> getRestaurantById(String id) async {
    try {
      return MockData.restaurants.firstWhere((r) => r.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> addRestaurant(RestaurantEntity restaurant) async {
    MockData.restaurants.add(restaurant as RestaurantModel);
  }

  @override
  Future<void> updateRestaurant(RestaurantEntity restaurant) async {
    final index = MockData.restaurants.indexWhere((r) => r.id == restaurant.id);
    if (index != -1) {
      MockData.restaurants[index] = restaurant as RestaurantModel;
    }
  }

  @override
  Future<void> deleteRestaurant(String id) async {
    MockData.restaurants.removeWhere((r) => r.id == id);
  }

  @override
  Future<void> addReview(String restaurantId, ReviewEntity review) async {
    final index = MockData.restaurants.indexWhere((r) => r.id == restaurantId);
    if (index != -1) {
      final restaurant = MockData.restaurants[index];
      final updatedReviews = List<ReviewEntity>.from(restaurant.reviews)..add(review);
      
      // Update rating (simplified)
      final newRating = (restaurant.rating * restaurant.reviewCount + review.rating) / (restaurant.reviewCount + 1);
      
      MockData.restaurants[index] = RestaurantModel(
        id: restaurant.id,
        name: restaurant.name,
        address: restaurant.address,
        imageUrl: restaurant.imageUrl,
        rating: newRating,
        reviewCount: restaurant.reviewCount + 1,
        openingHours: restaurant.openingHours,
        latitude: restaurant.latitude,
        longitude: restaurant.longitude,
        menu: restaurant.menu,
        reviews: updatedReviews,
      );
    }
  }
}
