import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers.dart';
import '../../../core/utils/api_error.dart';

class LoginState {
  final bool loading;
  final String? error;
  const LoginState({this.loading = false, this.error});
}

class LoginController extends StateNotifier<LoginState> {
  LoginController(this.ref) : super(const LoginState());

  final Ref ref;

  Future<bool> login(String account, String password, String deviceId, String platform) async {
    state = const LoginState(loading: true);
    try {
      final authApi = ref.read(authApiProvider);
      final data = await authApi.loginPassword(account, password, deviceId, platform);
      final access = (data['access_token'] ?? data['accessToken']) as String;
      final refresh = (data['refresh_token'] ?? data['refreshToken']) as String;
      await ref.read(tokenStorageProvider).saveTokens(access, refresh);
      ref.read(wsServiceProvider).connect();
      final pushToken = await ref.read(pushServiceProvider).getToken();
      if (pushToken != null) {
        final deviceStorage = ref.read(deviceStorageProvider);
        final deviceId = await deviceStorage.getOrCreateDeviceId();
        final platform = deviceStorage.platform();
        await ref.read(deviceApiProvider).updatePushToken(deviceId, platform, pushToken);
      }
      state = const LoginState(loading: false);
      return true;
    } catch (e) {
      final strings = ref.read(stringsProvider);
      state = LoginState(loading: false, error: parseApiError(e, strings: strings));
      return false;
    }
  }
}

final loginControllerProvider = StateNotifierProvider<LoginController, LoginState>((ref) {
  return LoginController(ref);
});
