import '../entities/restaurant_entity.dart';
import '../entities/review_entity.dart';

abstract class RestaurantRepository {
  Future<List<RestaurantEntity>> getRestaurants();
  Future<List<RestaurantEntity>> searchRestaurants(String query);
  Future<RestaurantEntity?> getRestaurantById(String id);
  Future<void> addRestaurant(RestaurantEntity restaurant);
  Future<void> updateRestaurant(RestaurantEntity restaurant);
  Future<void> deleteRestaurant(String id);
  Future<void> addReview(String restaurantId, ReviewEntity review);
}
