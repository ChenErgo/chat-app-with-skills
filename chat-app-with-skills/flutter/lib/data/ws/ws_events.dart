class WsEvent {
  final String type;
  final String? reqId;
  final int ts;
  final Map<String, dynamic> payload;

  WsEvent({required this.type, this.reqId, required this.ts, required this.payload});

  factory WsEvent.fromJson(Map<String, dynamic> json) {
    return WsEvent(
      type: json['type'] as String,
      reqId: json['req_id']?.toString(),
      ts: json['ts'] is int ? json['ts'] as int : int.tryParse(json['ts'].toString()) ?? 0,
      payload: (json['payload'] as Map?)?.cast<String, dynamic>() ?? {},
    );
  }
}
