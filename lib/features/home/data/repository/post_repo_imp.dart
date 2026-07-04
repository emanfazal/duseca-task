import 'dart:io';
import 'package:injectable/injectable.dart';
import '../../domain/entity/post_entity.dart';
import '../../domain/repository/post_repository.dart';
import '../datasource/post_remote_ds.dart';

@LazySingleton(as: PostRepository)
class PostRepositoryImpl implements PostRepository {
  final PostRemoteDataSource remoteDataSource;
  PostRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<Post>> getPostsByCommunity(String communityId) =>
      remoteDataSource.fetchPostsFromDb(communityId);

  @override
  Future<void> createPost({
    required String textContent,
    required String communityId,
    File? imageFile,
  }) {
    return remoteDataSource.insertPostIntoDb(
      textContent: textContent,
      communityId: communityId,
      imageFile: imageFile,
    );
  }

  @override
  Future<void> toggleLike({required String postId, required bool isLiked}) async {
    if (isLiked) {
      await remoteDataSource.insertLike(postId);
    } else {
      await remoteDataSource.deleteLike(postId);
    }
  }

  @override
  Future<void> addComment({required String postId, required String commentText}) =>
      remoteDataSource.insertComment(postId, commentText);

  @override
  Future<void> incrementShareCount({required String postId}) =>
      remoteDataSource.insertShare(postId);
}