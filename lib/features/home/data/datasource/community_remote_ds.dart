import 'package:flutter/foundation.dart'; // For debugPrint
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../model/community_model.dart';

abstract class CommunityRemoteDataSource {
  Future<List<CommunityModel>> fetchCommunitiesFromDb();
}

@LazySingleton(as: CommunityRemoteDataSource)
class CommunityRemoteDataSourceImpl implements CommunityRemoteDataSource {
  final SupabaseClient _supabase = Supabase.instance.client;

  @override
  Future<List<CommunityModel>> fetchCommunitiesFromDb() async {
    try {
      debugPrint('--> Fetching communities from Supabase...');

      final response = await _supabase
          .from('communities')
          .select('id, name, image_url')
          .order('created_at', ascending: true);

      // Print the exact data structure returned by the server
      debugPrint('=== SUPABASE RESPONSE DATA ===');
      debugPrint('$response');
      debugPrint('==============================');

      return (response as List)
          .map((json) => CommunityModel.fromJson(json))
          .toList();
    } on PostgrestException catch (e) {
      debugPrint('=== SUPABASE DATABASE ERROR ===');
      debugPrint('Message: ${e.message}');
      debugPrint('Details: ${e.details}');
      debugPrint('Hint: ${e.hint}');
      debugPrint('Code: ${e.code}');
      debugPrint('================================');
      rethrow;
    } catch (e, stack) {
      debugPrint('=== UNEXPECTED MAPPING ERROR ===');
      debugPrint('Error: $e');
      debugPrint('Stacktrace: $stack');
      debugPrint('================================');
      rethrow;
    }
  }
}