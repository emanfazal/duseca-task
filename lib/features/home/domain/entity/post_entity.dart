class Post {
  final String id;
  final String textContent;
  final String? mediaType;
  final List<String>? mediaUrls; // Make sure this exists in your entity
  final String communityId;
  final String userId;
  final int likeCount;
  final int commentCount;
  final int shareCount;
  final DateTime createdAt;

  Post({
    required this.id,
    required this.textContent,
    this.mediaType,
    this.mediaUrls, // Add this
    required this.communityId,
    required this.userId,
    required this.likeCount,
    required this.commentCount,
    required this.shareCount,
    required this.createdAt,
  });
}