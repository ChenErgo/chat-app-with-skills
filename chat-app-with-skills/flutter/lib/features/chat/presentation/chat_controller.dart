import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers.dart';

class ChatState {
  final bool loading;
  final bool loadingMore;
  final List<dynamic> items;
  final int lastSeq;
  final int oldestSeq;
  final int? currentUserId;
  final String? error;
  const ChatState({
    this.loading = false,
    this.loadingMore = false,
    this.items = const [],
    this.lastSeq = 0,
    this.oldestSeq = 0,
    this.currentUserId,
    this.error,
  });
}

class ChatController extends StateNotifier<ChatState> {
  ChatController(this.ref, this.conversationId) : super(const ChatState());

  final Ref ref;
  final String conversationId;
  StreamSubscription? _sub;
  final Map<int, Map<String, dynamic>> _mediaCache = {};
  final Map<String, Timer> _sendTimers = {};
  final Map<int, Map<String, dynamic>> _userCache = {};
  int? _currentUserId;

  Future<void> load() async {
    state = const ChatState(loading: true);
    try {
      final me = await ref.read(userApiProvider).me();
      _currentUserId = int.tryParse('${me['user_id'] ?? me['userId']}');
      final api = ref.read(conversationApiProvider);
      final data = await api.listMessages(conversationId, limit: 20);
      final items = data['items'] as List<dynamic>;
      final list = items.reversed.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      for (final m in list) {
        if (m['status'] == 2 || m['status']?.toString() == '2') {
          m['content'] = 'Message recalled';
          m['status'] = 'recalled';
        }
      }
      final lastSeq = list.isEmpty ? 0 : (list.last['seq'] as int? ?? 0);
      final oldestSeq = list.isEmpty ? 0 : (list.first['seq'] as int? ?? 0);
      state = ChatState(
        loading: false,
        items: list,
        lastSeq: lastSeq,
        oldestSeq: oldestSeq,
        currentUserId: _currentUserId,
      );
      _hydrateMedia(list);
      _hydrateUsers(list);
      _connectWs();
      if (lastSeq > 0) {
        await ref.read(conversationApiProvider).markRead(conversationId, lastSeq);
      }
    } catch (e) {
      state = ChatState(loading: false, error: e.toString(), currentUserId: _currentUserId);
    }
  }

  Future<int?> locateMessage(int messageId) async {
    int? idx = _findMessageIndex(messageId);
    if (idx != null) return idx;
    int attempts = 0;
    int prevLen = state.items.length;
    int prevOldest = state.oldestSeq;
    while (state.oldestSeq > 0 && attempts < 10) {
      await loadMore();
      idx = _findMessageIndex(messageId);
      if (idx != null) return idx;
      if (state.items.length == prevLen || state.oldestSeq == prevOldest) {
        break;
      }
      prevLen = state.items.length;
      prevOldest = state.oldestSeq;
      attempts += 1;
    }
    return null;
  }

  void sendMessage(String content) {
    final ws = ref.read(wsServiceProvider);
    final clientMsgId = DateTime.now().millisecondsSinceEpoch.toString();
    ws.send('msg_send', {
      'conversation_id': int.parse(conversationId),
      'client_msg_id': clientMsgId,
      'type': 1,
      'content': content,
    });
    final newItems = List<dynamic>.from(state.items)
      ..add({
        'content': content,
        'type': 1,
        'sender_id': 'me',
        'sender_name': 'Me',
        'client_msg_id': clientMsgId,
        'status': 'sending',
        'created_at': DateTime.now().toIso8601String(),
      });
    state = ChatState(
      loading: false,
      items: newItems,
      lastSeq: state.lastSeq,
      oldestSeq: state.oldestSeq,
      currentUserId: _currentUserId,
    );
    _scheduleSendTimeout(clientMsgId);
  }

