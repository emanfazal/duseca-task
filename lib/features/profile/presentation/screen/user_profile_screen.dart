import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../../core/theme/appcolors.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  final _supabase = Supabase.instance.client;
  String _displayName = "Loading...";
  String _email = "";

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    final user = _supabase.auth.currentUser;
    if (user != null) {
      setState(() {
        _displayName = user.userMetadata?['username'] ?? "User";
        _email = user.email ?? "";
      });
    }
  }

  Future<void> _handleLogout() async {
    await _supabase.auth.signOut();
    if (mounted) {
      context.go('/signin');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.textDark, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Text(
          "User Profile",
          style: TextStyle(color: AppColors.textDark, fontSize: 18.sp, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeaderCard(),
              SizedBox(height: 24.h),
              _buildSectionHeader("Profile and Activity"),
              _buildMenuCard([
                _buildMenuItem(Icons.person_outline, "Personal Information", onTap: () {
                  // Option A: Just navigate
                  context.push('/personal-info-screen');

                  // Option B: If you need to pass an object (e.g., UserEntity)
                  // context.push('/personal-info-screen', extra: currentUser);
                }),
                _buildMenuItem(Icons.chat_bubble_outline, "My Posts", onTap: () {
                  context.push('/my-posts');
                }),
                _buildMenuItem(Icons.comment_outlined, "My Comments", onTap: () {
                  context.push('/my-comments');
                }),
              ]),
              SizedBox(height: 24.h),
              _buildSectionHeader("Support"),
              _buildMenuCard([
                _buildMenuItem(Icons.headset_mic_outlined, "Customer Service", onTap: () {}),
                _buildMenuItem(Icons.assignment_outlined, "FAQs", onTap: () {}),
              ]),
              SizedBox(height: 32.h),
              _buildLogoutButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Row(
        children: [
          CircleAvatar(radius: 22.r, backgroundColor: AppColors.primaryBlue, child: const Icon(Icons.person, color: Colors.white)),
          SizedBox(width: 16.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_displayName, style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: AppColors.textDark)),
              Text(_email, style: TextStyle(fontSize: 12.sp, color: AppColors.textLight)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutButton() {
    return InkWell(
      onTap: _handleLogout,
      borderRadius: BorderRadius.circular(8.r),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 8.h),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.logout, color: const Color(0xFFFF4D5E), size: 22.r),
            SizedBox(width: 12.w),
            Text("Logout", style: TextStyle(color: const Color(0xFFFF4D5E), fontSize: 16.sp, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: EdgeInsets.only(left: 4.w, bottom: 8.h),
      child: Text(title, style: TextStyle(color: Colors.black38, fontSize: 12.sp, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildMenuCard(List<Widget> items) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.01), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(children: items),
    );
  }

  Widget _buildMenuItem(IconData icon, String title, {required VoidCallback onTap}) {
    return ListTile(
      onTap: onTap,
      dense: true,
      leading: Icon(icon, color: AppColors.textDark, size: 22.r),
      title: Text(title, style: TextStyle(color: AppColors.textDark, fontSize: 15.sp, fontWeight: FontWeight.w500)),
    );
  }
}