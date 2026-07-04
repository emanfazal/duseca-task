// domain/entity/trending_post.dart
class TrendingPost {
  final String id;
  final String title;
  final String imageUrl;
  final int interactionScore; // Derived from likes + comments + shares

  TrendingPost({required this.id, required this.title, required this.imageUrl, required this.interactionScore});
}