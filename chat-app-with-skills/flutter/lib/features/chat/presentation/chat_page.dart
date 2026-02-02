import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/services.dart';
import '../../../core/config/env.dart';
import '../../../core/widgets/ws_status_banner.dart';
import 'chat_controller.dart';
import '../../../core/providers.dart';
import '../../../core/localization/app_localizations.dart';

class ChatPage extends ConsumerStatefulWidget {
  final String conversationId;
  final String? groupId;
  final int? messageId;
  final int? peerUserId;
  final String? peerName;
  final int? peerAvatarId;

  const ChatPage({
    super.key,
    required this.conversationId,
    this.groupId,
    this.messageId,
    this.peerUserId,
    this.peerName,
    this.peerAvatarId,
  });

  @override
  ConsumerState<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends ConsumerState<ChatPage> {
  final _inputCtrl = TextEditingController();
  final _picker = ImagePicker();
  final ScrollController _scrollCtrl = ScrollController();
  int? _highlightMessageId;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final controller = ref.read(chatControllerProvider(widget.conversationId).notifier);
      await controller.load();
      if (widget.messageId != null) {
        final idx = await controller.locateMessage(widget.messageId!);
        if (idx != null) {
          _highlightMessageId = widget.messageId;
          await Future.delayed(const Duration(milliseconds: 100));
          _scrollToIndex(idx + 1);
          setState(() {});
          Future.delayed(const Duration(seconds: 3), () {
            if (mounted) {
              setState(() => _highlightMessageId = null);
            }
          });
        }
      }
    });
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final state = ref.watch(chatControllerProvider(widget.conversationId));
    final colorScheme = Theme.of(context).colorScheme;
    final primaryColor = colorScheme.primary;
    final primaryContainer = colorScheme.primaryContainer;
    final isMeColor = primaryColor;
    final otherColor = const Color(0xFFF5F5F5);
    final title = widget.groupId != null
        ? '${strings.t('group')} ${widget.groupId}'
        : (widget.peerName != null && widget.peerName!.isNotEmpty
            ? widget.peerName!
            : '${strings.t('chat')} ${widget.conversationId}');
    
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(2),
              ),
              child: _headerAvatar(primaryColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    state.loading ? strings.t('loading') : strings.t('online'),
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          if (widget.groupId != null)
            IconButton(
              icon: const Icon(Icons.info_outline),
              onPressed: () => context.push('/groups/${widget.groupId}'),
            ),
        ],
      ),
      body: Column(
        children: [
          const WsStatusBanner(),
          Expanded(
            child: state.loading
                ? const Center(child: CircularProgressIndicator())
                : state.error != null
                    ? Center(child: Text(state.error!))
                    : RefreshIndicator(
                        onRefresh: () => ref.read(chatControllerProvider(widget.conversationId).notifier).sync(),
                        child: ListView.builder(
                          controller: _scrollCtrl,
                          reverse: false,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          itemCount: state.items.length + 1,
                          itemBuilder: (context, index) {
                            if (index == 0) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                child: Center(
                                  child: TextButton.icon(
                                    onPressed: state.loadingMore
                                        ? null
                                        : () => ref.read(chatControllerProvider(widget.conversationId).notifier).loadMore(),
                                    icon: state.loadingMore
                                        ? const SizedBox(
                                            width: 14,
                                            height: 14,
                                            child: CircularProgressIndicator(strokeWidth: 2),
                                          )
                                        : const Icon(Icons.expand_more, size: 18),
                                    label: Text(
                                      state.loadingMore ? strings.t('loading') : strings.t('load_more'),
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  ),
                                ),
                              );
                            }
                            final item = state.items[index - 1] as Map<String, dynamic>;
                            final senderId = item['sender_id'];
                            final isMe = senderId?.toString() == 'me' ||
                                (state.currentUserId != null && senderId == state.currentUserId);
                            final status = item['status']?.toString();
                            final statusText = _statusText(status, strings);
                            final recalled = item['status']?.toString() == 'recalled' || item['status'] == 2;
                            final type = item['type'] is int ? item['type'] as int : int.tryParse('${item['type']}') ?? 1;
                            final media = item['media'] as Map<String, dynamic>?;
                            final content = recalled ? strings.t('message_recalled') : item['content']?.toString() ?? '';
                            final mediaUrl = _resolveMediaUrl(media);
                            final tsText = _formatTime(item['created_at']?.toString());
                            final senderName = isMe
                                ? strings.t('me')
                                : (item['sender_name']?.toString() ??
                                    (senderId == null ? strings.t('user') : '${strings.t('user')} $senderId'));
                            final avatarUrl = _resolveAvatarUrl(item['sender_avatar_id']);
                            final msgId = item['msg_id'] ?? item['message_id'] ?? item['id'];
                            final clientMsgId = item['client_msg_id']?.toString();
                            final isHighlight = _highlightMessageId != null && '$msgId' == '$_highlightMessageId';
                            
                            return Dismissible(
                              key: ValueKey(msgId ?? clientMsgId ?? index),
                              direction: DismissDirection.endToStart,
                              confirmDismiss: (_) async {
                                return await showDialog<bool>(
                                      context: context,
                                      builder: (context) => Dialog(
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
                                        child: Padding(
                                          padding: const EdgeInsets.all(20),
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(Icons.delete_outline, size: 48, color: Colors.red[400]),
                                              const SizedBox(height: 16),
                                              Text(
                                                strings.t('delete_local_message'),
                                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                                              ),
                                              const SizedBox(height: 8),
                                              Text(
                                                strings.t('delete_local_message_desc'),
                                                style: TextStyle(color: Colors.grey[600]),
                                              ),
                                              const SizedBox(height: 24),
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: OutlinedButton(
                                                      onPressed: () => Navigator.pop(context, false),
                                                      child: Text(strings.t('cancel')),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 12),
                                                  Expanded(
                                                    child: ElevatedButton(
                                                      onPressed: () => Navigator.pop(context, true),
                                                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                                                      child: Text(strings.t('delete')),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ) ??
                                    false;
                              },
                              onDismissed: (_) async {
                                final id = int.tryParse('$msgId');
                                if (id != null) {
                                  await ref
                                      .read(chatControllerProvider(widget.conversationId).notifier)
                                      .deleteLocalById(id);
                                } else if (clientMsgId != null) {
                                  await ref
                                      .read(chatControllerProvider(widget.conversationId).notifier)
                                      .deleteLocalByClientId(clientMsgId);
                                }
                              },
                              background: Container(
                                color: Colors.red,
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                alignment: Alignment.centerRight,
                                child: const Icon(Icons.delete_outline, color: Colors.white),
                              ),
                              child: GestureDetector(
                                onLongPress: () {
                                  final id = int.tryParse('$msgId');
                                  if (recalled) return;
                                  final canCopy = type == 1 && content.isNotEmpty;
                                  if (!isMe && !canCopy) return;
                                  _showMessageActions(
                                    context,
                                    messageId: id,
                                    clientMsgId: clientMsgId,
                                    isMe: isMe,
                                    type: type,
                                    content: content,
                                    status: status,
                                  );
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                                  child: Column(
                                    crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                                    children: [
                                      if (!isMe) ...[
                                        Row(
                                          children: [
                                            _avatar(context, avatarUrl, senderName),
                                            const SizedBox(width: 8),
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  senderName,
                                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.black87),
                                                ),
                                                if (tsText != null)
                                                  Text(
                                                    tsText,
                                                    style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                                                  ),
                                              ],
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                      ],
                                      Row(
                                        mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          if (isMe) ...[
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.end,
                                              children: [
                                                if (tsText != null)
                                                  Text(
                                                    tsText,
                                                    style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                                                  ),
                                                const SizedBox(height: 4),
                                              ],
                                            ),
                                            const SizedBox(width: 8),
                                            _avatar(context, avatarUrl, senderName),
                                            const SizedBox(width: 8),
                                          ],
                                          Flexible(
                                            child: Container(
                                              constraints: const BoxConstraints(minWidth: 60),
                                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                              decoration: BoxDecoration(
                                                color: isMe ? isMeColor : otherColor,
                                                border: isHighlight
                                                    ? Border.all(color: Colors.orange, width: 2)
                                                    : null,
                                                borderRadius: BorderRadius.circular(4),
                                              ),
                                              child: type == 2 && !recalled
                                                  ? GestureDetector(
                                                      onTap: mediaUrl == null
                                                          ? null
                                                          : () => showDialog(
                                                                context: context,
                                                                builder: (_) => Dialog(
                                                                  child: Padding(
                                                                    padding: const EdgeInsets.all(8),
                                                                    child: Image.network(mediaUrl),
                                                                  ),
                                                                ),
                                                              ),
                                                      child: mediaUrl == null
                                                          ? Row(
                                                              children: [
                                                                const Icon(Icons.broken_image, size: 32),
                                                                const SizedBox(width: 8),
                                                                Text(strings.t('image_placeholder')),
                                                              ],
                                                            )
                                                          : ClipRRect(
                                                              borderRadius: BorderRadius.circular(2),
                                                              child: Image.network(mediaUrl, width: 180, fit: BoxFit.cover),
                                                            ),
                                                    )
                                                  : Text(
                                                      content,
                                                      style: TextStyle(
                                                        fontSize: 15,
                                                        color: isMe ? Colors.white : Colors.black87,
                                                      ),
                                                    ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      if (isMe && statusText != null)
                                        Padding(
                                          padding: const EdgeInsets.only(top: 4),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                statusText,
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  color: status == 'failed' ? Colors.red : Colors.grey[600],
                                                ),
                                              ),
                                              if (status == 'failed') ...[
                                                const SizedBox(width: 4),
                                                GestureDetector(
                                                  onTap: clientMsgId == null
                                                      ? null
                                                      : () => ref
                                                          .read(chatControllerProvider(widget.conversationId).notifier)
                                                          .resendMessage(clientMsgId),
                                                  child: Container(
                                                    padding: const EdgeInsets.all(4),
                                                    child: const Icon(Icons.refresh, size: 14),
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: primaryContainer,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: IconButton(
                    onPressed: () async {
                      final strings = ref.read(stringsProvider);
                      try {
                        final file = await _picker.pickImage(source: ImageSource.gallery);
                        if (file == null) return;
                        await ref.read(chatControllerProvider(widget.conversationId).notifier).sendImage(file.path);
                      } on PlatformException catch (e) {
                        _showSnack(e.message ?? strings.t('photo_access_denied'));
                      } catch (_) {
                        _showSnack(strings.t('pick_image_failed'));
                      }
                    },
                    icon: const Icon(Icons.image_outlined),
                    color: primaryColor,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: primaryContainer,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: TextField(
                      controller: _inputCtrl,
                      decoration: InputDecoration(
                        hintText: strings.t('message_hint'),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        hintStyle: TextStyle(color: Colors.grey[500]),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  decoration: BoxDecoration(
                    color: primaryColor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: IconButton(
                    onPressed: () {
                      final text = _inputCtrl.text.trim();
                      if (text.isEmpty) return;
                      ref.read(chatControllerProvider(widget.conversationId).notifier).sendMessage(text);
                      _inputCtrl.clear();
                    },
                    icon: const Icon(Icons.send_outlined, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String? _resolveMediaUrl(Map<String, dynamic>? media) {
    if (media == null) return null;
    final url = (media['thumb_url'] ?? media['thumbUrl'] ?? media['crop_url'] ?? media['cropUrl'] ?? media['original_url'] ?? media['originalUrl'])
        ?.toString();
    if (url == null || url.isEmpty) return null;
    if (url.startsWith('http')) return url;
    return '${Env.baseUrl}$url';
  }

  String? _resolveAvatarUrl(dynamic mediaId) {
    final id = int.tryParse('$mediaId');
    if (id == null || id <= 0) return null;
    return '${Env.baseUrl}/media/file/$id/crop';
  }

  Widget _avatar(BuildContext context, String? url, String name) {
    final colorScheme = Theme.of(context).colorScheme;
    final primaryColor = colorScheme.primary;
    final primaryContainer = colorScheme.primaryContainer;
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: url == null ? primaryContainer : null,
        borderRadius: BorderRadius.circular(2),
      ),
      child: url == null 
          ? Center(
              child: Text(
                name.isNotEmpty ? name[0].toUpperCase() : '?',
                style: TextStyle(
                  color: primaryColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            )
          : ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: Image.network(url, fit: BoxFit.cover),
            ),
    );
  }


  Widget _headerAvatar(Color primaryColor) {
    if (widget.groupId != null) {
      return Icon(Icons.groups, color: primaryColor, size: 20);
    }
    final avatarUrl = _resolveAvatarUrl(widget.peerAvatarId);
    if (avatarUrl != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(2),
        child: Image.network(avatarUrl, fit: BoxFit.cover),
      );
    }
    return Icon(Icons.person, color: primaryColor, size: 20);
  }

  String? _statusText(String? status, AppStrings strings) {
    if (status == null) return null;
    switch (status) {
      case 'sending':
        return strings.t('status_sending');
      case 'sent':
        return strings.t('status_sent');
      case 'delivered':
        return strings.t('status_delivered');
      case 'read':
        return strings.t('status_read');
      case 'failed':
        return strings.t('status_failed');
      case 'recalled':
        return strings.t('status_recalled');
      default:
        return status;
    }
  }

  void _scrollToIndex(int index) {
    final offset = (index * 80).toDouble();
    if (!_scrollCtrl.hasClients) return;
    final target = offset.clamp(0.0, _scrollCtrl.position.maxScrollExtent).toDouble();
    _scrollCtrl.animateTo(
      target,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  String? _formatTime(String? iso) {
    if (iso == null || iso.isEmpty) return null;
    try {
      final dt = DateTime.parse(iso);
      final h = dt.hour.toString().padLeft(2, '0');
      final m = dt.minute.toString().padLeft(2, '0');
      return '$h:$m';
    } catch (_) {
      return null;
    }
  }

  Future<void> _showMessageActions(
    BuildContext context, {
    required int? messageId,
    required String? clientMsgId,
    required bool isMe,
    required int type,
    required String content,
    required String? status,
  }) async {
    final strings = ref.read(stringsProvider);
    final canCopy = type == 1 && content.isNotEmpty;
    final canRecall = isMe && messageId != null;
    final canResend = isMe && status == 'failed' && clientMsgId != null;
    final ok = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (canCopy)
                  ListTile(
                    leading: const Icon(Icons.copy_outlined),
                    title: Text(strings.t('copy')),
                    onTap: () => Navigator.pop(context, 'copy'),
                  ),
                  const Divider(height: 1),
                if (canRecall)
                  ListTile(
                    leading: const Icon(Icons.undo_outlined),
                    title: Text(strings.t('recall_message')),
                    onTap: () => Navigator.pop(context, 'recall'),
                  ),
                  if (canRecall) const Divider(height: 1),
                if (canResend)
                  ListTile(
                    leading: const Icon(Icons.refresh_outlined),
                    title: Text(strings.t('resend')),
                    onTap: () => Navigator.pop(context, 'resend'),
                  ),
                  if (canResend) const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.close),
                  title: Text(strings.t('cancel')),
                  onTap: () => Navigator.pop(context, 'cancel'),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (ok == 'copy') {
      await Clipboard.setData(ClipboardData(text: content));
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(strings.t('copied'))));
      }
    } else if (ok == 'recall' && messageId != null) {
      final success = await ref
          .read(chatControllerProvider(widget.conversationId).notifier)
          .recallMessage(messageId);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? strings.t('message_recalled') : strings.t('recall_failed')),
          ),
        );
      }
    } else if (ok == 'resend' && clientMsgId != null) {
      await ref
          .read(chatControllerProvider(widget.conversationId).notifier)
          .resendMessage(clientMsgId);
    }
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }
}
