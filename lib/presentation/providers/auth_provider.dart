import 'package:flutter/material.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository repository;
  UserEntity? _currentUser;
  List<UserEntity> _users = [];
  bool _isLoading = false;

  AuthProvider(this.repository);

  UserEntity? get currentUser => _currentUser;
  List<UserEntity> get users => _users;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _currentUser != null;

  Future<void> fetchUsers() async {
    _isLoading = true;
    notifyListeners();
    _users = await repository.getAllUsers();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> deleteUser(String id) async {
    await repository.deleteUser(id);
    await fetchUsers();
  }

  void setGuestUser(UserEntity user) {
    _currentUser = user;
    notifyListeners();
  }

  Future<String?> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final user = await repository.login(email, password);
      _currentUser = user;
      _isLoading = false;
      notifyListeners();
      return user != null ? null : 'Lỗi không xác định.';
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return _translateFirebaseError(e);
    }
  }

  Future<String?> register(String name, String email, String password, UserRole role) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final user = await repository.register(name, email, password, role);
      _currentUser = user;
      _isLoading = false;
      notifyListeners();
      return user != null ? null : 'Lỗi không xác định.';
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return _translateFirebaseError(e);
    }
  }

  String _translateFirebaseError(dynamic error) {
    if (error.toString().contains('user-not-found')) return 'Tài khoản không tồn tại.';
    if (error.toString().contains('wrong-password')) return 'Sai mật khẩu.';
    if (error.toString().contains('invalid-email')) return 'Email không hợp lệ.';
    if (error.toString().contains('email-already-in-use')) return 'Email này đã được sử dụng.';
    if (error.toString().contains('weak-password')) return 'Mật khẩu quá yếu.';
    if (error.toString().contains('invalid-credential')) return 'Thông tin đăng nhập không hợp lệ hoặc sai mật khẩu.';
    return "Lỗi xác thực: ${error.toString().split(']').last.trim()}";
  }

  Future<void> logout() async {
    await repository.logout();
    _currentUser = null;
    notifyListeners();
  }

  Future<void> toggleFavorite(String restaurantId) async {
    if (_currentUser == null) return;
    
    final List<String> currentFavorites = List.from(_currentUser!.favoriteIds);
    if (currentFavorites.contains(restaurantId)) {
      currentFavorites.remove(restaurantId);
    } else {
      currentFavorites.add(restaurantId);
    }
    
    // Update local user via reflection or replacing user entity. Since UserEntity doesn't have copyWith easily yet:
    _currentUser = UserEntity(
      id: _currentUser!.id,
      name: _currentUser!.name,
      email: _currentUser!.email,
      avatarUrl: _currentUser!.avatarUrl,
      role: _currentUser!.role,
      favoriteIds: currentFavorites,
    );
    notifyListeners();

    try {
      await repository.updateUserFavorites(_currentUser!.id, currentFavorites);
    } catch (e) {
      // Revert if failed
      print('Update favorites failed: $e');
    }
  }
}
