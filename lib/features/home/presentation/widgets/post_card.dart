import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../../../core/theme/appcolors.dart';

class PostCard extends StatefulWidget {
  final String userName;
  final DateTime createdAt;
  final String text;
  final List<String>? mediaUrls;
  final int likes;
  final int comments;
  final int shares;
  final bool isLiked; // Added to sync with server state
  final Function(bool isLiked)? onLikeToggle;
  final VoidCallback? onCommentTap;
  final VoidCallback? onShareTap;

  const PostCard({
    super.key,
    required this.userName,
    required this.createdAt,
    required this.text,
    this.mediaUrls,
    required this.likes,
    required this.comments,
    required this.shares,
    required this.isLiked, // Required to show accurate state
    this.onLikeToggle,
    this.onCommentTap,
    this.onShareTap,
  });

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  // Use local state for immediate feedback
  late bool _isLiked;
  late int _likeCount;

  @override
  void initState() {
    super.initState();
    _isLiked = widget.isLiked;
    _likeCount = widget.likes;
  }

  @override
  void didUpdateWidget(covariant PostCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isLiked != widget.isLiked) _isLiked = widget.isLiked;
    if (oldWidget.likes != widget.likes) _likeCount = widget.likes;
  }

  void _handleLike() {
    setState(() {
      _isLiked = !_isLiked;
      _likeCount = _isLiked ? _likeCount + 1 : _likeCount - 1;
    });
    if (widget.onLikeToggle != null) widget.onLikeToggle!(_isLiked);
  }

  @override
  Widget build(BuildContext context) {
    final primaryImageUrl = (widget.mediaUrls?.isNotEmpty ?? false) ? widget.mediaUrls!.first : null;

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          if (widget.text.isNotEmpty) ...[
            SizedBox(height: 12.h),
            Text(widget.text, style: TextStyle(color: AppColors.textDark, fontSize: 14.sp, height: 1.4)),
          ],
          if (primaryImageUrl != null) ...[
            SizedBox(height: 14.h),
            _buildImage(primaryImageUrl),
          ],
          SizedBox(height: 16.h),
          _buildFooter(),
        ],
      ),
    );
  }

  Widget _buildHeader() => Row(
    children: [
      CircleAvatar(radius: 18.r, backgroundColor: AppColors.primaryBlue.withOpacity(0.1), child: Icon(Icons.person, size: 20, color: AppColors.primaryBlue)),
      SizedBox(width: 10.w),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.userName, style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold)),
            Text(timeago.format(widget.createdAt), style: TextStyle(color: AppColors.textLight, fontSize: 11.sp)),
          ],
        ),
      ),
    ],
  );

  Widget _buildImage(String url) => ClipRRect(
    borderRadius: BorderRadius.circular(12.r),
    child: Image.network(
      url,
      height: 200.h,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(height: 200.h, color: Colors.grey.shade100, child: const Icon(Icons.broken_image)),
    ),
  );

  Widget _buildFooter() => Row(
    children: [
      _actionButton(
        icon: _isLiked ? Icons.thumb_up : Icons.thumb_up_outlined,
        count: _likeCount,
        color: _isLiked ? AppColors.primaryBlue : AppColors.textLight,
        onTap: _handleLike,
      ),
      SizedBox(width: 24.w),
      _actionButton(
        icon: Icons.chat_bubble_outline,
        count: widget.comments,
        onTap: widget.onCommentTap ?? () {},
      ),
      const Spacer(),
      _actionButton(
        icon: Icons.share_outlined,
        count: widget.shares,
        onTap: widget.onShareTap ?? () {},
      ),
    ],
  );

  Widget _actionButton({required IconData icon, required int count, Color color = AppColors.textLight, required VoidCallback onTap}) => InkWell(
    onTap: onTap,
    child: Row(
      children: [
        Icon(icon, size: 18, color: color),
        SizedBox(width: 6.w),
        Text(count.toString(), style: TextStyle(color: AppColors.textLight, fontSize: 13.sp, fontWeight: FontWeight.w600)),
      ],
    ),
  );
}