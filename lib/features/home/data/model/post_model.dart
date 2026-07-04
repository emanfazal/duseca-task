import '../../domain/entity/comment_entity.dart';
import '../../domain/entity/post_entity.dart';

import '../../domain/entity/post_entity.dart';

class PostModel extends Post {
  PostModel({
    required super.id,
    required super.textContent,
    super.mediaType,
    required super.mediaUrls,
    required super.communityId,
    required super.userId,
    required super.likeCount,
    required super.commentCount,
    required super.shareCount,
    required super.createdAt,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      id: json['id']?.toString() ?? '',
      textContent: json['text_content'] ?? '',
      mediaType: json['media_type'],
      // Ensure mediaUrls is parsed correctly from the database array
      mediaUrls: json['media_urls'] != null
          ? (json['media_urls'] as List<dynamic>).map((e) => e.toString()).toList()
          : [],
      communityId: json['community_id']?.toString() ?? '',
      userId: json['user_id'] ?? '',
      likeCount: json['like_count'] ?? 0,
      commentCount: json['comment_count'] ?? 0,
      shareCount: json['share_count'] ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  // THIS IS THE METHOD YOU ARE MISSING
  Post toEntity() {
    return Post(
      id: id,
      textContent: textContent,
      mediaType: mediaType,
      mediaUrls: mediaUrls,
      communityId: communityId,
      userId: userId,
      likeCount: likeCount,
      commentCount: commentCount,
      shareCount: shareCount,
      createdAt: createdAt,
    );
  }
}
class CommentModel extends CommentEntity {
  const CommentModel({
    required super.id,
    required super.postId,
    required super.userId,
    required super.text,
    required super.createdAt,
  });

  factory CommentModel.fromJson(Map<String, dynamic> json) {
    return CommentModel(
      id: json['id'] as String,
      postId: json['post_id'] as String,
      userId: json['user_id'] as String,
      text: json['text'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}