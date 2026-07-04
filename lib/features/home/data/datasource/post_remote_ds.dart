import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:io';
import '../../domain/entity/comment_entity.dart';
import '../model/post_model.dart';
import '../repository/comment_repo.dart';

abstract class PostRemoteDataSource {
  Future<List<PostModel>> fetchPostsFromDb(String communityId);
  Future<void> insertPostIntoDb({
    required String textContent,
    required String communityId,
    File? imageFile,
  });
  Future<void> insertLike(String postId);
  Future<void> deleteLike(String postId);
  Future<void> insertComment(String postId, String text);
  Future<void> insertShare(String postId);
}

@LazySingleton(as: PostRemoteDataSource)
class PostRemoteDataSourceImpl implements PostRemoteDataSource {
  final SupabaseClient _supabase = Supabase.instance.client;

  @override
  Future<List<PostModel>> fetchPostsFromDb(String communityId) async {
    // FIXED: added the profiles join — without it, username always
    // fell back to 'Unknown user' since profiles data never came
    // back in the response at all.
    final response = await _supabase
        .from('posts')
        .select('*, profiles(username, email)')
        .eq('community_id', communityId)
        .order('created_at', ascending: false)
        .limit(10); // added — matches the "fetch a few at a time" requirement

    // FIXED: explicit <PostModel> type argument on .map() — without this,
    // some inference paths resolve to List<dynamic>, which is what caused
    // "can't be returned... has a return type of Future<List<Post>>".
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
    final currentUserId = _supabase.auth.currentUser?.id;
    if (currentUserId == null) throw Exception("User is unauthenticated.");

    List<String> uploadedUrls = [];

    if (imageFile != null) {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}_post.jpg';
      final path = '$currentUserId/$fileName';

      await _supabase.storage.from('post-media').upload(path, imageFile);
      final publicUrl = _supabase.storage.from('post-media').getPublicUrl(path);
      uploadedUrls.add(publicUrl);
    }

    await _supabase.from('posts').insert({
      'text_content': textContent,
      'community_id': communityId,
      'user_id': currentUserId,
      'media_urls': uploadedUrls.isNotEmpty ? uploadedUrls : null,
      'media_type': uploadedUrls.isNotEmpty ? 'image' : null,
    });
  }

  @override
  Future<void> insertLike(String postId) async {
    final userId = _supabase.auth.currentUser?.id;
    // FIXED: was missing this guard — deleteLike() below has it,
    // insertLike() didn't. Without it, a null userId would silently
    // attempt an insert with 'user_id': null instead of failing clearly.
    if (userId == null) throw Exception("User is unauthenticated.");

    await _supabase.from('likes').insert({'post_id': postId, 'user_id': userId});
  }

  @override
  Future<void> deleteLike(String postId) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) throw Exception("User is unauthenticated.");

    await _supabase
        .from('likes')
        .delete()
        .eq('post_id', postId)
        .eq('user_id', userId);
  }

  @override
  Future<void> insertComment(String postId, String text) async {
    final userId = _supabase.auth.currentUser?.id;
    // FIXED: same missing guard as insertLike.
    if (userId == null) throw Exception("User is unauthenticated.");

    await _supabase.from('comments').insert({'post_id': postId, 'user_id': userId, 'text': text});
  }

  @override
  Future<void> insertShare(String postId) async {
    final userId = _supabase.auth.currentUser?.id;
    // FIXED: same missing guard as insertLike.
    if (userId == null) throw Exception("User is unauthenticated.");

    await _supabase.from('shares').insert({'post_id': postId, 'user_id': userId});
  }
}

@LazySingleton(as: CommentRepository)
class CommentRepositoryImpl implements CommentRepository {
  final SupabaseClient client;
  CommentRepositoryImpl(this.client);

  @override
  Future<List<CommentEntity>> getComments({
    required String postId,
    DateTime? beforeTimestamp,
    int limit = 20,
  }) async {
    var query = client
        .from('comments')
        .select()
        .eq('post_id', postId);

    if (beforeTimestamp != null) {
      query = query.lt('created_at', beforeTimestamp.toIso8601String());
    }

    final response = await query
        .order('created_at', ascending: false)
        .limit(limit);

    // FIXED: explicit <CommentEntity> type argument — same class of bug
    // as PostModel above. CommentModel extends CommentEntity, but without
    // forcing the type here, inference can land on List<dynamic>.
    return (response as List)
        .map<CommentEntity>((json) => CommentModel.fromJson(json))
        .toList();
  }

  @override
  Future<void> addComment({
    required String postId,
    required String text,
  }) async {
    final userId = client.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('Must be signed in to comment');
    }

    await client.from('comments').insert({
      'post_id': postId,
      'user_id': userId,
      'text': text,
    });
  }
}