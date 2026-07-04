import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../widgets/content_item_card.dart';
import '../widgets/profile_share_widgets.dart';

class MyCommentsScreen extends StatefulWidget {
  const MyCommentsScreen({super.key});

  @override
  State<MyCommentsScreen> createState() => _MyCommentsScreenState();
}

class _MyCommentsScreenState extends State<MyCommentsScreen> {
  final SupabaseClient _client = Supabase.instance.client;

  List<Map<String, dynamic>> _comments = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchMyComments();
  }

  Future<void> _fetchMyComments() async {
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
      // Joins the parent post's text so each comment shows what it was
      // replying to, and profiles for the current user's own display info.
      final response = await _client
          .from('comments')
          .select('*, posts(text_content), profiles(username, email)')
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      if (!mounted) return;
      setState(() {
        _comments = List<Map<String, dynamic>>.from(response);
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
      appBar: const CommonProfileAppBar(title: "My Comments"),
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
              Text('Failed to load comments: $_errorMessage', textAlign: TextAlign.center),
              SizedBox(height: 12.h),
              ElevatedButton(onPressed: _fetchMyComments, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }

    if (_comments.isEmpty) {
      return Center(
        child: Text(
          "You haven't commented on anything yet.",
          style: TextStyle(fontSize: 14.sp, color: Colors.black54),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchMyComments,
      child: ListView.separated(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
        itemCount: _comments.length,
        separatorBuilder: (_, __) => SizedBox(height: 16.h),
        itemBuilder: (context, index) {
          final comment = _comments[index];
          final profile = comment['profiles'] as Map<String, dynamic>?;
          final parentPost = comment['posts'] as Map<String, dynamic>?;
          final authorName = profile?['username'] ?? 'You';

          return ContentItemCard(
            authorName: authorName,
            avatarUrl: "https://images.unsplash.com/photo-1544005313-94ddf0286df2",
            timestamp: _formatTimeAgo(comment['created_at']),
            // Shows the comment text itself, with the original post it
            // replied to as context underneath — comments don't have
            // their own like/share counts per the schema, so this
            // content body communicates both pieces in one card.
            contentBody: "${comment['text'] ?? ''}\n\nOn: \"${parentPost?['text_content'] ?? 'a post'}\"",
            likes: 0,
            dislikes: 0,
            engagementCount: 0,
            onMenuSelected: (value) {},
            onAvatarTap: () => _showUserModal(context, authorName, null),
          );
        },
      ),
    );
  }
}