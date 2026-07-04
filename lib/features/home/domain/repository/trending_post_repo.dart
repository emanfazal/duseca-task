// domain/repository/trending_repository.dart
import 'package:injectable/injectable.dart';

import '../../data/datasource/trending_remote_ds.dart';
import '../entity/post_entity.dart';

abstract class TrendingRepository {
  Future<List<Post>> getTrendingPosts();
}


@LazySingleton(as: TrendingRepository)
class TrendingRepositoryImpl implements TrendingRepository {
  final TrendingRemoteDataSource remoteDataSource;

  TrendingRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<Post>> getTrendingPosts() async {
    // 1. Fetch the models from the data source
    final postModels = await remoteDataSource.getTrendingPosts();

    // 2. Map PostModels to Post entities using your toEntity() method
    return postModels.map((model) => model.toEntity()).toList();
  }
}

