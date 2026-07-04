import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

@injectable
class SplashProvider extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Handles initialization logic and redirects based on authentication state
  Future<void> initializeApp(BuildContext context) async {
    // 1. Minimum delay to display the brand logo or animations smoothly
    await Future.delayed(const Duration(seconds: 3));

    if (!context.mounted) return;

    // 2. Fetch the current session
    final session = _supabase.auth.currentSession;

    if (session != null && session.user != null) {
      // 3. FIX: Check your database profile status or check explicit metadata.
      // If 'profile_setup_complete' is missing or false, we look at the raw user metadata.
      final userMetadata = session.user?.userMetadata;
      final isProfileSetupComplete = userMetadata?['profile_setup_complete'] == true;

      if (isProfileSetupComplete) {
        // User has completely signed up and filled out their profile details
        context.go('/main-screen');
      } else {
        // Fallback target: If they are logged in but never finished the setup screens
        context.go('/setup-profile');
      }
    } else {
      // Unauthenticated user -> Onboarding tutorial sequence
      context.go('/get-started');
    }
  }
}