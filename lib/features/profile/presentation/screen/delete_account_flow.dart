import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/theme/appcolors.dart';
import '../../../../../core/app_components/widgets/primary_button.dart';
import '../widgets/profile_share_widgets.dart';

class DeleteAccountFlowScreen extends StatefulWidget {
  const DeleteAccountFlowScreen({super.key});

  @override
  State<DeleteAccountFlowScreen> createState() => _DeleteAccountFlowScreenState();
}

class _DeleteAccountFlowScreenState extends State<DeleteAccountFlowScreen> {
  final PageController _flowController = PageController();
  int _ratingScore = 3; // Highlighted default rating pattern matched from center mockup

  @override
  void dispose() {
    _flowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const CommonProfileAppBar(title: "Delete Account"),
      body: PageView(
        controller: _flowController,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          _buildSadPromptView(),
          _buildExperienceRatingView(),
        ],
      ),
    );
  }

  // --- Step 1: Confirmation Request Banner View ---
  Widget _buildSadPromptView() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Spacer(),
          CircleAvatar(
            radius: 46.r,
            backgroundColor: AppColors.primaryBlue,
            child: Icon(Icons.delete_outline, color: Colors.white, size: 40.r),
          ),
          SizedBox(height: 32.h),
          Text(
            "We are sad to see you go...",
            style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: AppColors.textDark),
          ),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: Size(double.infinity, 48.h),
                    side: const BorderSide(color: Colors.black12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Stay", style: TextStyle(color: Colors.black38, fontWeight: FontWeight.bold)),
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: CustomButton(
                  text: "Delete account",
                  onPressed: () => _flowController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  // --- Step 2: Experience / Quality Feedback Assessment (Center Panel) ---
  Widget _buildExperienceRatingView() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
      child: Column(
        children: [
          SizedBox(height: 20.h),
          // Clean layered vector stars block
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.star, color: Colors.orangeAccent, size: 32.r),
              Transform.translate(offset: const Offset(0, -8), child: Icon(Icons.star, color: Colors.orangeAccent, size: 40.r)),
              Icon(Icons.star, color: Colors.orangeAccent, size: 32.r),
            ],
          ),
          SizedBox(height: 24.h),
          Text("How was your experience?", style: TextStyle(fontSize: 22.sp, fontWeight: FontWeight.bold, color: AppColors.textDark)),
          SizedBox(height: 8.h),
          Text("Please rate your experience so we can\nimprove further!", textAlign: TextAlign.center, style: TextStyle(fontSize: 14.sp, color: Colors.black38)),
          SizedBox(height: 24.h),
          // Interactive dynamic feedback rating array
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              return IconButton(
                icon: Icon(
                  Icons.star,
                  size: 36.r,
                  color: index < _ratingScore ? Colors.orangeAccent : Colors.black12,
                ),
                onPressed: () => setState(() => _ratingScore = index + 1),
              );
            }),
          ),
          SizedBox(height: 24.h),
          TextFormField(
            maxLines: 5,
            decoration: InputDecoration(
              hintText: "Let us know your valuable feedback...",
              hintStyle: TextStyle(color: Colors.black26, fontSize: 14.sp),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r), borderSide: const BorderSide(color: Colors.black12)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r), borderSide: const BorderSide(color: Colors.black12)),
            ),
          ),
          const Spacer(),
          CustomButton(
            text: "Continue",
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}