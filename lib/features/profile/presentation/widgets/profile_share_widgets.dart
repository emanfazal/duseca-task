import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/theme/appcolors.dart';
import '../../../../../core/app_components/widgets/primary_button.dart';

/// Standard AppBar template used across the workflow profiles
class CommonProfileAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final VoidCallback? onBackPressed;

  const CommonProfileAppBar({super.key, required this.title, this.onBackPressed});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.textDark, size: 20),
        onPressed: onBackPressed ?? () => Navigator.pop(context),
      ),
      title: Text(
        title,
        style: TextStyle(color: AppColors.textDark, fontSize: 18.sp, fontWeight: FontWeight.bold),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

/// Generic text viewport layout matching Legal, Policies, and Community Guidelines documents
class LegalDocumentView extends StatelessWidget {
  final List<Widget> sections;

  const LegalDocumentView({super.key, required this.sections});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: sections,
          ),
        ),
      ),
    );
  }
}

/// A clean custom profile modal card displayed upon clicking a post item
class UserProfileModal extends StatelessWidget {
  final String name;
  final String avatarUrl;
  final String gender;
  final String age;
  final VoidCallback onMessagePressed;

  const UserProfileModal({
    super.key,
    required this.name,
    required this.avatarUrl,
    required this.gender,
    required this.age,
    required this.onMessagePressed,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
      insetPadding: EdgeInsets.symmetric(horizontal: 32.w),
      child: Stack(
        alignment: Alignment.topCenter,
        clipBehavior: Clip.none,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(24.w, 70.h, 24.w, 24.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name,
                  style: TextStyle(fontSize: 22.sp, fontWeight: FontWeight.bold, color: AppColors.textDark),
                ),
                SizedBox(height: 16.h),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "User Profile",
                    style: TextStyle(fontSize: 12.sp, color: Colors.black38, fontWeight: FontWeight.bold),
                  ),
                ),
                SizedBox(height: 8.h),
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.black12),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Column(
                    children: [
                      _buildInfoRow("Gender", gender),
                      const Divider(height: 1, color: Colors.black12),
                      _buildInfoRow("Age", age),
                    ],
                  ),
                ),
                SizedBox(height: 24.h),
                CustomButton(
                  text: "Message",
                  onPressed: onMessagePressed,
                ),
              ],
            ),
          ),
          Positioned(
            top: -50.h,
            child: Container(
              padding: EdgeInsets.all(4.r),
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircleAvatar(radius: 46.r, backgroundColor: AppColors.primaryBlue.withOpacity(0.1)),
                  CircleAvatar(radius: 40.r, backgroundImage: NetworkImage(avatarUrl)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String title, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: TextStyle(fontSize: 14.sp, color: AppColors.textDark)),
          Text(value, style: TextStyle(fontSize: 14.sp, color: Colors.black38)),
        ],
      ),
    );
  }
}