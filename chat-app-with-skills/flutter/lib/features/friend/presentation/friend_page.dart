import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:qr_code_scanner/qr_code_scanner.dart';
import 'package:zxing2/qrcode.dart';
import 'package:image/image.dart' as img;
import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../../../core/providers.dart';
import '../../../core/config/env.dart';
import 'friend_controller.dart';

class FriendPage extends ConsumerStatefulWidget {
  const FriendPage({super.key});

  @override
  ConsumerState<FriendPage> createState() => _FriendPageState();
}

class _FriendPageState extends ConsumerState<FriendPage> {
  ProviderSubscription<FriendState>? _requestSub;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(friendControllerProvider.notifier).load());
    _requestSub = ref.listenManual<FriendState>(friendControllerProvider, (prev, next) {
      final prevCount = prev?.requests.length ?? 0;
      final nextCount = next.requests.length;
      if (nextCount > prevCount && mounted) {
        final strings = ref.read(stringsProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(strings.t('new_friend_request'))),
        );
      }
    });
  }

  @override
  void dispose() {
    _requestSub?.close();
    super.dispose();
  }

  Future<void> _openAddPage() async {
    if (!mounted) return;
    await context.push('/friends/add');
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final state = ref.watch(friendControllerProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final primaryColor = colorScheme.primary;
    final primaryContainer = colorScheme.primaryContainer;
    Widget buildAvatar(Map<String, dynamic> item, String displayName, {bool fromRequest = false}) {
      final avatarId = int.tryParse(
        '${fromRequest ? (item['from_avatar_media_id'] ?? item['fromAvatarMediaId']) : (item['avatar_media_id'] ?? item['avatarMediaId'])}',
      );
      final url = (avatarId == null || avatarId <= 0)
          ? null
          : '${Env.baseUrl}/media/file/$avatarId/crop';
      if (url != null) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: Image.network(url, width: 44, height: 44, fit: BoxFit.cover),
        );
      }
      final letter = displayName.isNotEmpty ? displayName[0].toUpperCase() : '';
      return Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: primaryContainer,
          borderRadius: BorderRadius.circular(2),
        ),
        alignment: Alignment.center,
        child: letter.isNotEmpty
            ? Text(letter, style: TextStyle(color: primaryColor, fontSize: 16, fontWeight: FontWeight.w600))
            : Icon(Icons.person, color: primaryColor, size: 24),
      );
    }
    
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          strings.t('friends'),
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          color: primaryColor,
          borderRadius: BorderRadius.circular(4),
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).primaryColor.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: IconButton(
          onPressed: _openAddPage,
          icon: const Icon(Icons.person_add_outlined, color: Colors.white),
          tooltip: strings.t('add_friend'),
        ),
      ),
      body: state.loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => ref.read(friendControllerProvider.notifier).load(),
              child: ListView(
                children: [
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      strings.t('friend_requests'),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  if (state.requests.isEmpty)
                    Container(
                      color: Colors.white,
                      padding: const EdgeInsets.all(24),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(
                              Icons.inbox_outlined,
                              size: 48,
                              color: Colors.grey[300],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              strings.t('no_pending_requests'),
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ...state.requests.map((req) {
                    final item = req as Map<String, dynamic>;
                    final requestId = int.tryParse('${item['id'] ?? item['request_id'] ?? item['requestId']}');
                    final fromUser = int.tryParse('${item['from_user_id'] ?? item['fromUserId']}');
                    final fromName = (item['from_user_name'] ??
                            item['fromUserName'] ??
                            item['from_nickname'] ??
                            item['fromNickname'] ??
                            item['from_account'] ??
                            item['fromAccount'] ??
                            '')
                        .toString();
                    return Container(
                      color: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Row(
                        children: [
                          buildAvatar(item, fromName, fromRequest: true),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  fromName.isNotEmpty ? fromName : '${strings.t('user')} $fromUser',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black87,
                                  ),
                                ),
                                Text(
                                  item['created_at']?.toString() ?? '',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          OutlinedButton(
                            onPressed: requestId == null
                                ? null
                                : () async {
                                    await ref.read(friendControllerProvider.notifier).accept(requestId);
                                    if (!mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(strings.t('friend_added'))),
                                    );
                                  },
                            child: Text(strings.t('accept')),
                          ),
                          const SizedBox(width: 8),
                          TextButton(
                            onPressed: fromUser == null
                                ? null
                                : () => ref.read(friendControllerProvider.notifier).block(fromUser),
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.red,
                            ),
                            child: Text(strings.t('block')),
                          ),
                        ],
                      ),
                    );
                  }),
                  Divider(height: 1, color: Theme.of(context).dividerColor),
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      strings.t('friends'),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  ...state.items.map((item) {
                    final m = item as Map<String, dynamic>;
                    final userId = int.tryParse('${m['user_id'] ?? m['userId']}') ?? 0;
                    final userName = (m['user_name'] ??
                            m['userName'] ??
                            m['nickname'] ??
                            m['account'] ??
                            '')
                        .toString();
                    return InkWell(
                      onTap: userId == 0
                          ? null
                          : () async {
                              final convId = await ref
                                  .read(conversationApiProvider)
                                  .createConversation(type: 1, memberIds: [userId]);
                              if (context.mounted) {
                                final params = <String, String>{};
                                if (userId > 0) params['peerId'] = userId.toString();
                                if (userName.isNotEmpty) params['peerName'] = userName;
                                final avatarId = int.tryParse('${m['avatar_media_id'] ?? m['avatarMediaId'] ?? ''}');
                                if (avatarId != null && avatarId > 0) {
                                  params['peerAvatar'] = avatarId.toString();
                                }
                                final uri = Uri(
                                  path: '/chat/$convId',
                                  queryParameters: params.isEmpty ? null : params,
                                );
                                context.push(uri.toString());
                              }
                            },
                      child: Container(
                        color: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        child: Row(
                          children: [
                            buildAvatar(m, userName),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    userName.isNotEmpty ? userName : '${strings.t('user')} $userId',
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  if (m['remark']?.toString().isNotEmpty ?? false)
                                    Text(
                                      m['remark']?.toString() ?? '',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Icon(Icons.chat_bubble_outline, color: Colors.grey[400]),
                            const SizedBox(width: 8),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
    );
  }
}

class FriendAddPage extends ConsumerStatefulWidget {
  const FriendAddPage({super.key});

  @override
  ConsumerState<FriendAddPage> createState() => _FriendAddPageState();
}

class _FriendAddPageState extends ConsumerState<FriendAddPage> {
  final TextEditingController _idCtrl = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  int? _myUserId;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadMe();
  }

  @override
  void dispose() {
    _idCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadMe() async {
    try {
      final me = await ref.read(userApiProvider).me();
      final uid = int.tryParse('${me['user_id'] ?? me['userId']}');
      if (mounted) {
        setState(() {
          _myUserId = uid;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  int? _parseUserId(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final uri = Uri.tryParse(trimmed);
    if (uri != null) {
      final idStr = uri.queryParameters['id'];
      final id = int.tryParse(idStr ?? '');
      if (id != null) return id;
    }
    final match = RegExp(r'(\\d+)').firstMatch(trimmed);
    if (match != null) {
      return int.tryParse(match.group(1)!);
    }
    return null;
  }

  Future<void> _sendRequest(int userId) async {
    final strings = ref.read(stringsProvider);
    if (_myUserId != null && userId == _myUserId) {
      _showSnack(strings.t('cannot_add_self'));
      return;
    }
    try {
      await ref.read(friendControllerProvider.notifier).request(userId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings.t('send_request_success'))),
      );
    } catch (e) {
      final msg = _extractErrorMessage(e) ?? strings.t('request_failed');
      _showSnack(msg);
    }
  }

  Future<void> _scanFromGallery() async {
    final strings = ref.read(stringsProvider);
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 95,
      maxWidth: 1600,
      maxHeight: 1600,
    );
    if (file == null) return;
    try {
      final raw = await _decodeQrFromImage(file.path);
      final userId = _parseUserId(raw);
      if (userId == null) {
        _showSnack(strings.t('invalid_qr'));
        return;
      }
      if (_myUserId != null && userId == _myUserId) {
        _showSnack(strings.t('cannot_add_self'));
        return;
      }
      await _sendRequest(userId);
    } catch (_) {
      _showSnack(strings.t('invalid_qr'));
    }
  }

  Future<void> _scanWithCamera() async {
    final result = await context.push<String>('/friends/scan');
    if (!mounted) return;
    if (result == null) return;
    final userId = _parseUserId(result);
    if (userId == null) {
      _showSnack(ref.read(stringsProvider).t('invalid_qr'));
      return;
    }
    if (_myUserId != null && userId == _myUserId) {
      _showSnack(ref.read(stringsProvider).t('cannot_add_self'));
      return;
    }
    await _sendRequest(userId);
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<String?> _decodeQrFromImage(String path) async {
    try {
      final bytes = await File(path).readAsBytes();
      final decoded = img.decodeImage(bytes);
      if (decoded == null) return null;
      final baked = img.bakeOrientation(decoded);
      img.Image image = baked;
      if (image.width > 1600) {
        image = img.copyResize(image, width: 1600);
      } else if (image.width < 600) {
        image = img.copyResize(image, width: 600);
      }
      final pixels = Int32List(image.width * image.height);
      var i = 0;
      for (var y = 0; y < image.height; y++) {
        for (var x = 0; x < image.width; x++) {
          final pixel = image.getPixel(x, y);
          final r = pixel.r.toInt();
          final g = pixel.g.toInt();
          final b = pixel.b.toInt();
          pixels[i++] = (0xff << 24) | (r << 16) | (g << 8) | b;
        }
      }
      final source = RGBLuminanceSource(image.width, image.height, pixels);
      final reader = QRCodeReader();
      try {
        final bitmap = BinaryBitmap(HybridBinarizer(source));
        final result = reader.decode(bitmap);
        return result.text;
      } catch (_) {
        final bitmap = BinaryBitmap(GlobalHistogramBinarizer(source));
        final result = reader.decode(bitmap);
        return result.text;
      }
    } catch (_) {
      return null;
    }
  }

  String? _extractErrorMessage(Object e) {
    if (e is DioException) {
      final data = e.response?.data;
      if (data is Map<String, dynamic>) {
        final msg = data['message']?.toString();
        if (msg != null && msg.isNotEmpty) return msg;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final primaryColor = colorScheme.primary;
    final primaryContainer = colorScheme.primaryContainer;

    return Scaffold(
      appBar: AppBar(title: Text(strings.t('add_friend'))),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(strings.t('my_qr'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 12),
                if (_myUserId != null)
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 2)),
                        ],
                      ),
                      child: QrImageView(
                        data: 'chatapp://friend?id=$_myUserId',
                        size: 180,
                        backgroundColor: Colors.white,
                      ),
                    ),
                  ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _scanWithCamera,
                        icon: const Icon(Icons.qr_code_scanner),
                        label: Text(strings.t('scan_qr')),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _scanFromGallery,
                        icon: const Icon(Icons.photo_library_outlined),
                        label: Text(strings.t('scan_from_gallery')),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(strings.t('add_by_id'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    color: primaryContainer,
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: TextField(
                    controller: _idCtrl,
                    decoration: InputDecoration(
                      hintText: strings.t('enter_user_id'),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      hintStyle: TextStyle(color: Colors.grey[500]),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () async {
                    final id = int.tryParse(_idCtrl.text.trim());
                    if (id == null) {
                      _showSnack(strings.t('enter_user_id'));
                      return;
                    }
                    if (_myUserId != null && id == _myUserId) {
                      _showSnack(strings.t('cannot_add_self'));
                      return;
                    }
                    await _sendRequest(id);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(strings.t('send')),
                ),
              ],
            ),
    );
  }
}

class FriendQrScanPage extends ConsumerStatefulWidget {
  const FriendQrScanPage({super.key});

  @override
  ConsumerState<FriendQrScanPage> createState() => _FriendQrScanPageState();
}

class _FriendQrScanPageState extends ConsumerState<FriendQrScanPage> {
  final GlobalKey _qrKey = GlobalKey(debugLabel: 'QR');
  QRViewController? _controller;
  bool _handled = false;

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  void reassemble() {
    super.reassemble();
    _controller?.pauseCamera();
    _controller?.resumeCamera();
  }

  void _onQRViewCreated(QRViewController controller) {
    _controller = controller;
    controller.scannedDataStream.listen((scanData) {
      if (_handled) return;
      final code = scanData.code;
      if (code == null || code.isEmpty) return;
      _handled = true;
      _controller?.pauseCamera();
      context.pop(code);
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(strings.t('scan_qr'))),
      body: QRView(
        key: _qrKey,
        onQRViewCreated: _onQRViewCreated,
        onPermissionSet: (ctrl, granted) {
          if (!granted && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(strings.t('camera_permission_denied'))),
            );
            context.pop();
          }
        },
        overlay: QrScannerOverlayShape(
          borderColor: Theme.of(context).colorScheme.primary,
          borderRadius: 8,
          borderLength: 24,
          borderWidth: 6,
          cutOutSize: 240,
        ),
      ),
    );
  }
}
