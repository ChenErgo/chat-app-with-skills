class PushService {
  Future<String?> getToken() async {
    return null;
  }

  Stream<String> onTokenRefresh() {
    return const Stream.empty();
  }

  Future<Map<String, dynamic>?> getInitialData() async {
    return null;
  }

  Stream<Map<String, dynamic>> onMessageOpened() {
    return const Stream.empty();
  }

  Stream<Map<String, dynamic>> onMessage() {
    return const Stream.empty();
  }
}
