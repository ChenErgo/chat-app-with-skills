import 'package:dio/dio.dart';

class GroupApi {
  final Dio dio;
  GroupApi(this.dio);

  Future<int> createGroup(String name, List<int> memberIds, {int? avatarMediaId}) async {
    final res = await dio.post('/groups', data: {
      'name': name,
      'member_ids': memberIds,
      if (avatarMediaId != null) 'avatar_media_id': avatarMediaId,
    });
    return res.data['data'] as int;
  }

  Future<void> updateGroup(int id, {String? name, int? avatarMediaId, String? notice}) async {
    await dio.patch('/groups/$id', data: {
      if (name != null) 'name': name,
      if (avatarMediaId != null) 'avatar_media_id': avatarMediaId,
      if (notice != null) 'notice': notice,
    });
  }

  Future<void> addMembers(int id, List<int> userIds) async {
    await dio.post('/groups/$id/members', data: {'user_ids': userIds});
  }

  Future<void> removeMember(int id, int userId) async {
    await dio.delete('/groups/$id/members/$userId');
  }

  Future<List<dynamic>> listMembers(int id) async {
    final res = await dio.get('/groups/$id/members');
    return res.data['data'] as List<dynamic>;
  }

  Future<Map<String, dynamic>?> getGroup(int id) async {
    final res = await dio.get('/groups/$id');
    return res.data['data'] as Map<String, dynamic>?;
  }
}
