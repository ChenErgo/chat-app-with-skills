import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';
import '../../../core/providers.dart';

class FriendState {
  final bool loading;
  final List<dynamic> items;
  final List<dynamic> requests;
  final String? error;
  const FriendState({
    this.loading = false,
    this.items = const [],
    this.requests = const [],
    this.error,
  });
}

class FriendController extends StateNotifier<FriendState> {
  FriendController(this.ref) : super(const FriendState()) {
    final ws = ref.read(wsServiceProvider);
    _wsSub = ws.stream.listen((event) {
      if (event.type == 'friend_request' || event.type == 'friend_accept') {
        _refreshSilently();
      }
    });
    ref.onDispose(() => _wsSub?.cancel());
  }

  final Ref ref;
  StreamSubscription? _wsSub;

  Future<void> _refreshSilently() async {
    try {
      final api = ref.read(friendApiProvider);
      final items = await api.list();
      final requests = await api.listRequests();
      state = FriendState(loading: false, items: items, requests: requests);
    } catch (e) {
      state = FriendState(loading: false, items: state.items, requests: state.requests, error: e.toString());
    }
  }

  Future<void> load() async {
    state = const FriendState(loading: true);
    try {
      final api = ref.read(friendApiProvider);
      final items = await api.list();
      final requests = await api.listRequests();
      state = FriendState(loading: false, items: items, requests: requests);
    } catch (e) {
      state = FriendState(loading: false, error: e.toString());
    }
  }

  Future<void> request(int toUserId) async {
    final api = ref.read(friendApiProvider);
    await api.request(toUserId);
  }

  Future<void> accept(int requestId) async {
    final api = ref.read(friendApiProvider);
    await api.accept(requestId);
    await load();
  }

  Future<void> block(int userId) async {
    final api = ref.read(friendApiProvider);
    await api.block(userId);
    await load();
  }
}

final friendControllerProvider = StateNotifierProvider<FriendController, FriendState>((ref) {
  return FriendController(ref);
});
