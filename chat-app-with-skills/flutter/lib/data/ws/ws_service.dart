import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/io.dart';
import '../../core/config/env.dart';
import '../../core/storage/token_storage.dart';
import 'ws_events.dart';

class WsService {
  WebSocketChannel? _channel;
  bool _connected = false;
  bool _connecting = false;
  bool _disposed = false;
  final TokenStorage _storage;
  final StreamController<WsEvent> _events = StreamController.broadcast();
  final StreamController<bool> _connection = StreamController.broadcast();
  final List<_QueuedMessage> _outbox = [];
  final Map<String, _PendingMessage> _pending = {};
  Timer? _retryTimer;
  Timer? _reconnectTimer;
  Timer? _pingTimer;
  int _reconnectAttempt = 0;

  WsService(this._storage);

  bool get isConnected => _connected;
  Stream<bool> get connectionStream => _connection.stream;

  void connect() async {
    if (_disposed || _connected || _connecting) return;
    _connecting = true;
    try {
      final channel = IOWebSocketChannel.connect(Uri.parse(Env.wsUrl));
      await channel.ready;
      if (_disposed) {
        channel.sink.close();
        _connecting = false;
        return;
      }
      _channel = channel;
      _connected = true;
      _connecting = false;
      _reconnectAttempt = 0;
      _connection.add(true);
      _listen();
      final token = await _storage.getAccessToken();
      if (token != null) {
        _sendNow('auth', {'access_token': token}, ackRequired: false);
      }
      _flushOutbox();
      _startRetryTimer();
      _startPingTimer();
    } catch (_) {
      _connecting = false;
      _connected = false;
      _connection.add(false);
      _scheduleReconnect();
    }
  }

  void send(String type, Map<String, dynamic> payload) {
    final ackRequired = type == 'msg_send';
    if (!_connected) {
      _outbox.add(_QueuedMessage(type: type, payload: payload, ackRequired: ackRequired));
      _scheduleReconnect();
      return;
    }
    _sendNow(type, payload, ackRequired: ackRequired);
  }

  void _sendNow(String type, Map<String, dynamic> payload, {required bool ackRequired}) {
    final reqId = DateTime.now().millisecondsSinceEpoch.toString();
    final msg = {
      'type': type,
      'req_id': reqId,
      'ts': DateTime.now().millisecondsSinceEpoch,
      'payload': payload,
    };
    try {
      _channel?.sink.add(jsonEncode(msg));
    } catch (_) {
      _connected = false;
      _connection.add(false);
      _scheduleReconnect();
      return;
    }
    if (ackRequired) {
      final clientMsgId = payload['client_msg_id']?.toString();
      final key = clientMsgId ?? reqId;
      _pending[key] = _PendingMessage(
        type: type,
        payload: payload,
        clientMsgId: clientMsgId,
        attempts: 1,
        lastSentAt: DateTime.now(),
      );
    }
  }

  Stream<WsEvent> get stream {
    return _events.stream;
  }

  void close() {
    _disposed = true;
    _channel?.sink.close();
    _connected = false;
    _connecting = false;
    _retryTimer?.cancel();
    _reconnectTimer?.cancel();
    _pingTimer?.cancel();
    _events.close();
    _connection.close();
  }

  void _listen() {
    _channel?.stream.listen((event) {
      try {
        final json = jsonDecode(event as String) as Map<String, dynamic>;
        final wsEvent = WsEvent.fromJson(json);
        _handleAck(wsEvent);
        _events.add(wsEvent);
      } catch (_) {}
    }, onDone: () {
      _connected = false;
      _connection.add(false);
      _pingTimer?.cancel();
      _scheduleReconnect();
    }, onError: (_) {
      _connected = false;
      _connection.add(false);
      _pingTimer?.cancel();
      _scheduleReconnect();
    });
  }

  void _handleAck(WsEvent event) {
    if (event.type != 'msg_ack') return;
    final clientMsgId = event.payload['client_msg_id']?.toString();
    if (clientMsgId != null) {
      _pending.remove(clientMsgId);
      return;
    }
    if (event.reqId != null) {
      _pending.remove(event.reqId);
    }
  }

  void _flushOutbox() {
    if (_outbox.isEmpty) return;
    final items = List<_QueuedMessage>.from(_outbox);
    _outbox.clear();
    for (final item in items) {
      _sendNow(item.type, item.payload, ackRequired: item.ackRequired);
    }
  }

  void _startRetryTimer() {
    _retryTimer ??= Timer.periodic(const Duration(seconds: 2), (_) {
      if (!_connected) return;
      final now = DateTime.now();
      final resend = <_PendingMessage>[];
      _pending.forEach((_, msg) {
        final elapsed = now.difference(msg.lastSentAt).inSeconds;
        if (elapsed >= 5 && msg.attempts < 3) {
          resend.add(msg);
        }
      });
      for (final msg in resend) {
        msg.attempts += 1;
        msg.lastSentAt = DateTime.now();
        _sendNow(msg.type, msg.payload, ackRequired: true);
      }
    });
  }

  void _scheduleReconnect() {
    if (_disposed) return;
    if (_reconnectTimer != null && _reconnectTimer!.isActive) return;
    final delay = Duration(seconds: _nextReconnectDelay());
    _reconnectTimer = Timer(delay, () {
      _reconnectTimer = null;
      if (!_connected) {
        connect();
      }
    });
  }

  void _startPingTimer() {
    _pingTimer?.cancel();
    _pingTimer = Timer.periodic(const Duration(seconds: 20), (_) {
      if (_connected) {
        _sendNow('ping', {}, ackRequired: false);
      }
    });
  }

  int _nextReconnectDelay() {
    _reconnectAttempt = (_reconnectAttempt + 1).clamp(1, 6);
    // 1,2,4,8,16,32 seconds
    return 1 << (_reconnectAttempt - 1);
  }
}

class _QueuedMessage {
  final String type;
  final Map<String, dynamic> payload;
  final bool ackRequired;
  _QueuedMessage({required this.type, required this.payload, required this.ackRequired});
}

class _PendingMessage {
  final String type;
  final Map<String, dynamic> payload;
  final String? clientMsgId;
  int attempts;
  DateTime lastSentAt;
  _PendingMessage({
    required this.type,
    required this.payload,
    required this.clientMsgId,
    required this.attempts,
    required this.lastSentAt,
  });
}
