import 'package:dio/dio.dart';

class FriendApi {
  final Dio dio;
  FriendApi(this.dio);

  Future<List<dynamic>> list() async {
    final res = await dio.get('/friends');
    return res.data['data'] as List<dynamic>;
  }

  Future<List<dynamic>> listRequests({int status = 0}) async {
    final res = await dio.get('/friends/requests', queryParameters: {'status': status});
    return res.data['data'] as List<dynamic>;
  }

  Future<void> request(int toUserId) async {
    await dio.post('/friends/request', data: {'to_user_id': toUserId});
  }

  Future<void> accept(int requestId) async {
    await dio.post('/friends/accept', data: {'request_id': requestId});
  }

  Future<void> block(int userId) async {
    await dio.post('/friends/block', data: {'user_id': userId});
  }
}
