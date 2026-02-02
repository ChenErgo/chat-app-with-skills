import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers.dart';

class ConversationState {
  final bool loading;
  final List<dynamic> items;
  final String? error;
  const ConversationState({this.loading = false, this.items = const [], this.error});
}

class ConversationController extends StateNotifier<ConversationState> {
  ConversationController(this.ref) : super(const ConversationState());

  final Ref ref;

  Future<void> load() async {
    state = const ConversationState(loading: true);
    try {
      final api = ref.read(conversationApiProvider);
      final items = await api.listConversations();
      state = ConversationState(loading: false, items: items);
    } catch (e) {
      state = ConversationState(loading: false, error: e.toString());
    }
  }
}

final conversationControllerProvider = StateNotifierProvider<ConversationController, ConversationState>((ref) {
  return ConversationController(ref);
});
