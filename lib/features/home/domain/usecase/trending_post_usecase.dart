// domain/usecase/get_trending_posts_usecase.dart
import 'package:injectable/injectable.dart';

import '../entity/post_entity.dart';
import '../repository/trending_post_repo.dart';

@injectable
class GetTrendingPostsUseCase {
  final TrendingRepository repository;
  GetTrendingPostsUseCase(this.repository);

  Future<List<Post>> call() => repository.getTrendingPosts();
}