import 'package:injectable/injectable.dart';

import '../../domain/entity/community_entity.dart';
import '../../domain/repository/community_repository.dart';
import '../datasource/community_remote_ds.dart';
@LazySingleton(as: CommunityRepository)
class CommunityRepositoryImpl implements CommunityRepository {
  final CommunityRemoteDataSource remoteDataSource;

  CommunityRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<Community>> getCommunities() async {
    return await remoteDataSource.fetchCommunitiesFromDb();
  }
}