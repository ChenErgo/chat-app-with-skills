import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers.dart';

class GroupState {
  final bool loading;
  final String? error;
  const GroupState({this.loading = false, this.error});
}

class GroupController extends StateNotifier<GroupState> {
  GroupController(this.ref) : super(const GroupState());

  final Ref ref;

  Future<int?> create(String name, List<int> members) async {
    state = const GroupState(loading: true);
    try {
      final api = ref.read(groupApiProvider);
      final id = await api.createGroup(name, members);
      state = const GroupState(loading: false);
      return id;
    } catch (e) {
      state = GroupState(loading: false, error: e.toString());
      return null;
    }
  }

  Future<void> addMembers(int groupId, List<int> members) async {
    final api = ref.read(groupApiProvider);
    await api.addMembers(groupId, members);
  }

  Future<void> removeMember(int groupId, int userId) async {
    final api = ref.read(groupApiProvider);
    await api.removeMember(groupId, userId);
  }
}

final groupControllerProvider = StateNotifierProvider<GroupController, GroupState>((ref) {
  return GroupController(ref);
});
