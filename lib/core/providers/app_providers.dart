import 'package:dream_catchers_duseca/features/auth/signup/presentation/provider/signup_provider.dart';
import 'package:dream_catchers_duseca/features/splash/presentation/provider/splash_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import '../../features/auth/sign_in/presentation/provider/sign_in_provider.dart';
import '../../features/auth/signup/presentation/provider/profile_setup_provider.dart';
import '../../features/home/presentation/provider/community_provider.dart';
import '../di/injection.dart';

class AppProviders {
  /// A centralized list of all global providers.
  /// As you add new features, simply add their providers here.
  static List<SingleChildWidget> get providers => [
    ChangeNotifierProvider(
      create: (_) => getIt<SplashProvider>(),
    ), ChangeNotifierProvider(
      create: (_) => getIt<SignUpProvider>(),
    ),ChangeNotifierProvider(
      create: (_) => getIt<SignInProvider>(),
    ),ChangeNotifierProvider(
      create: (_) => getIt<CommunityProvider>(),
    ),ChangeNotifierProvider(
      create: (_) => getIt<ProfileSetupProvider>(),
    ),
  ];

  /// A wrapper widget to cleanly inject providers at the root level.
  static Widget initialize({required Widget child}) {
    return MultiProvider(
      providers: providers,
      child: child,
    );
  }
}