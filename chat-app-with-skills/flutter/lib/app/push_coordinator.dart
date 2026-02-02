import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/providers.dart';
import '../features/settings/presentation/settings_storage.dart';
import 'router.dart';
import 'app_keys.dart';

class PushCoordinator {
  PushCoordinator(this.ref, this.router);

  final Ref ref;
  final GoRouter router;
  bool _initialized = false;
  StreamSubscription<String>? _tokenSub;
  StreamSubscription<Map<String, dynamic>>? _openSub;
  StreamSubscription<Map<String, dynamic>>? _msgSub;

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    _tokenSub = ref.read(pushServiceProvider).onTokenRefresh().listen((token) async {
      final settings = await SettingsStorage().load();
      if (!settings.notificationsEnabled) return;
      final access = await ref.read(tokenStorageProvider).getAccessToken();
      if (access == null || access.isEmpty) return;
      final deviceStorage = ref.read(deviceStorageProvider);
      final deviceId = await deviceStorage.getOrCreateDeviceId();
      final platform = deviceStorage.platform();
      await ref.read(deviceApiProvider).updatePushToken(deviceId, platform, token);
    });

    final initial = await ref.read(pushServiceProvider).getInitialData();
    _handleData(initial);

    _openSub = ref.read(pushServiceProvider).onMessageOpened().listen(_handleData);
    _msgSub = ref.read(pushServiceProvider).onMessage().listen((data) async {
      final settings = await SettingsStorage().load();
      if (!settings.notificationsEnabled) return;
      final title = data['title']?.toString() ?? 'New message';
      scaffoldMessengerKey.currentState?.showSnackBar(SnackBar(content: Text(title)));
    });
  }

  void dispose() {
    _tokenSub?.cancel();
    _openSub?.cancel();
    _msgSub?.cancel();
  }

  void _handleData(Map<String, dynamic>? data) {
    if (data == null || data.isEmpty) return;
    final type = data['type']?.toString();
    final conversationId = data['conversation_id']?.toString();
    final groupId = data['group_id']?.toString();
    if (conversationId == null || conversationId.isEmpty) return;
    if (type != null && type != 'chat') return;
    Future(() async {
      final access = await ref.read(tokenStorageProvider).getAccessToken();
      if (access == null || access.isEmpty) return;
      if (groupId != null && groupId.isNotEmpty) {
        router.push('/chat/$conversationId?group=$groupId');
      } else {
        router.push('/chat/$conversationId');
      }
    });
  }
}

final pushCoordinatorProvider = Provider<PushCoordinator>((ref) {
  final router = ref.read(appRouterProvider);
  final coord = PushCoordinator(ref, router);
  ref.onDispose(coord.dispose);
  return coord;
});
