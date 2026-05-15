import 'package:flutter/material.dart';
import '../../domain/entities/restaurant_entity.dart';
import '../../domain/repositories/restaurant_repository.dart';

class OwnerProvider extends ChangeNotifier {
  final RestaurantRepository restaurantRepository;
  List<RestaurantEntity> _myRestaurants = [];
  bool _isLoading = false;
  String? _currentOwnerId;

  OwnerProvider(this.restaurantRepository);

  List<RestaurantEntity> get myRestaurants => _myRestaurants;
  bool get isLoading => _isLoading;

  void setOwner(String? ownerId) {
    if (_currentOwnerId != ownerId) {
      _currentOwnerId = ownerId;
      if (ownerId != null) {
        fetchMyRestaurants();
      } else {
        _myRestaurants = [];
        notifyListeners();
      }
    }
  }

  Future<void> fetchMyRestaurants() async {
    if (_currentOwnerId == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      final all = await restaurantRepository.getRestaurants();
      _myRestaurants = all.where((r) => r.ownerId == _currentOwnerId).toList();
    } catch (e) {
      debugPrint('Error fetching owner restaurants: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
