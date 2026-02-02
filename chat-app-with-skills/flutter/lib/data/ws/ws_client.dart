import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../../core/config/env.dart';

class WsClient {
  WebSocketChannel? _channel;

  void connect() {
    _channel = WebSocketChannel.connect(Uri.parse(Env.wsUrl));
  }

  void send(String type, Map<String, dynamic> payload) {
    final msg = {
      'type': type,
      'req_id': DateTime.now().millisecondsSinceEpoch.toString(),
      'ts': DateTime.now().millisecondsSinceEpoch,
      'payload': payload,
    };
    _channel?.sink.add(jsonEncode(msg));
  }

  Stream<dynamic>? get stream => _channel?.stream;

  void close() {
    _channel?.sink.close();
  }
}
