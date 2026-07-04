import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/sign_in/presentation/screen/sign_in_screen.dart';
import '../../features/auth/signup/presentation/screen/email_verification_screen.dart';
import '../../features/auth/signup/presentation/screen/sign_up_screen.dart';
import '../../features/auth/signup/presentation/screen/setup_profile_screen.dart';
import '../../features/get_started/presentation/get_started_screen.dart';
import '../../features/home/data/model/community_model.dart';
import '../../features/home/presentation/screen/community_details_screen.dart';
import '../../features/home/presentation/screen/post_screen.dart';
import '../../features/profile/presentation/screen/my_comments_screen.dart';
import '../../features/profile/presentation/screen/my_post_screen.dart';
import '../../features/profile/presentation/screen/personal_information_screen.dart';
import '../../features/splash/presentation/splash_screen.dart';
import '../../features/main_screen/presentation/main_nav_screen.dart';


class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: '/get-started',
        builder: (context, state) => const GetStartedScreen(),
      ),
      GoRoute(
        path: '/signin',
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        path: '/verify-email',
        builder: (context, state) => const EmailVerificationScreen(),
      ),
      GoRoute(
        path: '/setup-profile',
        builder: (context, state) => const SetupProfileScreen(),
      ),
      GoRoute(
        path: '/main-screen',
        builder: (context, state) => const MainNavScreen(),
      ),
      GoRoute(
        path: '/community-details',
        builder: (context, state) {
          // Cast the dynamic extra parameter back to your data model type safely
          final community = state.extra as CommunityModel;
          return CommunityDetailsScreen(community: community);
        },
      ),
      GoRoute(
        path: '/create-post',
        builder: (context, state) {
          // 1. Extract the community object passed via context.push('/create-post', extra: widget.community)
          final community = state.extra as CommunityModel;

          // 2. Supply it cleanly into your updated screen constructor
          return CreatePostScreen(community: community);
        },
      ), GoRoute(
        path: '/personal-info-screen',
        builder: (context, state) {
          // 1. Extract the community object passed via context.push('/create-post', extra: widget.community)


          // 2. Supply it cleanly into your updated screen constructor
          return  PersonalInformationScreen();
        },
      ), GoRoute(
        path: '/my-posts',
        builder: (context, state) {
          // 1. Extract the community object passed via context.push('/create-post', extra: widget.community)


          // 2. Supply it cleanly into your updated screen constructor
          return  MyPostsScreen();
        },
      ),GoRoute(
        path: '/my-comments',
        builder: (context, state) {
          // 1. Extract the community object passed via context.push('/create-post', extra: widget.community)


          // 2. Supply it cleanly into your updated screen constructor
          return  MyCommentsScreen();
        },
      ),
    ],
  );
}