// data/datasource/trending_remote_dss.dart
import 'package:flutter/cupertino.dart';
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../model/post_model.dart';

abstract class TrendingRemoteDataSource {
  Future<List<PostModel>> getTrendingPosts();
}

@Injectable(as: TrendingRemoteDataSource)
class TrendingRemoteDataSourceImpl implements TrendingRemoteDataSource {
  final SupabaseClient client;
  TrendingRemoteDataSourceImpl(this.client);


  @override
  Future<List<PostModel>> getTrendingPosts() async {
    try {
      final response = await client
          .from('trending_posts')
          .select('*')
          .order('trending_score', ascending: false)
          .limit(10);

      // Log the raw data to console to see what comes back
      debugPrint("Raw trending data: $response");

      return (response as List).map((json) => PostModel.fromJson(json)).toList();
    } catch (e) {
      debugPrint("Error fetching trending posts: $e"); // CHECK THIS IN CONSOLE
      rethrow;
    }
  }
}