// data/datasource/post_remote_ds.dart
import 'dart:io';
import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as path;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../model/post_model.dart';

abstract class PostRemoteDataSource {
  Future<List<PostModel>> fetchPostsFromDb(String communityId);
  Future<void> insertPostIntoDb({
    required String textContent,
    required String communityId,
    File? imageFile,
  });
  Future<void> insertLike(String postId);
  Future<void> deleteLike(String postId);
  Future<void> insertComment(String postId, String commentText);
  Future<void> insertShare(String postId);
}

@LazySingleton(as: PostRemoteDataSource)
class PostRemoteDataSourceImpl implements PostRemoteDataSource {
  final SupabaseClient client;
  PostRemoteDataSourceImpl(this.client);

  @override
  Future<List<PostModel>> fetchPostsFromDb(String communityId) async {
    // Joins profiles so username resolves correctly instead of
    // falling back to 'Unknown user' — same fix applied to trending.
    // Uses idx_posts_created_at for efficient, cursor-ready ordering
    // per Requirement B.3 ("a few posts at a time").
    final response = await client
        .from('posts')
        .select('*, profiles(username, email)')
        .eq('community_id', communityId)
        .order('created_at', ascending: false)
        .limit(10);

    return (response as List)
        .map<PostModel>((json) => PostModel.fromJson(json))
        .toList();
  }

  @override
  Future<void> insertPostIntoDb({
    required String textContent,
    required String communityId,
    File? imageFile,
  }) async {
    final userId = client.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('Must be signed in to post');
    }

    List<String>? mediaUrls;
    String? mediaType;

    if (imageFile != null) {
      final fileExt = path.extension(imageFile.path);
      final fileName = '${userId}_${DateTime.now().millisecondsSinceEpoch}$fileExt';
      final storagePath = 'posts/$fileName';

      // Uploads to the 'post-media' bucket set up in the backend guide
      await client.storage.from('post-media').upload(storagePath, imageFile);
      final publicUrl = client.storage.from('post-media').getPublicUrl(storagePath);

      mediaUrls = [publicUrl];
      mediaType = 'image'; // extend this if you also support video uploads
    }

    // The post_has_content CHECK constraint (text OR media, never neither)
    // is enforced at the database level — this insert will fail loudly
    // if both textContent and imageFile end up empty, which is correct.
    await client.from('posts').insert({
      'user_id': userId,
      'community_id': communityId,
      'text_content': textContent.trim().isEmpty ? null : textContent.trim(),
      'media_urls': mediaUrls,
      'media_type': mediaType,
    });
  }

  @override
  Future<void> insertLike(String postId) async {
    final userId = client.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('Must be signed in to like a post');
    }

    // The UNIQUE(post_id, user_id) constraint on `likes` means a duplicate
    // like attempt fails at the database level rather than silently
    // double-counting — this is intentional, not something to catch/hide.
    await client.from('likes').insert({
      'post_id': postId,
      'user_id': userId,
    });
    // like_count on the post updates automatically via on_like_insert trigger.
  }

  @override
  Future<void> deleteLike(String postId) async {
    final userId = client.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('Must be signed in to unlike a post');
    }

    await client
        .from('likes')
        .delete()
        .eq('post_id', postId)
        .eq('user_id', userId);
    // like_count decrements automatically via on_like_delete trigger.
  }

  @override
  Future<void> insertComment(String postId, String commentText) async {
    final userId = client.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('Must be signed in to comment');
    }

    await client.from('comments').insert({
      'post_id': postId,
      'user_id': userId,
      'text': commentText,
    });
    // comment_count updates automatically via on_comment_insert trigger.
  }

  @override
  Future<void> insertShare(String postId) async {
    final userId = client.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('Must be signed in to share a post');
    }

    // No UNIQUE constraint on shares (unlike likes) — re-sharing the
    // same post multiple times is allowed and each counts, per how
    // the schema was deliberately designed.
    await client.from('shares').insert({
      'post_id': postId,
      'user_id': userId,
    });
    // share_count updates automatically via on_share_insert trigger.
  }
}