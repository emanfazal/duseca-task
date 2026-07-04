import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../widgets/content_item_card.dart';
import '../widgets/profile_share_widgets.dart';

class MyPostsScreen extends StatefulWidget {
  const MyPostsScreen({super.key});

  @override
  State<MyPostsScreen> createState() => _MyPostsScreenState();
}

class _MyPostsScreenState extends State<MyPostsScreen> {
  final SupabaseClient _client = Supabase.instance.client;

  List<Map<String, dynamic>> _posts = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchMyPosts();
  }

  Future<void> _fetchMyPosts() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) {
        throw Exception('Not signed in');
      }

      // Direct Supabase call — no repository/usecase layer, per current request.
      // Joins the profiles table so we get the author's username/email
      // alongside each post without a second round trip.
      final response = await _client
          .from('posts')
          .select('*, profiles(username, email)')
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      if (!mounted) return;
      setState(() {
        _posts = List<Map<String, dynamic>>.from(response);
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  void _showUserModal(BuildContext context, String name, String? avatarUrl) {
    showDialog(
      context: context,
      builder: (context) => UserProfileModal(
        name: name,
        avatarUrl: avatarUrl ?? "https://images.unsplash.com/photo-1544005313-94ddf0286df2",
        gender: "N/A",
        age: "N/A",
        onMessagePressed: () => Navigator.pop(context),
      ),
    );
  }

  String _formatTimeAgo(String? createdAt) {
    if (createdAt == null) return '';
    final dateTime = DateTime.parse(createdAt);
    final diff = DateTime.now().difference(dateTime);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    return '${diff.inDays}d';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: const CommonProfileAppBar(title: "My Posts"),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(24.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Failed to load posts: $_errorMessage', textAlign: TextAlign.center),
              SizedBox(height: 12.h),
              ElevatedButton(onPressed: _fetchMyPosts, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }

    if (_posts.isEmpty) {
      return Center(
        child: Text(
          "You haven't posted anything yet.",
          style: TextStyle(fontSize: 14.sp, color: Colors.black54),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchMyPosts,
      child: ListView.separated(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
        itemCount: _posts.length,
        separatorBuilder: (_, __) => SizedBox(height: 16.h),
        itemBuilder: (context, index) {
          final post = _posts[index];
          final profile = post['profiles'] as Map<String, dynamic>?;
          final authorName = profile?['username'] ?? 'You';

          return ContentItemCard(
            authorName: authorName,
            avatarUrl: "https://images.unsplash.com/photo-1544005313-94ddf0286df2",
            timestamp: _formatTimeAgo(post['created_at']),
            contentBody: post['text_content'] ?? '',
            likes: post['like_count'] ?? 0,
            dislikes: post['share_count'] ?? 0, // no dedicated dislike field in schema — mapping share_count here; swap if you add a real dislike column
            engagementCount: post['comment_count'] ?? 0,
            onMenuSelected: (value) {},
            onAvatarTap: () => _showUserModal(context, authorName, null),
          );
        },
      ),
    );
  }
}