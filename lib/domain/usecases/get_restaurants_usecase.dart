import '../repositories/restaurant_repository.dart';
import '../entities/restaurant_entity.dart';

class GetRestaurantsUsecase {
  final RestaurantRepository repository;
  GetRestaurantsUsecase(this.repository);

  Future<List<RestaurantEntity>> execute() {
    return repository.getRestaurants();
  }
}
