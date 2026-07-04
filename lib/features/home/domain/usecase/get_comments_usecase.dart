import 'package:injectable/injectable.dart';
import '../../data/repository/comment_repo.dart';
import '../entity/comment_entity.dart';

@injectable
class GetCommentsUseCase {
final CommentRepository repository;
GetCommentsUseCase(this.repository);

Future<List<CommentEntity>> call({
required String postId,
DateTime? beforeTimestamp,
int limit = 20,
}) {
return repository.getComments(
postId: postId,
beforeTimestamp: beforeTimestamp,
limit: limit,
);
}
}