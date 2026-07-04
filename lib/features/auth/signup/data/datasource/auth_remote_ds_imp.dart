import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/user_model.dart';
import 'auth_remote_ds.dart';

@LazySingleton(as: AuthRemoteDataSource)
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final SupabaseClient client;
  AuthRemoteDataSourceImpl(this.client);

  @override
  Future<void> signUp({
    required String email,
    required String password,
    required String username,
  }) async {
    try {
      debugPrint('--> Initializing Supabase Sign Up for: $email');

      final response = await client.auth.signUp(
        email: email,
        password: password,
        data: {'username': username},
        emailRedirectTo: 'dream-catchers-duseca://verify-callback',
      );

      debugPrint('User ID: ${response.user?.id}');

      if (response.user == null) {
        throw const AuthException('Sign up failed — no user returned');
      }
    } on AuthException catch (e) {
      debugPrint('=== AUTH EXCEPTION ===');
      debugPrint('Message: ${e.message}');
      debugPrint('Status Code: ${e.statusCode}');
      debugPrint('Code: ${e.code}');
      debugPrint('======================');
      rethrow;
    } catch (e, stack) {
      debugPrint('=== UNEXPECTED ERROR ===');
      debugPrint('$e');
      debugPrint('$stack');
      debugPrint('========================');
      rethrow;
    }
  }

  @override
  Future<void> resendVerificationEmail({required String email}) async {
    debugPrint('--> Requesting Verification Resend for: $email');

    // This assigns a ResendResponse type
    final response = await client.auth.resend(
      type: OtpType.signup,
      email: email,
      emailRedirectTo: 'dream-catchers-duseca://verify-callback ',
    );

    // Fixed: Logging the direct properties available on ResendResponse instead of .user
    debugPrint('================ SUPABASE RESEND RESPONSE ================');
    debugPrint('Resend Response Status Code/Details: $response');
    debugPrint('==========================================================');
  }
  @override
  Future<UserModel> signIn({
    required String identifier, // Changed from email
    required String password,
  }) async {
    String targetEmail = identifier;

    // 1. Resolve username to email if identifier is not an email
    if (!identifier.contains('@')) {
      final userProfile = await client
          .from('profiles')
          .select('email')
          .eq('username', identifier)
          .single();

      targetEmail = userProfile['email'];
    }

    // 2. Proceed with standard authentication
    final response = await client.auth.signInWithPassword(
      email: targetEmail,
      password: password,
    );

    if (response.user == null || response.session == null) {
      throw const AuthException('Sign in failed — invalid credentials');
    }

    // 3. Fetch the full profile
    final profile = await client
        .from('profiles')
        .select()
        .eq('id', response.user!.id)
        .single();

    return UserModel.fromJson(profile);
  }

}