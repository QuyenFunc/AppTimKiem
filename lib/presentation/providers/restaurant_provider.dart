import 'package:flutter/material.dart';
import '../../domain/entities/restaurant_entity.dart';
import '../../domain/entities/review_entity.dart';
import '../../domain/repositories/restaurant_repository.dart';

class RestaurantProvider extends ChangeNotifier {
  final RestaurantRepository repository;
  List<RestaurantEntity> _restaurants = [];
  List<RestaurantEntity> _filteredRestaurants = [];
  bool _isLoading = false;

  RestaurantProvider(this.repository);

  List<RestaurantEntity> get restaurants => _restaurants;
  List<RestaurantEntity> get filteredRestaurants =>
      _filteredRestaurants.isEmpty && _restaurants.isNotEmpty
          ? _restaurants
          : _filteredRestaurants;
  bool get isLoading => _isLoading;

  Future<void> fetchRestaurants() async {
    _isLoading = true;
    notifyListeners();
    _restaurants = await repository.getRestaurants();
    _isLoading = false;
    notifyListeners();
  }

  // Seed data to Firebase
  Future<void> seedData(List<RestaurantEntity> mockRestaurants) async {
    _isLoading = true;
    notifyListeners();
    for (var r in mockRestaurants) {
      await repository.addRestaurant(r);
    }
    await fetchRestaurants();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> search(String query) async {
    _isLoading = true;
    notifyListeners();
    _filteredRestaurants = _restaurants
        .where((r) => r.name.toLowerCase().contains(query.toLowerCase()) || 
                      r.address.toLowerCase().contains(query.toLowerCase()))
        .toList();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> filter({
    String? cuisine,
    String? price,
    List<String>? facilities,
    List<String>? vibes,
  }) async {
    _isLoading = true;
    notifyListeners();

    _filteredRestaurants = _restaurants.where((r) {
      if (cuisine != null && r.cuisineType?.toLowerCase() != cuisine.toLowerCase()) return false;
      if (price != null && r.priceRange?.trim() != price.trim()) return false;
      if (facilities != null && facilities.isNotEmpty) {
        if (!facilities.every((f) => r.facilities.contains(f))) return false;
      }
      if (vibes != null && vibes.isNotEmpty) {
        if (!vibes.every((v) => r.vibes.contains(v))) return false;
      }
      return true;
    }).toList();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addReview(String restaurantId, ReviewEntity review) async {
    await repository.addReview(restaurantId, review);
    await fetchRestaurants(); // Refresh data
  }

  Future<void> addRestaurant(RestaurantEntity restaurant) async {
    await repository.addRestaurant(restaurant);
    await fetchRestaurants();
  }

  Future<void> updateRestaurant(RestaurantEntity restaurant) async {
    await repository.updateRestaurant(restaurant);
    await fetchRestaurants();
  }

  Future<void> deleteRestaurant(String id) async {
    await repository.deleteRestaurant(id);
    await fetchRestaurants();
  }

  List<RestaurantEntity> getPersonalizedSuggestions(String? userId) {
    if (userId == null || _restaurants.isEmpty) return _restaurants.take(5).toList();

    // Tìm các thể loại món ăn mà người dùng đã đánh giá cao (>= 4 sao)
    final highRatedCuisines = _restaurants
        .where((r) => r.reviews.any((rv) => rv.user.id == userId && rv.rating >= 4.0))
        .map((r) => r.cuisineType)
        .whereType<String>()
        .toSet();

    if (highRatedCuisines.isEmpty) {
      // Nếu chưa có đánh giá, gợi ý quán có rating cao nhất
      var sorted = List<RestaurantEntity>.from(_restaurants);
      sorted.sort((a, b) => b.rating.compareTo(a.rating));
      return sorted.take(5).toList();
    }

    // Gợi ý các quán cùng thể loại mà người dùng chưa đánh giá
    return _restaurants.where((r) {
      bool isMatchCuisine = highRatedCuisines.contains(r.cuisineType);
      bool notReviewedByUser = !r.reviews.any((rv) => rv.user.id == userId);
      return isMatchCuisine && notReviewedByUser;
    }).toList();
  }
}
