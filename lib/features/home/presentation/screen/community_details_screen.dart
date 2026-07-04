import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../../core/theme/appcolors.dart';
import '../../data/model/community_model.dart';
import '../provider/community_provider.dart';
import '../widgets/post_card.dart';

class CommunityDetailsScreen extends StatefulWidget {
  final CommunityModel community;

  const CommunityDetailsScreen({super.key, required this.community});

  @override
  State<CommunityDetailsScreen> createState() => _CommunityDetailsScreenState();
}

class _CommunityDetailsScreenState extends State<CommunityDetailsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CommunityProvider>().loadPosts(widget.community.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.textDark, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Text(
          widget.community.name,
          style: TextStyle(color: AppColors.textDark, fontSize: 18.sp, fontWeight: FontWeight.bold),
        ),
      ),
      body: Consumer<CommunityProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.posts.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          final displayCount = provider.posts.isEmpty ? 2 : provider.posts.length + 2;

          return ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            physics: const BouncingScrollPhysics(),
            itemCount: displayCount,
            itemBuilder: (context, index) {
              if (index == 0) return _buildInfoBanner();
              if (index == 1) return _buildWriteSomethingBox();

              if (provider.posts.isEmpty) {
                return Padding(
                  padding: EdgeInsets.only(top: 40.h),
                  child: const Center(child: Text("No posts found in this community.")),
                );
              }

              final post = provider.posts[index - 2];

              return PostCard(
                userName: post.userId,
                createdAt: post.createdAt,
                text: post.textContent,
                mediaUrls: post.mediaUrls,
                likes: post.likeCount,
                comments: post.commentCount,
                shares: post.shareCount,
                // FIXED: was hardcoded `null` — now reflects real state from
                // the provider, so the like icon actually shows filled/outline
                // correctly and toggling doesn't lose track of prior taps.
                isLiked: provider.isPostLiked(post.id),
                onLikeToggle: (isLiked) {
                  context.read<CommunityProvider>().likeOrUnlikePost(post.id, isLiked);
                },
                onShareTap: () {
                  context.read<CommunityProvider>().sharePost(post.id);
                },
                onCommentTap: () {
                  _showCommentBottomSheet(context, post.id, widget.community.id);
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildInfoBanner() {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F9FF),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: AppColors.primaryBlue, size: 20),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              "This community is for advice about ${widget.community.name}",
              style: TextStyle(color: AppColors.primaryBlue, fontSize: 13.sp, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWriteSomethingBox() {
    return GestureDetector(
      onTap: () => context.push('/create-post', extra: widget.community),
      child: Container(
        margin: EdgeInsets.only(bottom: 16.h),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: AppColors.white,
          border: Border.all(color: Colors.black12, width: 0.8),
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Row(
          children: [
            const Icon(Icons.add_box, color: AppColors.primaryBlue, size: 24),
            SizedBox(width: 12.w),
            Text(
              "Write something...",
              style: TextStyle(color: AppColors.textLight, fontSize: 15.sp),
            ),
          ],
        ),
      ),
    );
  }

  void _showCommentBottomSheet(BuildContext context, String postId, String communityId) {
    final commentController = TextEditingController();
    final provider = context.read<CommunityProvider>();

    provider.loadComments(postId);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) {
        return Padding(
          // Pushes the whole sheet up above the keyboard, not just the input row —
          // avoids the input field getting hidden behind the keyboard on smaller screens.
          padding: EdgeInsets.only(bottom: MediaQuery.of(sheetContext).viewInsets.bottom),
          child: SizedBox(
            height: 0.75.sh,
            child: Column(
              children: [
                Container(
                  width: 40.w,
                  height: 4.h,
                  margin: EdgeInsets.symmetric(vertical: 12.h),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
                Text("Comments", style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                const Divider(),

                // ---------- Comment list ----------
                Expanded(
                  child: Consumer<CommunityProvider>(
                    builder: (context, provider, _) {
                      final comments = provider.comments[postId] ?? [];

                      if (provider.isLoadingComments && comments.isEmpty) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (comments.isEmpty) {
                        return Center(
                          child: Text(
                            "No comments yet — be the first to say something.",
                            style: TextStyle(fontSize: 14.sp, color: AppColors.textLight),
                          ),
                        );
                      }

                      return NotificationListener<ScrollNotification>(
                        onNotification: (scrollInfo) {
                          // Fires "load more" when the user scrolls near the
                          // bottom of the comment list — cursor pagination,
                          // not a full re-fetch each time.
                          if (scrollInfo.metrics.pixels >=
                              scrollInfo.metrics.maxScrollExtent - 100) {
                            provider.loadMoreComments(postId);
                          }
                          return false;
                        },
                        child: ListView.builder(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          itemCount: comments.length,
                          itemBuilder: (context, index) {
                            final comment = comments[index];
                            // FIXED: comment is a CommentEntity, not a Map —
                            // comment['text'] was the actual compile error.
                            return ListTile(
                              leading: const CircleAvatar(child: Icon(Icons.person, size: 16)),
                              title: Text(comment.text, style: TextStyle(fontSize: 14.sp)),
                              subtitle: Text(
                                _formatTimeAgo(comment.createdAt),
                                style: TextStyle(fontSize: 11.sp, color: AppColors.textLight),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),

                // ---------- Input field — this is what lets the user POST a comment ----------
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
                  child: Consumer<CommunityProvider>(
                    builder: (context, provider, _) {
                      return Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: commentController,
                              enabled: !provider.isPostingComment,
                              decoration: InputDecoration(
                                hintText: "Add a comment...",
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(20.r),
                                ),
                                contentPadding:
                                EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                              ),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          provider.isPostingComment
                              ? SizedBox(
                            width: 24.w,
                            height: 24.h,
                            child: const CircularProgressIndicator(strokeWidth: 2),
                          )
                              : IconButton(
                            icon: const Icon(Icons.send, color: AppColors.primaryBlue),
                            onPressed: () {
                              final text = commentController.text.trim();
                              if (text.isEmpty) return;
                              provider.submitComment(postId, text, communityId);
                              commentController.clear();
                            },
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _formatTimeAgo(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}