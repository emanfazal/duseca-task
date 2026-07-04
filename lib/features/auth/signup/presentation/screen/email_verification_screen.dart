import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../../core/app_components/widgets/primary_button.dart';
import '../../../../../core/theme/appcolors.dart';
import '../provider/signup_provider.dart';

class EmailVerificationScreen extends StatefulWidget {
  const EmailVerificationScreen({super.key});

  @override
  State<EmailVerificationScreen> createState() => _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  bool _hasNavigated = false;

  Future<void> _onResendPressed(SignUpProvider provider) async {
    final success = await provider.resendVerificationEmail();
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success ? 'Verification email resent' : (provider.errorMessage ?? 'Failed to resend')),
      ),
    );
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
              // The provider's onAuthStateChange listener flips isVerified
              // to true the instant the user taps the link in their email —
              // no code entry needed, this screen just reacts to that.
              if (signUpProvider.isVerified && !_hasNavigated) {
                _hasNavigated = true;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) context.push('/onboarding');
                });
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 16.h),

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

                  Icon(Icons.mark_email_unread_outlined, size: 64.sp, color: AppColors.primaryBlue),

                  SizedBox(height: 24.h),

                  Text(
                    "Check your email",
                    style: TextStyle(
                      fontSize: 26.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                      letterSpacing: -0.5,
                    ),
                  ),
                  SizedBox(height: 10.h),

                  RichText(
                    text: TextSpan(
                      style: TextStyle(fontSize: 15.sp, color: AppColors.textLight, height: 1.4),
                      children: [
                        const TextSpan(text: "We've sent a verification link to "),
                        TextSpan(
                          text: signUpProvider.registeredEmail.isNotEmpty
                              ? signUpProvider.registeredEmail
                              : "your email address",
                          style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textDark),
                        ),
                        const TextSpan(
                          text: ". Tap the link in that email to verify your account — this screen will "
                              "continue automatically once you do.",
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 32.h),

                  if (signUpProvider.isLoading)
                    const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
                  else
                    Row(
                      children: [
                        Text(
                          "Didn't get the email? ",
                          style: TextStyle(fontSize: 14.sp, color: AppColors.textLight),
                        ),
                        GestureDetector(
                          onTap: () => _onResendPressed(signUpProvider),
                          child: Text(
                            "Resend",
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: AppColors.primaryBlue,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),

                  const Spacer(),

                  // Waiting indicator — no button needed, navigation is automatic
                  Center(
                    child: Text(
                      "Waiting for verification...",
                      style: TextStyle(fontSize: 13.sp, color: AppColors.textLight),
                    ),
                  ),

                  SizedBox(height: 24.h),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}