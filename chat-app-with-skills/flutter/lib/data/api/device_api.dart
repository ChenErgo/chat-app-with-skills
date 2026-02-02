import 'package:dio/dio.dart';

class DeviceApi {
  final Dio dio;
  DeviceApi(this.dio);

  Future<List<dynamic>> listDevices() async {
    final res = await dio.get('/devices');
    return res.data['data'] as List<dynamic>;
  }

  Future<void> revokeDevice(String deviceId) async {
    await dio.post('/devices/revoke', data: {'device_id': deviceId});
  }

  Future<void> updatePushToken(String deviceId, String platform, String pushToken) async {
    await dio.post('/devices/push-token', data: {
      'device_id': deviceId,
      'platform': platform,
      'push_token': pushToken,
    });
  }
}
