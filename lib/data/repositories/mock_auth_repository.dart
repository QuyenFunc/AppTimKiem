import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/mock_data.dart';
import '../models/user_model.dart';

class MockAuthRepository implements AuthRepository {
  UserEntity? _currentUser;

  @override
  Future<UserEntity?> login(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1)); // Simulate network latency
    try {
      final user = MockData.users.firstWhere(
        (u) => u.email == email,
      );
      _currentUser = user;
      return user;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<UserEntity?> register(String name, String email, String password, UserRole role) async {
    await Future.delayed(const Duration(seconds: 1));
    final newUser = UserModel(
      id: 'u${MockData.users.length + 1}',
      name: name,
      email: email,
      role: role,
    );
    MockData.users.add(newUser);
    _currentUser = newUser;
    return newUser;
  }

  @override
  Future<void> logout() async {
    _currentUser = null;
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    return _currentUser;
  }
}
