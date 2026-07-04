import 'dart:async';
import 'package:dream_catchers_duseca/features/splash/presentation/provider/splash_provider.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/theme/appcolors.dart';
import '../../../generated/assets.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  late final StreamSubscription<AuthState> _authSubscription;

  @override
  void initState() {
    super.initState();

    // 1. Listen for deep link authentication events globally.
    // If the user clicks a sign-up confirmation link, Supabase handles it asynchronously,
    // fires a SIGNED_IN event, and we immediately redirect them to complete their setup.
    _authSubscription = Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      if (data.event == AuthChangeEvent.signedIn) {
        if (mounted) {
          context.go('/setup-profile');
        }
      }
    });

    // 2. Delegate regular initialization and routing logic out-of-frame to the SplashProvider
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SplashProvider>().initializeApp(context);
    });
  }

  @override
  void dispose() {
    // Always cancel stream subscriptions to prevent memory leaks
    _authSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: Center(
          child: Image.asset(
            Assets.imagesLogo,
            width: 180,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}