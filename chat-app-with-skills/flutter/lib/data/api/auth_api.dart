import 'package:dio/dio.dart';

class AuthApi {
  final Dio dio;
  AuthApi(this.dio);

  Future<Map<String, dynamic>> loginPassword(String account, String password, String deviceId, String platform) async {
    final res = await dio.post('/auth/login/password', data: {
      'account': account,
      'password': password,
      'deviceId': deviceId,
      'platform': platform,
    });
    return res.data['data'] as Map<String, dynamic>;
  }

  Future<void> sendOtp(String account, String type) async {
    await dio.post('/auth/login/otp/send', data: {
      'account': account,
      'type': type,
    });
  }

  Future<Map<String, dynamic>> verifyOtp(String account, String otpCode, String deviceId, String platform) async {
    final res = await dio.post('/auth/login/otp/verify', data: {
      'account': account,
      'otpCode': otpCode,
      'deviceId': deviceId,
      'platform': platform,
    });
    return res.data['data'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> refreshToken(String refreshToken, String deviceId) async {
    final res = await dio.post('/auth/token/refresh', data: {
      'refreshToken': refreshToken,
      'deviceId': deviceId,
    });
    return res.data['data'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> register(
      String account, String password, String otpCode, String deviceId, String platform) async {
    final res = await dio.post('/auth/register', data: {
      'account': account,
      'password': password,
      'otpCode': otpCode,
      'deviceId': deviceId,
      'platform': platform,
    });
    return res.data['data'] as Map<String, dynamic>;
  }

  Future<void> logout(String deviceId) async {
    await dio.post('/auth/logout', data: {'deviceId': deviceId});
  }
}
