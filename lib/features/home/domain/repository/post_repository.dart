import 'dart:io';
import '../entity/post_entity.dart';

abstract class PostRepository {
  Future<List<Post>> getPostsByCommunity(String communityId);
  Future<void> createPost({
    required String textContent,
    required String communityId,
    File? imageFile,
  });
  Future<void> toggleLike({required String postId, required bool isLiked});
  Future<void> addComment({required String postId, required String commentText});
  Future<void> incrementShareCount({required String postId});
}