import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/theme/appcolors.dart';

class ContentItemCard extends StatelessWidget {
  final String authorName;
  final String avatarUrl;
  final String timestamp;
  final String contentBody;
  final int likes;
  final int dislikes;
  final int engagementCount;
  final bool isComment;
  final Function(String choice) onMenuSelected;
  final VoidCallback onAvatarTap;

  const ContentItemCard({
    super.key,
    required this.authorName,
    required this.avatarUrl,
    required this.timestamp,
    required this.contentBody,
    required this.likes,
    required this.dislikes,
    required this.engagementCount,
    required this.onMenuSelected,
    required this.onAvatarTap,
    this.isComment = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.01), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: onAvatarTap,
                child: CircleAvatar(radius: 18.r, backgroundImage: NetworkImage(avatarUrl)),
              ),
              SizedBox(width: 12.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(authorName, style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                      SizedBox(width: 6.w),
                      CircleAvatar(radius: 2.r, backgroundColor: Colors.black26),
                      SizedBox(width: 6.w),
                      Text(timestamp, style: TextStyle(fontSize: 12.sp, color: Colors.black26)),
                    ],
                  ),
                ],
              ),
              const Spacer(),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_horiz, color: AppColors.textDark),
                onSelected: onMenuSelected,
                itemBuilder: (context) => isComment
                    ? [
                  const PopupMenuItem(value: 'edit', child: Text('Edit Comment')),
                  const PopupMenuItem(value: 'delete', child: Text('Delete Comment')),
                ]
                    : [
                  const PopupMenuItem(value: 'edit', child: Text('Edit Post')),
                  const PopupMenuItem(value: 'share', child: Text('Share Post')),
                  const PopupMenuItem(value: 'delete', child: Text('Delete Post')),
                ],
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            contentBody,
            style: TextStyle(fontSize: 14.sp, color: AppColors.textDark, height: 1.4),
          ),
          SizedBox(height: 16.h),
          Row(
            children: [
              _buildMetric(Icons.thumb_up_outlined, likes),
              SizedBox(width: 24.w),
              _buildMetric(Icons.thumb_down_outlined, dislikes),
              SizedBox(width: 24.w),
              _buildMetric(isComment ? Icons.mode_comment_outlined : Icons.chat_bubble_outline, engagementCount),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildMetric(IconData icon, int count) {
    return Row(
      children: [
        Icon(icon, size: 18.r, color: Colors.black38),
        SizedBox(width: 6.w),
        Text(count.toString(), style: TextStyle(fontSize: 13.sp, color: Colors.black38)),
      ],
    );
  }
}