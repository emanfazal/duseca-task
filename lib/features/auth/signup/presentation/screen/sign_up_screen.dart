import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../../core/app_components/widgets/custom_field.dart';
import '../../../../../core/app_components/widgets/primary_button.dart';
import '../../../../../core/theme/appcolors.dart';
import '../provider/signup_provider.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _onContinuePressed(SignUpProvider provider) async {
    if (_formKey.currentState!.validate()) {
      final success = await provider.registerUser(
        username: _usernameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (success && mounted) {
        context.push('/verify-email');
      } else if (provider.errorMessage != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(provider.errorMessage!)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Consumer<SignUpProvider>(
            builder: (context, signUpProvider, child) {
              return Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 16.h),

                    // Custom Back Button Layout Box
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Container(
                        width: 44.w,
                        height: 44.h,
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(color: Colors.black12, width: 1),
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios_new,
                          color: AppColors.textDark,
                          size: 16,
                        ),
                      ),
                    ),

                    SizedBox(height: 32.h),
                    Text(
                      "What's your login info?",
                      style: TextStyle(
                        fontSize: 26.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                        letterSpacing: -0.5,
                      ),
                    ),
                    SizedBox(height: 10.h),
                    Text(
                      "Sign up with your email and password in case you lose access to your account.",
                      style: TextStyle(
                        fontSize: 15.sp,
                        color: AppColors.textLight,
                        height: 1.4,
                      ),
                    ),

                    SizedBox(height: 32.h),

                    // Inputs pointing to Provider business logic validations
                    CustomTextField(
                      controller: _usernameController,
                      hintText: "Choose a username",
                      validator: signUpProvider.validateUsername,
                    ),

                    SizedBox(height: 16.h),

                    CustomTextField(
                      controller: _emailController,
                      hintText: "Enter email address",
                      keyboardType: TextInputType.emailAddress,
                      validator: signUpProvider.validateEmail,
                    ),

                    SizedBox(height: 16.h),

                    CustomTextField(
                      controller: _passwordController,
                      hintText: "Create password",
                      obscureText: true,
                      validator: signUpProvider.validatePassword,
                    ),

                    const Spacer(),

                    // Reusable Custom Blueprint Button handling async states
                    signUpProvider.isLoading
                        ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primaryBlue,
                      ),
                    )
                        : CustomButton(
                      text: "Continue",
                      onPressed: () => _onContinuePressed(signUpProvider),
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