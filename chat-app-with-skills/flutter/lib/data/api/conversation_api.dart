import 'package:dio/dio.dart';

class ConversationApi {
  final Dio dio;
  ConversationApi(this.dio);

  Future<List<dynamic>> listConversations() async {
    final res = await dio.get('/conversations');
    return (res.data['data'] as List<dynamic>);
  }

  Future<int> createConversation({required int type, required List<int> memberIds}) async {
    final res = await dio.post('/conversations', data: {
      'type': type,
      'member_ids': memberIds,
    });
    return res.data['data'] as int;
  }

  Future<Map<String, dynamic>> listMessages(String conversationId, {int limit = 20, int? cursor}) async {
    final res = await dio.get('/conversations/$conversationId/messages', queryParameters: {
      'limit': limit,
      if (cursor != null) 'cursor': cursor,
    });
    return res.data['data'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> syncMessages(String conversationId, int lastSeq, {int limit = 50}) async {
    final res = await dio.post('/conversations/$conversationId/sync',
        queryParameters: {'limit': limit}, data: {'last_seq': lastSeq});
    return res.data['data'] as Map<String, dynamic>;
  }

  Future<void> markRead(String conversationId, int lastSeq) async {
    await dio.post('/conversations/$conversationId/read', data: {'last_seq': lastSeq});
  }

  Future<void> markDelivered(String conversationId, int messageId) async {
    await dio.post('/conversations/$conversationId/delivered', data: {'message_id': messageId});
  }

  Future<void> recallMessage(String conversationId, int messageId) async {
    await dio.post('/conversations/$conversationId/recall', data: {'message_id': messageId});
  }
}
