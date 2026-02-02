import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'storage/token_storage.dart';
import 'storage/device_storage.dart';
import '../data/api/api_client.dart';
import '../data/api/auth_api.dart';
import '../data/api/conversation_api.dart';
import '../data/api/user_api.dart';
import '../data/api/device_api.dart';
import '../data/api/feed_api.dart';
import '../data/api/friend_api.dart';
import '../data/api/group_api.dart';
import '../data/api/media_api.dart';
import '../data/ws/ws_service.dart';
import '../data/push/push_service.dart';
import 'localization/app_localizations.dart';
import 'localization/locale_controller.dart';
import '../features/settings/presentation/settings_storage.dart';

final tokenStorageProvider = Provider<TokenStorage>((ref) => TokenStorage());
final deviceStorageProvider = Provider<DeviceStorage>((ref) => DeviceStorage());
final settingsStorageProvider = Provider<SettingsStorage>((ref) => SettingsStorage());

final apiClientProvider = Provider<ApiClient>((ref) {
  final storage = ref.watch(tokenStorageProvider);
  final device = ref.watch(deviceStorageProvider);
  return ApiClient(storage, device);
});

final authApiProvider = Provider<AuthApi>((ref) {
  final client = ref.watch(apiClientProvider);
  return AuthApi(client.dio);
});

final conversationApiProvider = Provider<ConversationApi>((ref) {
  final client = ref.watch(apiClientProvider);
  return ConversationApi(client.dio);
});

final userApiProvider = Provider<UserApi>((ref) {
  final client = ref.watch(apiClientProvider);
  return UserApi(client.dio);
});

final deviceApiProvider = Provider<DeviceApi>((ref) {
  final client = ref.watch(apiClientProvider);
  return DeviceApi(client.dio);
});

final feedApiProvider = Provider<FeedApi>((ref) {
  final client = ref.watch(apiClientProvider);
  return FeedApi(client.dio);
});

final friendApiProvider = Provider<FriendApi>((ref) {
  final client = ref.watch(apiClientProvider);
  return FriendApi(client.dio);
});

final groupApiProvider = Provider<GroupApi>((ref) {
  final client = ref.watch(apiClientProvider);
  return GroupApi(client.dio);
});

final mediaApiProvider = Provider<MediaApi>((ref) {
  final client = ref.watch(apiClientProvider);
  return MediaApi(client.dio);
});

final pushServiceProvider = Provider<PushService>((ref) {
  return PushService();
});

final wsServiceProvider = Provider<WsService>((ref) {
  final storage = ref.watch(tokenStorageProvider);
  return WsService(storage);
});

final localeControllerProvider = StateNotifierProvider<LocaleController, AppLocale>((ref) {
  return LocaleController(ref);
});

final stringsProvider = Provider<AppStrings>((ref) {
  final locale = ref.watch(localeControllerProvider);
  return AppStrings(locale);
});
