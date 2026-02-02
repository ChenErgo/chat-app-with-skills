import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers.dart';

class ProfileState {
  final bool loading;
  final Map<String, dynamic>? data;
  final List<dynamic> devices;
  final String? error;
  const ProfileState({this.loading = false, this.data, this.devices = const [], this.error});
}

class ProfileController extends StateNotifier<ProfileState> {
  ProfileController(this.ref) : super(const ProfileState());

  final Ref ref;

  Future<void> load() async {
    state = const ProfileState(loading: true);
    try {
      final api = ref.read(userApiProvider);
      final data = await api.me();
      final devices = await ref.read(deviceApiProvider).listDevices();
      state = ProfileState(loading: false, data: data, devices: devices);
    } catch (e) {
      state = ProfileState(loading: false, error: e.toString());
    }
  }

  Future<void> revoke(String deviceId) async {
    try {
      await ref.read(deviceApiProvider).revokeDevice(deviceId);
      await load();
    } catch (e) {
      state = ProfileState(loading: false, data: state.data, devices: state.devices, error: e.toString());
    }
  }

  Future<bool> update({
    String? nickname,
    int? avatarMediaId,
    String? bio,
    int? gender,
    String? region,
  }) async {
    state = ProfileState(loading: true, data: state.data, devices: state.devices);
    try {
      final api = ref.read(userApiProvider);
      final data = await api.updateProfile(
        nickname: nickname,
        avatarMediaId: avatarMediaId,
        bio: bio,
        gender: gender,
        region: region,
      );
      state = ProfileState(loading: false, data: data, devices: state.devices);
      return true;
    } catch (e) {
      state = ProfileState(loading: false, data: state.data, devices: state.devices, error: e.toString());
      return false;
    }
  }
}

final profileControllerProvider = StateNotifierProvider<ProfileController, ProfileState>((ref) {
  return ProfileController(ref);
});
