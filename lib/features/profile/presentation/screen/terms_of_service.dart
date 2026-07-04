import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/theme/appcolors.dart';
import '../widgets/profile_share_widgets.dart';

class TermsOfServiceScreen extends StatelessWidget {
  const TermsOfServiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CommonProfileAppBar(title: "Terms of Service"),
      body: LegalDocumentView(
        sections: [
          _buildHeading("Introduction"),
          _buildParagraph("Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat."),
          _buildBulletItem("Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt."),
          _buildBulletItem("Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt."),
          SizedBox(height: 16.h),
          _buildHeading("Information we collect"),
          _buildParagraph("Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat."),
        ],
      ),
    );
  }
}

// Global text atomic styles layout structures
Widget _buildHeading(String text) {
  return Padding(
    padding: EdgeInsets.only(bottom: 12.h),
    child: Text(text, style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: AppColors.textDark)),
  );
}

Widget _buildParagraph(String text) {
  return Padding(
    padding: EdgeInsets.only(bottom: 12.h),
    child: Text(text, style: TextStyle(fontSize: 14.sp, color: Colors.black54, height: 1.5)),
  );
}

Widget _buildBulletItem(String text) {
  return Padding(
    padding: EdgeInsets.only(left: 8.w, bottom: 8.h),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(padding: EdgeInsets.only(top: 6.h), child: CircleAvatar(radius: 2.r, backgroundColor: Colors.black54)),
        SizedBox(width: 8.w),
        Expanded(child: Text(text, style: TextStyle(fontSize: 14.sp, color: Colors.black54, height: 1.4))),
      ],
    ),
  );
}