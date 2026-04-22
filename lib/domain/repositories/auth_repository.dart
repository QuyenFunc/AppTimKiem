import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<UserEntity?> login(String email, String password);
  Future<UserEntity?> register(String name, String email, String password, UserRole role);
  Future<void> logout();
  Future<UserEntity?> getCurrentUser();
  Future<List<UserEntity>> getAllUsers();
  Future<void> deleteUser(String id);
  Future<void> updateUserFavorites(String userId, List<String> favoriteIds);
}
