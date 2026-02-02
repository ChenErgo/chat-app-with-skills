import 'package:dio/dio.dart';

class UserApi {
  final Dio dio;
  UserApi(this.dio);

  Future<Map<String, dynamic>> me() async {
    final res = await dio.get('/users/me');
    return res.data['data'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getUser(int id) async {
    final res = await dio.get('/users/$id');
    return res.data['data'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> updateProfile({
    String? nickname,
    int? avatarMediaId,
    String? bio,
    int? gender,
    String? region,
  }) async {
    final res = await dio.patch('/users/me', data: {
      if (nickname != null) 'nickname': nickname,
      if (avatarMediaId != null) 'avatarMediaId': avatarMediaId,
      if (bio != null) 'bio': bio,
      if (gender != null) 'gender': gender,
      if (region != null) 'region': region,
    });
    return res.data['data'] as Map<String, dynamic>;
  }
}
