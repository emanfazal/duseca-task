import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/theme/appcolors.dart';

class CommunityCard extends StatelessWidget {
  final String title;
  final String imagePath;
  final VoidCallback onTap;

  const CommunityCard({super.key, required this.title, required this.imagePath, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final String fullyQualifiedUrl = imagePath.startsWith('http')
        ? imagePath
        : Supabase.instance.client.storage.from('communities').getPublicUrl(imagePath);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)],
        ),
        child: Column(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                child: Image.network(fullyQualifiedUrl, fit: BoxFit.cover, width: double.infinity),
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(vertical: 12.h),
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5), // Light background for text area
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(12.r)),
              ),
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14.sp, color: AppColors.textDark),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ContainerPlaceholder extends StatelessWidget {
  const ContainerPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey.shade200,
      child: const Icon(Icons.image, color: Colors.grey),
    );
  }
}