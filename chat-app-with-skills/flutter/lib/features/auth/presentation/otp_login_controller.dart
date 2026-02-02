import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers.dart';
import '../../../core/utils/api_error.dart';

class OtpState {
  final bool loading;
  final String? error;
  const OtpState({this.loading = false, this.error});
}

class OtpLoginController extends StateNotifier<OtpState> {
  OtpLoginController(this.ref) : super(const OtpState());

  final Ref ref;

  Future<void> sendOtp(String account, String type) async {
    state = const OtpState(loading: true);
    try {
      await ref.read(authApiProvider).sendOtp(account, type);
      state = const OtpState(loading: false);
    } catch (e) {
      final strings = ref.read(stringsProvider);
      state = OtpState(loading: false, error: parseApiError(e, strings: strings));
    }
  }

  Future<bool> verifyOtp(String account, String code, String deviceId, String platform) async {
    state = const OtpState(loading: true);
    try {
      final data = await ref.read(authApiProvider).verifyOtp(account, code, deviceId, platform);
      final access = (data['access_token'] ?? data['accessToken']) as String;
      final refresh = (data['refresh_token'] ?? data['refreshToken']) as String;
      await ref.read(tokenStorageProvider).saveTokens(access, refresh);
      ref.read(wsServiceProvider).connect();
      final pushToken = await ref.read(pushServiceProvider).getToken();
      if (pushToken != null) {
        await ref.read(deviceApiProvider).updatePushToken(deviceId, platform, pushToken);
      }
      state = const OtpState(loading: false);
      return true;
    } catch (e) {
      final strings = ref.read(stringsProvider);
      state = OtpState(loading: false, error: parseApiError(e, strings: strings));
      return false;
    }
  }
}

final otpLoginControllerProvider = StateNotifierProvider<OtpLoginController, OtpState>((ref) {
  return OtpLoginController(ref);
});
