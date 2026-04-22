import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/restaurant_entity.dart';
import '../../domain/entities/review_entity.dart';
import '../../domain/repositories/restaurant_repository.dart';
import '../models/restaurant_model.dart';
import '../models/review_model.dart';

class FirebaseRestaurantRepository implements RestaurantRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'restaurants';

  @override
  Future<List<RestaurantEntity>> getRestaurants() async {
    final snapshot = await _firestore.collection(_collection).get();
    return snapshot.docs.map((doc) => RestaurantModel.fromJson(doc.data())).toList();
  }

  @override
  Future<List<RestaurantEntity>> searchRestaurants(String query) async {
    if (query.isEmpty) return getRestaurants();
    
    // Firestore doesn't support partial string match easily, 
    // for a graduation project, we'll fetch and filter or use a simple query.
    final snapshot = await _firestore.collection(_collection).get();
    return snapshot.docs
        .map((doc) => RestaurantModel.fromJson(doc.data()))
        .where((r) => r.name.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  @override
  Future<RestaurantEntity?> getRestaurantById(String id) async {
    final doc = await _firestore.collection(_collection).doc(id).get();
    if (doc.exists) {
      return RestaurantModel.fromJson(doc.data()!);
    }
    return null;
  }

  @override
  Future<void> addRestaurant(RestaurantEntity restaurant) async {
    final model = restaurant as RestaurantModel;
    await _firestore.collection(_collection).doc(model.id).set(model.toJson());
  }

  @override
  Future<void> updateRestaurant(RestaurantEntity restaurant) async {
    final model = restaurant as RestaurantModel;
    await _firestore.collection(_collection).doc(model.id).update(model.toJson());
  }

  @override
  Future<void> deleteRestaurant(String id) async {
    await _firestore.collection(_collection).doc(id).delete();
  }

  @override
  Future<void> addReview(String restaurantId, ReviewEntity review) async {
    final docRef = _firestore.collection(_collection).doc(restaurantId);
    final doc = await docRef.get();
    
    if (doc.exists) {
      final restaurant = RestaurantModel.fromJson(doc.data()!);
      final updatedReviews = List<ReviewEntity>.from(restaurant.reviews)..add(review);
      
      // Update rating
      final newRating = (restaurant.rating * restaurant.reviewCount + review.rating) / (restaurant.reviewCount + 1);
      
      final updatedModel = RestaurantModel(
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
      
      await docRef.update(updatedModel.toJson());
    }
  }
}
