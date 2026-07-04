import 'dart:io';
import 'package:injectable/injectable.dart';
import '../entity/post_entity.dart';
import '../repository/post_repository.dart';

@injectable
class GetPostsByCommunityUseCase {
  final PostRepository repository;
  GetPostsByCommunityUseCase(this.repository);

  Future<List<Post>> call(String communityId) => repository.getPostsByCommunity(communityId);
}

@injectable
class CreatePostUseCase {
  final PostRepository repository;
  CreatePostUseCase(this.repository);

  Future<void> call({
    required String textContent,
    required String communityId,
    File? imageFile,
  }) {
    return repository.createPost(
      textContent: textContent,
      communityId: communityId,
      imageFile: imageFile,
    );
  }
}


@injectable
class ToggleLikeUseCase {
  final PostRepository repository;
  ToggleLikeUseCase(this.repository);
  Future<void> call({required String postId, required bool isLiked}) => repository.toggleLike(postId: postId, isLiked: isLiked);
}

@injectable
class AddCommentUseCase {
  final PostRepository repository;
  AddCommentUseCase(this.repository);
  Future<void> call({required String postId, required String commentText}) => repository.addComment(postId: postId, commentText: commentText);
}

@injectable
class IncrementShareUseCase {
  final PostRepository repository;
  IncrementShareUseCase(this.repository);
  Future<void> call(String postId) => repository.incrementShareCount(postId: postId);
}