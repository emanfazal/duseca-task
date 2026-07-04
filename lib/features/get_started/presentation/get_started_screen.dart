import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/appcolors.dart';
import '../../../generated/assets.dart';

class GetStartedScreen extends StatelessWidget {
  const GetStartedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          // Curved Top Banner
          Stack(
            children: [
              Container(
                height: size.height * 0.55,
                decoration: const BoxDecoration(
                  gradient: AppColors.backgroundGradient,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.elliptical(200, 40),
                    bottomRight: Radius.elliptical(200, 40),
                  ),
                ),
                child: Center(
                  child: Image.asset(
                    Assets.imagesLogo,
                    width: 180,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ],
          ),

          // Bottom Actions area
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  const Text(
                    'Anytime, Anywhere, Anyone',
                    style: TextStyle(
                      color: AppColors.textDark,
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  // Sign up Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        // Navigates seamlessly to the sign up flow path
                        context.push('/signup');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Sign up',
                        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),

                  // Already Joined? Sign In
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text("Already joined? ", style: TextStyle(color: AppColors.textDark)),
                      GestureDetector(
                        onTap: () {
                          // Navigates seamlessly to the sign in screen path
                          context.push('/signin');
                        },
                        child: const Text(
                          "Sign in",
                          style: TextStyle(color: AppColors.primaryBlue, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),

                  // Terms and conditions disclaimer text
                  const Text(
                    'Tapping "Sign up" or "Sign in" means you understand and accept Ask Asap\'s Privacy Policy and Terms of Service.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textLight,
                      fontSize: 11,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}