import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers.dart';

class FeedState {
  final bool loading;
  final List<dynamic> items;
  final int? nextCursor;
  final int? currentUserId;
  final String? error;
  const FeedState({
    this.loading = false,
    this.items = const [],
    this.nextCursor,
    this.currentUserId,
    this.error,
  });
}

class FeedController extends StateNotifier<FeedState> {
  FeedController(this.ref) : super(const FeedState());

  final Ref ref;

  Future<void> load({bool refresh = false}) async {
    if (refresh) {
      state = const FeedState(loading: true);
    }
    try {
      final api = ref.read(feedApiProvider);
      final me = await ref.read(userApiProvider).me();
      final uid = int.tryParse('${me['user_id'] ?? me['userId']}');
      final data = await api.timeline(limit: 20, cursor: refresh ? null : state.nextCursor);
      final items = data['items'] as List<dynamic>;
      final next = data['next_cursor'] as int?;
      final merged = refresh ? items : [...state.items, ...items];
      state = FeedState(loading: false, items: merged, nextCursor: next, currentUserId: uid);
    } catch (e) {
      state = FeedState(
        loading: false,
        items: state.items,
        nextCursor: state.nextCursor,
        currentUserId: state.currentUserId,
        error: e.toString(),
      );
    }
  }

  Future<void> createPost(String content) async {
    final api = ref.read(feedApiProvider);
    await api.createPost(content, visibility: 0);
    await load(refresh: true);
  }

  Future<void> createPostWithMedia(String content, List<int> mediaIds) async {
    final api = ref.read(feedApiProvider);
    await api.createPost(content, mediaIds: mediaIds, visibility: 0);
    await load(refresh: true);
  }

  Future<void> like(int postId) async {
    final api = ref.read(feedApiProvider);
    await api.like(postId);
  }

  Future<void> unlike(int postId) async {
    final api = ref.read(feedApiProvider);
    await api.unlike(postId);
  }

  Future<void> comment(int postId, String content) async {
    final api = ref.read(feedApiProvider);
    await api.comment(postId, content);
  }

  Future<void> toggleLike(Map<String, dynamic> item) async {
    final postId = item['post_id'] as int? ?? item['postId'] as int? ?? item['id'] as int? ?? 0;
    if (postId <= 0) return;
    final liked = item['liked'] == true;
    if (liked) {
      await unlike(postId);
    } else {
      await like(postId);
    }
    item['liked'] = !liked;
    final count = item['like_count'] as int? ?? item['likeCount'] as int? ?? 0;
    item['like_count'] = liked ? (count - 1) : (count + 1);
    state = FeedState(
      loading: false,
      items: List<dynamic>.from(state.items),
      nextCursor: state.nextCursor,
      currentUserId: state.currentUserId,
    );
  }

  Future<void> deletePost(int postId) async {
    final api = ref.read(feedApiProvider);
    await api.deletePost(postId);
    await load(refresh: true);
  }
}

final feedControllerProvider = StateNotifierProvider<FeedController, FeedState>((ref) {
  return FeedController(ref);
});
