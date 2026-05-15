import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  UserModel({
    required super.id,
    required super.name,
    required super.email,
    super.avatarUrl,
    super.role,
    List<String>? favoriteIds,
  }) : super(favoriteIds: favoriteIds ?? const []);

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      name: json['name'] ?? 'Người dùng',
      email: json['email'] ?? '',
      avatarUrl: json['avatarUrl'],
      role: json['role'] == 'admin' 
          ? UserRole.admin 
          : json['role'] == 'owner' 
              ? UserRole.owner 
              : UserRole.user,
      favoriteIds: json['favoriteIds'] != null ? List<String>.from(json['favoriteIds']) : <String>[],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'avatarUrl': avatarUrl,
      'role': role == UserRole.admin ? 'admin' : role == UserRole.owner ? 'owner' : 'user',
      'favoriteIds': favoriteIds,
    };
  }
}
