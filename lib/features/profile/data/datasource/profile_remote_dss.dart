import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../model/profile_model.dart';

abstract class ProfileRemoteDataSource {
  Future<ProfileModel?> fetchProfile(String userId);
  Future<void> updateProfile(ProfileModel profile);
}
@LazySingleton(as: ProfileRemoteDataSource)
class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final SupabaseClient _supabase = Supabase.instance.client;

  @override
  Future<ProfileModel?> fetchProfile(String userId) async {
    try {
      final data = await _supabase
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();

      return data != null ? ProfileModel.fromJson(data) : null;
    } catch (e) {
      throw Exception('Failed to fetch profile structural data: $e');
    }
  }

  @override
  Future<void> updateProfile(ProfileModel profile) async {
    try {
      await _supabase
          .from('profiles')
          .update(profile.toJson())
          .eq('id', profile.id);
    } catch (e) {
      throw Exception('Database update constraint failure: $e');
    }
  }
}