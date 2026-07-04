import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../../core/app_components/widgets/custom_field.dart';
import '../../../../../core/app_components/widgets/primary_button.dart';
import '../../../../../core/theme/appcolors.dart';
import '../provider/sign_in_provider.dart';
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController(); // Renamed from _emailController
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _onSignInPressed(SignInProvider provider) async {
    if (!_formKey.currentState!.validate()) return;

    // Pass identifier instead of email
    final success = await provider.signIn(
      identifier: _identifierController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) return;

    if (success) {
      context.go('/main-screen');
    } else if (provider.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage!),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Consumer<SignInProvider>(
            builder: (context, signInProvider, child) {
              return Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ... (keep back button and header text)
                    SizedBox(height: 32.h),
                    Text(
                      "Welcome back",
                      style: TextStyle(
                        fontSize: 26.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                        letterSpacing: -0.5,
                      ),
                    ),
                    SizedBox(height: 10.h),
                    Text(
                      "Sign in with your email or username.", // Updated text
                      style: TextStyle(fontSize: 15.sp, color: AppColors.textLight, height: 1.4),
                    ),

                    SizedBox(height: 32.h),

                    // Updated Identifier Field
                    CustomTextField(
                      controller: _identifierController,
                      hintText: "Enter email or username",
                      keyboardType: TextInputType.text, // Changed to text to allow username typing
                      validator: signInProvider.validateIdentifier, // Use the new generic validator
                    ),

                    SizedBox(height: 16.h),

                    CustomTextField(
                      controller: _passwordController,
                      hintText: "Enter password",
                      obscureText: true,
                      validator: signInProvider.validatePassword,
                    ),

                    // ... (rest of the screen)
                    SizedBox(height: 12.h),
                    // ... (Forgot Password)
                    const Spacer(),

                    signInProvider.isLoading
                        ? const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
                        : CustomButton(
                      text: "Sign In",
                      onPressed: () => _onSignInPressed(signInProvider),
                    ),
                    SizedBox(height: 24.h),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}