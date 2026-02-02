import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../core/config/env.dart';
import '../../core/storage/token_storage.dart';
import '../../core/storage/device_storage.dart';

class ApiClient {
  ApiClient(this._storage, this._deviceStorage) {
    _dio = Dio(BaseOptions(
      baseUrl: Env.baseUrl,
      connectTimeout: const Duration(seconds: 8),
      sendTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 15),
    ));
    if (!kReleaseMode) {
      _dio.interceptors.add(LogInterceptor(
        requestBody: true,
        responseBody: false,
        responseHeader: false,
      ));
    }
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _storage.getAccessToken();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (err, handler) async {
        if (err.response?.statusCode != 401) {
          handler.next(err);
          return;
        }
        final path = err.requestOptions.path;
        if (path.startsWith('/auth/')) {
          handler.next(err);
          return;
        }
        final refreshed = await _refreshToken();
        if (!refreshed) {
          handler.next(err);
          return;
        }
        try {
          final newToken = await _storage.getAccessToken();
          final req = err.requestOptions;
          req.headers['Authorization'] = 'Bearer $newToken';
          final res = await _dio.fetch(req);
          handler.resolve(res);
        } catch (_) {
          handler.next(err);
        }
      },
    ));
  }

  late final Dio _dio;
  final TokenStorage _storage;
  final DeviceStorage _deviceStorage;
  Future<bool>? _refreshing;

  Dio get dio => _dio;

  Future<bool> _refreshToken() async {
    if (_refreshing != null) {
      return _refreshing!;
    }
    _refreshing = _doRefresh();
    final ok = await _refreshing!;
    _refreshing = null;
    return ok;
  }

  Future<bool> _doRefresh() async {
    try {
      final refresh = await _storage.getRefreshToken();
      if (refresh == null || refresh.isEmpty) {
        await _storage.clear();
        return false;
      }
      final deviceId = await _deviceStorage.getOrCreateDeviceId();
      final dio = Dio(BaseOptions(
        baseUrl: Env.baseUrl,
        connectTimeout: const Duration(seconds: 8),
        sendTimeout: const Duration(seconds: 8),
        receiveTimeout: const Duration(seconds: 15),
      ));
      final res = await dio.post('/auth/token/refresh', data: {
        'refreshToken': refresh,
        'deviceId': deviceId,
      });
      final data = res.data['data'] as Map<String, dynamic>;
      final access = (data['access_token'] ?? data['accessToken']) as String;
      final newRefresh = (data['refresh_token'] ?? data['refreshToken']) as String;
      await _storage.saveTokens(access, newRefresh);
      return true;
    } catch (_) {
      await _storage.clear();
      return false;
    }
  }
}
