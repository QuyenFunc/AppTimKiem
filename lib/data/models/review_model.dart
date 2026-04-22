import '../../domain/entities/review_entity.dart';
import 'user_model.dart';

class ReviewModel extends ReviewEntity {
  ReviewModel({
    required super.id,
    required super.user,
    required super.rating,
    required super.comment,
    required super.createdAt,
    super.imageUrl,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'],
      user: UserModel.fromJson(Map<String, dynamic>.from(json['user'] as Map)),
      rating: (json['rating'] as num).toDouble(),
      comment: json['comment'],
      createdAt: DateTime.parse(json['createdAt']),
      imageUrl: json['imageUrl'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user': (user as UserModel).toJson(),
      'rating': rating,
      'comment': comment,
      'createdAt': createdAt.toIso8601String(),
      'imageUrl': imageUrl,
    };
  }
}
