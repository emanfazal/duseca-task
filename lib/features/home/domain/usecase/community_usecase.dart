import 'package:injectable/injectable.dart';

import '../entity/community_entity.dart';
import '../repository/community_repository.dart';
@injectable
class GetCommunitiesUseCase {
  final CommunityRepository repository;

  GetCommunitiesUseCase(this.repository);

  Future<List<Community>> call() async {
    return await repository.getCommunities();
  }
}