  Future<bool> recallMessage(int messageId) async {
    try {
      await ref.read(conversationApiProvider).recallMessage(conversationId, messageId);
      final newItems = state.items.map((e) {
        final item = Map<String, dynamic>.from(e as Map);
        final msgId = item['msg_id'] ?? item['message_id'] ?? item['id'];
        if (msgId != null && int.tryParse('$msgId') == messageId) {
          item['status'] = 'recalled';
          item['content'] = 'Message recalled';
        }
        return item;
      }).toList();
      state = ChatState(
        loading: false,
        items: newItems,
        lastSeq: state.lastSeq,
        oldestSeq: state.oldestSeq,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> sendImage(String filePath) async {
    final media = await ref.read(mediaApiProvider).uploadImage(filePath);
    final mediaId = media['media_id'] ?? media['mediaId'];
    if (mediaId == null) return;
    final ws = ref.read(wsServiceProvider);
    final clientMsgId = DateTime.now().millisecondsSinceEpoch.toString();
    ws.send('msg_send', {
      'conversation_id': int.parse(conversationId),
      'client_msg_id': clientMsgId,
      'type': 2,
      'content': mediaId.toString(),
    });
    _mediaCache[int.parse(mediaId.toString())] = Map<String, dynamic>.from(media);
    final newItems = List<dynamic>.from(state.items)
      ..add({
        'content': mediaId.toString(),
        'type': 2,
        'media': media,
        'sender_id': 'me',
        'sender_name': 'Me',
        'client_msg_id': clientMsgId,
        'status': 'sending',
        'created_at': DateTime.now().toIso8601String(),
      });
    state = ChatState(
      loading: false,
      items: newItems,
      lastSeq: state.lastSeq,
      oldestSeq: state.oldestSeq,
      currentUserId: _currentUserId,
    );
    _scheduleSendTimeout(clientMsgId);
  }

  void _connectWs() {
    if (_sub != null) return;
    final ws = ref.read(wsServiceProvider);
    ws.connect();
    _sub = ws.stream.listen((event) {
      if (event.type == 'msg_ack') {
        final payload = event.payload;
        final clientId = payload['client_msg_id']?.toString();
        if (clientId == null) return;
        _cancelSendTimeout(clientId);
        final newItems = state.items.map((e) {
          final item = Map<String, dynamic>.from(e as Map);
          if (item['client_msg_id']?.toString() == clientId) {
            item['status'] = 'sent';
            item['msg_id'] = payload['msg_id'];
            item['seq'] = payload['seq'];
            if (payload['created_at'] != null) {
              item['created_at'] = payload['created_at'];
            }
          }
          return item;
        }).toList();
        final seq = payload['seq'] is int ? payload['seq'] as int : int.tryParse('${payload['seq']}') ?? 0;
        state = ChatState(
          loading: false,
          items: newItems,
          lastSeq: seq > state.lastSeq ? seq : state.lastSeq,
          oldestSeq: state.oldestSeq == 0 ? seq : state.oldestSeq,
          currentUserId: _currentUserId,
        );
        return;
      }
      if (event.type == 'msg_deliver') {
        final payload = event.payload;
        if (payload['conversation_id'].toString() != conversationId) return;
        final newItems = List<dynamic>.from(state.items)..add(payload);
        final seq = payload['seq'] is int ? payload['seq'] as int : int.tryParse('${payload['seq']}') ?? 0;
        state = ChatState(
          loading: false,
          items: newItems,
          lastSeq: seq > state.lastSeq ? seq : state.lastSeq,
          oldestSeq: state.oldestSeq,
          currentUserId: _currentUserId,
        );
        _hydrateMedia(newItems);
        _hydrateUsers(newItems);
        // send delivered + read (ws)
        ws.send('msg_delivered', {
          'conversation_id': payload['conversation_id'],
          'message_id': payload['msg_id'] ?? payload['message_id'],
        });
        if (seq > 0) {
          ws.send('msg_read', {
            'conversation_id': payload['conversation_id'],
            'last_seq': seq,
          });
        }
      }
      if (event.type == 'msg_delivered') {
        final payload = event.payload;
        final msgId = payload['message_id'] ?? payload['msg_id'];
        final newItems = state.items.map((e) {
          final item = Map<String, dynamic>.from(e as Map);
          if (item['msg_id'] == msgId) {
            item['status'] = 'delivered';
          }
          return item;
        }).toList();
        state = ChatState(
          loading: false,
          items: newItems,
          lastSeq: state.lastSeq,
          oldestSeq: state.oldestSeq,
          currentUserId: _currentUserId,
        );
      }
      if (event.type == 'msg_read') {
        final payload = event.payload;
        final lastSeq = payload['last_seq'] is int
            ? payload['last_seq'] as int
            : int.tryParse('${payload['last_seq']}') ?? 0;
        final newItems = state.items.map((e) {
          final item = Map<String, dynamic>.from(e as Map);
          final seq = item['seq'] is int ? item['seq'] as int : int.tryParse('${item['seq']}') ?? 0;
          if (item['sender_id']?.toString() == 'me' && seq > 0 && seq <= lastSeq) {
            item['status'] = 'read';
          }
          return item;
        }).toList();
        state = ChatState(
          loading: false,
          items: newItems,
          lastSeq: state.lastSeq,
          oldestSeq: state.oldestSeq,
          currentUserId: _currentUserId,
        );
      }
      if (event.type == 'msg_recall') {
        final payload = event.payload;
        final msgId = payload['msg_id'] ?? payload['message_id'];
        final newItems = state.items.map((e) {
          final item = Map<String, dynamic>.from(e as Map);
          if (item['msg_id'] == msgId) {
            item['status'] = 'recalled';
            item['content'] = 'Message recalled';
          }
          return item;
        }).toList();
        state = ChatState(
          loading: false,
          items: newItems,
          lastSeq: state.lastSeq,
          oldestSeq: state.oldestSeq,
          currentUserId: _currentUserId,
        );
      }
    });
  }

  Future<void> resendMessage(String clientMsgId) async {
    final target = state.items.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    final idx = target.indexWhere((e) => e['client_msg_id']?.toString() == clientMsgId);
    if (idx < 0) return;
    final item = target[idx];
    final content = item['content']?.toString() ?? '';
    final type = item['type'] is int ? item['type'] as int : int.tryParse('${item['type']}') ?? 1;
    final ws = ref.read(wsServiceProvider);
    ws.send('msg_send', {
      'conversation_id': int.parse(conversationId),
      'client_msg_id': clientMsgId,
      'type': type,
      'content': content,
    });
    item['status'] = 'sending';
    target[idx] = item;
    state = ChatState(
      loading: false,
      items: target,
      lastSeq: state.lastSeq,
      oldestSeq: state.oldestSeq,
      currentUserId: _currentUserId,
    );
    _scheduleSendTimeout(clientMsgId);
  }

  Future<void> deleteLocalById(int messageId) async {
    final updated = state.items.where((e) {
      final item = Map<String, dynamic>.from(e as Map);
      final msgId = item['msg_id'] ?? item['message_id'] ?? item['id'];
      return int.tryParse('$msgId') != messageId;
    }).toList();
    state = ChatState(
      loading: false,
      items: updated,
      lastSeq: state.lastSeq,
      oldestSeq: state.oldestSeq,
      currentUserId: _currentUserId,
    );
  }

  Future<void> deleteLocalByClientId(String clientMsgId) async {
    final updated = state.items.where((e) {
      final item = Map<String, dynamic>.from(e as Map);
      return item['client_msg_id']?.toString() != clientMsgId;
    }).toList();
    state = ChatState(
      loading: false,
      items: updated,
      lastSeq: state.lastSeq,
      oldestSeq: state.oldestSeq,
      currentUserId: _currentUserId,
    );
  }

  Future<void> sync() async {
    final api = ref.read(conversationApiProvider);
    final data = await api.syncMessages(conversationId, state.lastSeq, limit: 50);
    final items = (data['items'] as List<dynamic>)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    if (items.isEmpty) return;
    for (final e in items) {
      if (e['status'] == 2 || e['status']?.toString() == '2') {
        e['content'] = 'Message recalled';
        e['status'] = 'recalled';
      }
    }
    final merged = List<dynamic>.from(state.items)..addAll(items);
    final lastSeq = items.last['seq'] is int
        ? items.last['seq'] as int
        : int.tryParse('${items.last['seq']}') ?? state.lastSeq;
    state = ChatState(
      loading: false,
      items: merged,
      lastSeq: lastSeq,
      oldestSeq: state.oldestSeq,
      currentUserId: _currentUserId,
    );
    _hydrateMedia(merged);
    _hydrateUsers(merged);
    if (lastSeq > 0) {
      await ref.read(conversationApiProvider).markRead(conversationId, lastSeq);
    }
  }

  Future<void> loadMore() async {
    if (state.loadingMore || state.oldestSeq == 0) return;
    state = ChatState(
      loading: false,
      loadingMore: true,
      items: state.items,
      lastSeq: state.lastSeq,
      oldestSeq: state.oldestSeq,
      currentUserId: _currentUserId,
    );
    try {
      final api = ref.read(conversationApiProvider);
      final data = await api.listMessages(conversationId, limit: 20, cursor: state.oldestSeq);
      final items = (data['items'] as List<dynamic>)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      if (items.isEmpty) {
        state = ChatState(
          loading: false,
          loadingMore: false,
          items: state.items,
          lastSeq: state.lastSeq,
          oldestSeq: state.oldestSeq,
          currentUserId: _currentUserId,
        );
        return;
      }
      for (final m in items) {
        if (m['status'] == 2 || m['status']?.toString() == '2') {
          m['content'] = 'Message recalled';
          m['status'] = 'recalled';
        }
      }
      final list = items.reversed.toList();
      final oldestSeq = list.first['seq'] is int ? list.first['seq'] as int : state.oldestSeq;
      final merged = [...list, ...state.items];
      state = ChatState(
        loading: false,
        loadingMore: false,
        items: merged,
        lastSeq: state.lastSeq,
        oldestSeq: oldestSeq,
        currentUserId: _currentUserId,
      );
      _hydrateMedia(merged);
      _hydrateUsers(merged);
    } catch (e) {
      state = ChatState(
        loading: false,
        loadingMore: false,
        items: state.items,
        lastSeq: state.lastSeq,
        oldestSeq: state.oldestSeq,
        currentUserId: _currentUserId,
        error: e.toString(),
      );
    }
  }

  Future<void> _hydrateMedia(List<dynamic> items) async {
    final api = ref.read(mediaApiProvider);
    bool changed = false;
    final updated = items.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    final futures = <Future<void>>[];
    for (final item in updated) {
      final type = item['type'] is int ? item['type'] as int : int.tryParse('${item['type']}') ?? 1;
      if (type != 2) continue;
      final content = item['content']?.toString() ?? '';
      final mediaId = int.tryParse(content) ?? 0;
      if (mediaId <= 0) continue;
      final cached = _mediaCache[mediaId];
      if (cached != null) {
        item['media'] = cached;
        changed = true;
        continue;
      }
      futures.add(() async {
        try {
          final media = await api.getMedia(mediaId);
          if (media != null) {
            _mediaCache[mediaId] = media;
            item['media'] = media;
          }
        } catch (_) {}
      }());
    }
    if (futures.isNotEmpty) {
      await Future.wait(futures);
      changed = true;
    }
    if (changed) {
      if (state.items.length != items.length) return;
      state = ChatState(
        loading: false,
        loadingMore: state.loadingMore,
        items: updated,
        lastSeq: state.lastSeq,
        oldestSeq: state.oldestSeq,
        currentUserId: _currentUserId,
      );
    }
  }

  int? _findMessageIndex(int messageId) {
    final target = state.items;
    for (var i = 0; i < target.length; i += 1) {
      final item = Map<String, dynamic>.from(target[i] as Map);
      final msgId = item['msg_id'] ?? item['message_id'] ?? item['id'];
      if (msgId == null) continue;
      final parsed = int.tryParse('$msgId');
      if (parsed != null && parsed == messageId) {
        return i;
      }
    }
    return null;
  }

  @override
  void dispose() {
    _sub?.cancel();
    for (final t in _sendTimers.values) {
      t.cancel();
    }
    _sendTimers.clear();
    super.dispose();
  }

  void _scheduleSendTimeout(String clientMsgId) {
    _cancelSendTimeout(clientMsgId);
    _sendTimers[clientMsgId] = Timer(const Duration(seconds: 15), () {
      final ws = ref.read(wsServiceProvider);
      if (!ws.isConnected) {
        _scheduleSendTimeout(clientMsgId);
        return;
      }
      final updated = state.items.map((e) {
        final item = Map<String, dynamic>.from(e as Map);
        if (item['client_msg_id']?.toString() == clientMsgId &&
            item['status']?.toString() == 'sending') {
          item['status'] = 'failed';
        }
        return item;
      }).toList();
      state = ChatState(
        loading: false,
        items: updated,
        lastSeq: state.lastSeq,
        oldestSeq: state.oldestSeq,
        currentUserId: _currentUserId,
      );
    });
  }

  void _cancelSendTimeout(String clientMsgId) {
    _sendTimers.remove(clientMsgId)?.cancel();
  }

  Future<void> _hydrateUsers(List<dynamic> items) async {
    final api = ref.read(userApiProvider);
    final updated = items.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    final futures = <Future<void>>[];
    for (final item in updated) {
      final sid = item['sender_id'];
      if (sid == null || sid.toString() == 'me') {
        item['sender_name'] ??= 'Me';
        continue;
      }
      final uid = int.tryParse('$sid') ?? 0;
      if (uid <= 0) continue;
      final cached = _userCache[uid];
      if (cached != null) {
        item['sender_name'] = cached['nickname'] ?? 'User $uid';
        item['sender_avatar_id'] = cached['avatar_media_id'] ?? cached['avatarMediaId'];
        continue;
      }
      futures.add(() async {
        try {
          final user = await api.getUser(uid);
          _userCache[uid] = user;
          item['sender_name'] = user['nickname'] ?? 'User $uid';
          item['sender_avatar_id'] = user['avatar_media_id'] ?? user['avatarMediaId'];
        } catch (_) {
          item['sender_name'] = 'User $uid';
        }
      }());
    }
    if (futures.isNotEmpty) {
      await Future.wait(futures);
      if (state.items.length == items.length) {
        state = ChatState(
          loading: false,
          items: updated,
          lastSeq: state.lastSeq,
          oldestSeq: state.oldestSeq,
          currentUserId: _currentUserId,
        );
      }
    }
  }
}

final chatControllerProvider = StateNotifierProvider.family<ChatController, ChatState, String>((ref, id) {
  return ChatController(ref, id);
});
