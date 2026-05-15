enum UserRole { user, owner, admin }

class UserEntity {
  final String id;
  final String name;
  final String email;
  final String? avatarUrl;
  final UserRole role;
  final List<String> favoriteIds;

  UserEntity({
    required this.id,
    required this.name,
    required this.email,
    this.avatarUrl,
    this.role = UserRole.user,
    this.favoriteIds = const [],
  });
}
