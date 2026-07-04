import 'dart:io';
import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entity/comment_entity.dart';
import '../../domain/entity/community_entity.dart';
import '../../domain/entity/post_entity.dart';
import '../../domain/usecase/community_usecase.dart';
import '../../domain/usecase/get_comments_usecase.dart';
import '../../domain/usecase/post_usecases.dart';
import '../../domain/usecase/trending_post_usecase.dart';

@injectable
class CommunityProvider extends ChangeNotifier {
  final GetCommunitiesUseCase getCommunitiesUseCase;
  final GetPostsByCommunityUseCase getPostsByCommunityUseCase;
  final CreatePostUseCase createPostUseCase;
  final GetTrendingPostsUseCase getTrendingPostsUseCase;
  final ToggleLikeUseCase toggleLikeUseCase;
  final AddCommentUseCase addCommentUseCase;
  final IncrementShareUseCase incrementShareUseCase;
  final GetCommentsUseCase getCommentsUseCase;

  CommunityProvider({
    required this.getCommunitiesUseCase,
    required this.getPostsByCommunityUseCase,
    required this.createPostUseCase,
    required this.toggleLikeUseCase,
    required this.addCommentUseCase,
    required this.incrementShareUseCase,
    required this.getTrendingPostsUseCase,
    required this.getCommentsUseCase,
  });

  // ---------- Communities ----------
  List<Community> _communities = [];
  List<Community> get communities => _communities;

  // ---------- Posts ----------
  List<Post> _trendingPosts = [];
  List<Post> get trendingPosts => _trendingPosts;

  List<Post> _posts = [];
  List<Post> get posts => _posts;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  // ---------- Likes ----------
  // Tracks which posts the current user has liked, purely client-side
  // state for instant UI feedback — the source of truth is still the
  // `likes` table server-side, this is just what the UI reflects locally.
  final Set<String> _likedPostIds = {};
  bool isPostLiked(String postId) => _likedPostIds.contains(postId);

  // ---------- Comments ----------
  // Keyed by postId, since a single screen session can view comments
  // for multiple posts (bottom sheet opened/closed per post).
  final Map<String, List<CommentEntity>> _comments = {};
  Map<String, List<CommentEntity>> get comments => _comments;

  bool _isLoadingComments = false;
  bool get isLoadingComments => _isLoadingComments;

  bool _isPostingComment = false;
  bool get isPostingComment => _isPostingComment;

  // ============================================================
  // Communities
  // ============================================================

  Future<void> loadCommunities() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _communities = await getCommunitiesUseCase();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ============================================================
  // Posts
  // ============================================================

  Future<void> loadPosts(String communityId) async {
    _isLoading = true;
    _errorMessage = null;
    _posts = [];
    notifyListeners();
    try {
      _posts = await getPostsByCommunityUseCase(communityId);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addNewPost({
    required String textContent,
    required String communityId,
    File? imageFile,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await createPostUseCase(
        textContent: textContent,
        communityId: communityId,
        imageFile: imageFile,
      );
      await loadPosts(communityId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
    }
  }

  Future<void> loadTrendingPosts() async {
    _isLoading = true;
    notifyListeners();
    try {
      _trendingPosts = await getTrendingPostsUseCase();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ============================================================
  // Likes
  // ============================================================

  Future<void> likeOrUnlikePost(String postId, bool isLiked) async {
    // Optimistic update — flip local state immediately so the like icon
    // responds instantly, rather than waiting on the network round trip.
    if (isLiked) {
      _likedPostIds.add(postId);
    } else {
      _likedPostIds.remove(postId);
    }
    notifyListeners();

    try {
      await toggleLikeUseCase(postId: postId, isLiked: isLiked);
    } catch (e) {
      // Revert on failure — don't leave the UI showing a like that
      // didn't actually persist to the backend.
      if (isLiked) {
        _likedPostIds.remove(postId);
      } else {
        _likedPostIds.add(postId);
      }
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // ============================================================
  // Shares
  // ============================================================

  Future<void> sharePost(String postId) async {
    try {
      await incrementShareUseCase(postId);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // ============================================================
  // Comments
  // ============================================================

  /// Called when the comment bottom sheet opens for a post.
  Future<void> loadComments(String postId, {bool refresh = false}) async {
    // Avoid a redundant fetch if this post's comments are already cached
    // and it's not an explicit refresh (e.g. right after posting a new one).
    if (!refresh && _comments.containsKey(postId)) return;

    _isLoadingComments = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await getCommentsUseCase(postId: postId);
      _comments[postId] = result;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoadingComments = false;
      notifyListeners();
    }
  }

  /// Cursor-paginated "load more" — called when the user scrolls near
  /// the bottom of the comment list, per Requirement C.2 (efficient fetch).
  Future<void> loadMoreComments(String postId) async {
    final existing = _comments[postId] ?? [];
    if (existing.isEmpty) return; // nothing to paginate from yet

    try {
      final olderComments = await getCommentsUseCase(
        postId: postId,
        beforeTimestamp: existing.last.createdAt,
      );
      _comments[postId] = [...existing, ...olderComments];
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> submitComment(String postId, String commentText, String communityId) async {
    _isPostingComment = true;
    notifyListeners();

    try {
      await addCommentUseCase(postId: postId, commentText: commentText);
      // Refresh both the comment list AND the post counters — the
      // on_comment_insert trigger updates comment_count in the DB, but
      // the in-memory _posts/_comments lists need a fresh fetch to reflect it.
      await loadComments(postId, refresh: true);
      await loadPosts(communityId);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isPostingComment = false;
      notifyListeners();
    }
  }
}