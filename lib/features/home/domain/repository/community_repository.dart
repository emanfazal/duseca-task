import 'package:injectable/injectable.dart';

import '../entity/community_entity.dart';

abstract class CommunityRepository {
  Future<List<Community>> getCommunities();
}