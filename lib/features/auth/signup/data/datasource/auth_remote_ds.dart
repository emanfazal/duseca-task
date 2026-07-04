import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/user_model.dart';
abstract class AuthRemoteDataSource {
  Future<void> signUp({
    required String email,
    required String password,
    required String username,
  });

  Future<void> resendVerificationEmail({required String email});
  Future<UserModel> signIn({
    required String identifier,
    required String password,
  });
}
