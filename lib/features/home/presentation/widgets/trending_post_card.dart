import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/theme/appcolors.dart';
import '../../domain/entity/post_entity.dart';

class TrendingPostCard extends StatelessWidget {
  final Post post;

  const TrendingPostCard({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    // Safely extract the first image URL
    final String? imageUrl = (post.mediaUrls != null && post.mediaUrls!.isNotEmpty)
        ? post.mediaUrls!.first
        : null;

    return Container(
      width: 250.w,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: Stack(
          children: [
            // 1. Post Image or Placeholder
            Positioned.fill(
              child: imageUrl != null
                  ? Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _buildPlaceholder(),
              )
                  : _buildPlaceholder(),
            ),

            // 2. Gradient Overlay for Text Readability
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withOpacity(0.8),
                    Colors.black.withOpacity(0.2),
                    Colors.transparent,
                  ],
                ),
              ),
            ),

            // 3. Post Text Content
            Positioned(
              bottom: 12.h,
              left: 12.w,
              right: 12.w,
              child: Text(
                post.textContent,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  shadows: [
                    Shadow(color: Colors.black.withOpacity(0.5), blurRadius: 2)
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget to display if no image exists or fails to load
  Widget _buildPlaceholder() {
    return Container(
      color: AppColors.primaryBlue.withOpacity(0.1),
      child: Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          color: AppColors.primaryBlue.withOpacity(0.3),
          size: 40.sp,
        ),
      ),
    );
  }
}