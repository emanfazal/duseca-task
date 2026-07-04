// ---------- domain/repository/comment_repository.dart ----------
import '../../domain/entity/comment_entity.dart';

abstract class CommentRepository {
  /// Fetches comments for a post — cursor-paginated per Requirement C.2
  /// ("ensure fetching comments efficiently"), newest first.
  Future<List<CommentEntity>> getComments({
    required String postId,
    DateTime? beforeTimestamp, // cursor for pagination — null means "first page"
    int limit = 20,
  });

  Future<void> addComment({
    required String postId,
    required String text,
  });
}
