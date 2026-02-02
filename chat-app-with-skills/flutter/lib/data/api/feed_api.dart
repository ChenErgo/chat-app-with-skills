import 'package:dio/dio.dart';

class FeedApi {
  final Dio dio;
  FeedApi(this.dio);

  Future<Map<String, dynamic>> timeline({int limit = 20, int? cursor}) async {
    final res = await dio.get('/feed/timeline', queryParameters: {
      'limit': limit,
      if (cursor != null) 'cursor': cursor,
    });
    return res.data['data'] as Map<String, dynamic>;
  }

  Future<int> createPost(String content, {List<int>? mediaIds, int visibility = 0}) async {
    final res = await dio.post('/feed/posts', data: {
      'content': content,
      'media_ids': mediaIds ?? [],
      'visibility': visibility,
    });
    return res.data['data'] as int;
  }

  Future<void> like(int postId) async {
    await dio.post('/feed/posts/$postId/likes');
  }

  Future<void> unlike(int postId) async {
    await dio.delete('/feed/posts/$postId/likes');
  }

  Future<void> comment(int postId, String content, {int? replyTo}) async {
    await dio.post('/feed/posts/$postId/comments', data: {
      'content': content,
      if (replyTo != null) 'reply_to_comment_id': replyTo,
    });
  }

  Future<List<dynamic>> listComments(int postId) async {
    final res = await dio.get('/feed/posts/$postId/comments');
    return res.data['data'] as List<dynamic>;
  }

  Future<List<dynamic>> listLikes(int postId) async {
    final res = await dio.get('/feed/posts/$postId/likes');
    return res.data['data'] as List<dynamic>;
  }

  Future<void> deletePost(int postId) async {
    await dio.delete('/feed/posts/$postId');
  }

  Future<Map<String, dynamic>> getPost(int postId) async {
    final res = await dio.get('/feed/posts/$postId');
    return res.data['data'] as Map<String, dynamic>;
  }
}
