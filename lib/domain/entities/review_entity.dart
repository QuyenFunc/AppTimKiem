import 'user_entity.dart';

class ReviewEntity {
  final String id;
  final UserEntity user;
  final double rating;
  final String comment;
  final DateTime createdAt;
  final String? imageUrl;

  const ReviewEntity({
    required this.id,
    required this.user,
    required this.rating,
    required this.comment,
    required this.createdAt,
    this.imageUrl,
  });
}
