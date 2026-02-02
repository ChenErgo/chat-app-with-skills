import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/services.dart';
import '../../../core/providers.dart';
import '../../../core/config/env.dart';
import 'feed_controller.dart';

class FeedPage extends ConsumerStatefulWidget {
  const FeedPage({super.key});

  @override
  ConsumerState<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends ConsumerState<FeedPage> {
  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(feedControllerProvider.notifier).load(refresh: true));
  }

  Future<void> _showCreateDialog() async {
    if (!mounted) return;
    context.push('/feed/create');
  }

  Future<List<XFile>> _pickImages() async {
    final strings = ref.read(stringsProvider);
    try {
      final picked = await _picker.pickMultiImage();
      if (picked.length > 18) {
        _showSnack(strings.f('max_images', {'count': '18'}));
        return picked.take(18).toList();
      }
      return picked;
    } on PlatformException catch (e) {
      _showSnack(e.message ?? strings.t('photo_access_denied'));
      return [];
    } catch (_) {
      _showSnack(strings.t('pick_images_failed'));
      return [];
    }
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final state = ref.watch(feedControllerProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final primaryColor = colorScheme.primary;
    final primaryContainer = colorScheme.primaryContainer;
    
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          strings.t('feed'),
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _showCreateDialog,
            icon: const Icon(Icons.add),
            tooltip: strings.t('new_post'),
          ),
        ],
      ),
      body: state.loading
          ? const Center(child: CircularProgressIndicator())
          : state.error != null
              ? Center(child: Text(state.error!))
              : RefreshIndicator(
                  onRefresh: () => ref.read(feedControllerProvider.notifier).load(refresh: true),
                  child: state.items.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.feed_outlined,
                                size: 64,
                                color: Colors.grey[300],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                strings.t('no_posts'),
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          itemCount: state.items.length,
                          separatorBuilder: (_, __) => Divider(height: 1, color: Theme.of(context).dividerColor),
                          itemBuilder: (context, index) {
                            final item = state.items[index] as Map<String, dynamic>;
                            final postId = item['post_id'] as int? ?? item['postId'] as int? ?? item['id'] as int? ?? 0;
                            final isMine = state.currentUserId != null && state.currentUserId == item['user_id'];
                            final createdAt = _formatTime(item['created_at']?.toString());
                            final rawName = item['user_name'] ??
                                item['userName'] ??
                                item['sender_nickname'] ??
                                item['senderNickname'] ??
                                item['nickname'] ??
                                item['name'];
                            final userName = (rawName?.toString() ?? '').trim();
                            final displayName = userName.isNotEmpty
                                ? userName
                                : '${strings.t('user')} ${item['user_id'] ?? item['userId'] ?? ''}';
                            final openDetail = postId > 0
                                ? () => context.push('/feed/post/$postId', extra: item)
                                : null;
                            
                            return Container(
                              color: colorScheme.surface,
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  InkWell(
                                    onTap: openDetail,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Container(
                                              width: 40,
                                              height: 40,
                                              decoration: BoxDecoration(
                                                color: Theme.of(context).primaryColor.withOpacity(0.1),
                                                borderRadius: BorderRadius.circular(2),
                                              ),
                                              child: _buildUserAvatar(context, item, displayName),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    displayName,
                                                    style: const TextStyle(
                                                      fontSize: 14,
                                                      fontWeight: FontWeight.w600,
                                                      color: Colors.black87,
                                                    ),
                                                  ),
                                                  if (createdAt != null)
                                                    Text(
                                                      createdAt,
                                                      style: TextStyle(
                                                        fontSize: 12,
                                                        color: Colors.grey[600],
                                                      ),
                                                    ),
                                                ],
                                              ),
                                            ),
                                            if (isMine)
                                              IconButton(
                                                icon: const Icon(Icons.delete_outline),
                                                onPressed: () async {
                                                  if (postId <= 0) return;
                                                  final ok = await showDialog<bool>(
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
                                                              strings.t('delete_post'),
                                                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                                                            ),
                                                            const SizedBox(height: 8),
                                                            Text(
                                                              strings.t('delete_post_confirm'),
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
                                                  );
                                                  if (ok == true) {
                                                    await ref.read(feedControllerProvider.notifier).deletePost(postId);
                                                  }
                                                },
                                                color: Colors.grey[600],
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          item['content']?.toString() ?? '',
                                          style: const TextStyle(
                                            fontSize: 15,
                                            color: Colors.black87,
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        _buildMediaGrid(item, onOpen: openDetail),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Text(
                                        '${strings.t('likes')}: ${item['like_count'] ?? item['likeCount'] ?? 0}',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Text(
                                        '${strings.t('comments')}: ${item['comment_count'] ?? item['commentCount'] ?? 0}',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  const Divider(),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: InkWell(
                                          onTap: openDetail,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(vertical: 8),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                Icon(
                                                  item['liked'] == true ? Icons.thumb_up_alt_rounded : Icons.thumb_up_off_alt_rounded,
                                                  color: item['liked'] == true ? primaryColor : Colors.grey[600],
                                                ),
                                                const SizedBox(width: 6),
                                                Text(
                                                  strings.t('likes'),
                                                  style: TextStyle(
                                                    color: item['liked'] == true ? primaryColor : Colors.grey[600],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                      Container(
                                        width: 1,
                                        height: 24,
                                        color: Theme.of(context).dividerColor,
                                      ),
                                      Expanded(
                                        child: InkWell(
                                          onTap: openDetail,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(vertical: 8),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                Icon(
                                                  Icons.comment_rounded,
                                                  color: Colors.grey[600],
                                                ),
                                                const SizedBox(width: 6),
                                                Text(
                                                  strings.t('comments'),
                                                  style: TextStyle(
                                                    color: Colors.grey[600],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
    );
  }

  Widget _buildMediaGrid(Map<String, dynamic> item, {VoidCallback? onOpen}) {
    final mediaIds = (item['media_ids'] ?? item['mediaIds']) as List<dynamic>? ?? const [];
    if (mediaIds.isEmpty) return const SizedBox.shrink();
    final ids = mediaIds.map((e) => int.tryParse('$e')).where((e) => e != null).cast<int>().toList();
    if (ids.isEmpty) return const SizedBox.shrink();
    final strings = ref.read(stringsProvider);
    final total = ids.length;
    final showCount = total > 9 ? 9 : total;
    final displayIds = ids.take(showCount).toList();
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 4,
        crossAxisSpacing: 4,
      ),
      itemCount: displayIds.length,
      itemBuilder: (context, index) {
        final id = displayIds[index];
        final thumbUrl = '${Env.baseUrl}/media/file/$id/thumb';
        final showMore = total > 9 && index == showCount - 1;
        return GestureDetector(
          onTap: onOpen,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(
                  thumbUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: Colors.grey[200],
                    child: const Icon(Icons.image, color: Colors.grey),
                  ),
                ),
                if (showMore)
                  Container(
                    color: Colors.black.withOpacity(0.45),
                    alignment: Alignment.center,
                    child: Text(
                      strings.t('more'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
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

  Future<_UploadResult> _uploadWithProgress(List<XFile> images) async {
    final total = images.length;
    final progress = ValueNotifier<double>(0);
    final strings = ref.read(stringsProvider);
    final status = ValueNotifier<String>('${strings.t('uploading')} 0/$total');

    if (context.mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          return Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    strings.t('uploading'),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 16),
                  ValueListenableBuilder<double>(
                    valueListenable: progress,
                    builder: (context, value, _) {
                      return Column(
                        children: [
                          LinearProgressIndicator(value: value),
                          const SizedBox(height: 12),
                          ValueListenableBuilder<String>(
                            valueListenable: status,
                            builder: (context, text, __) => Text(text),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      );
    }

    final api = ref.read(mediaApiProvider);
    final mediaIds = <int>[];
    final failed = <XFile>[];
    var done = 0;
    for (final img in images) {
      status.value = '${strings.t('uploading')} ${done + 1}/$total';
      try {
        final res = await api.uploadImage(
          img.path,
          onSendProgress: (sent, totalBytes) {
            if (totalBytes <= 0) return;
            final fileProgress = sent / totalBytes;
            progress.value = ((done + fileProgress) / total).clamp(0, 1);
          },
        );
        final id = int.tryParse('${res['media_id'] ?? res['mediaId']}');
        if (id != null) mediaIds.add(id);
      } catch (_) {
        failed.add(img);
      }
      done += 1;
      progress.value = (done / total).clamp(0, 1);
      status.value = '${strings.t('uploading')} $done/$total';
    }

    if (context.mounted) {
      Navigator.pop(context);
    }
    return _UploadResult(mediaIds: mediaIds, failed: failed);
  }

  Future<bool> _showRetryDialog(int count) async {
    final strings = ref.read(stringsProvider);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.warning_outlined, size: 48, color: Colors.orange[400]),
              const SizedBox(height: 16),
              Text(
                strings.t('upload_failed'),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Text(
                strings.f('images_failed_retry', {'count': '$count'}),
                style: TextStyle(color: Colors.grey[600]),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: Text(strings.t('skip')),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: Text(strings.t('retry')),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    return ok == true;
  }

  Widget _buildUserAvatar(BuildContext context, Map<String, dynamic> item, String displayName) {
    final avatarId = int.tryParse(
      '${item['avatar_media_id'] ?? item['avatarMediaId'] ?? item['sender_avatar_id'] ?? item['senderAvatarId'] ?? item['avatar_id'] ?? item['avatarId'] ?? ''}',
    );
    final avatarUrl = avatarId == null || avatarId <= 0
        ? null
        : '${Env.baseUrl}/media/file/$avatarId/crop';
    
    if (avatarUrl != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(2),
        child: Image.network(avatarUrl, fit: BoxFit.cover),
      );
    }
    
    final fallback = displayName.isNotEmpty ? displayName : '';
    return fallback.isNotEmpty
        ? Text(fallback[0].toUpperCase(), style: const TextStyle(color: Colors.white))
        : const Icon(Icons.person, size: 20, color: Colors.white);
  }
}

class FeedDetailPage extends ConsumerStatefulWidget {
  final int postId;
  final Map<String, dynamic>? item;
  const FeedDetailPage({super.key, required this.postId, this.item});

  @override
  ConsumerState<FeedDetailPage> createState() => _FeedDetailPageState();
}

class _FeedDetailPageState extends ConsumerState<FeedDetailPage> {
  Map<String, dynamic>? _item;
  bool _loading = true;
  List<dynamic> _comments = [];
  List<dynamic> _likes = [];
  final TextEditingController _commentCtrl = TextEditingController();
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    if (widget.item != null) {
      _item = Map<String, dynamic>.from(widget.item!);
      _loading = false;
      _loadMeta();
    } else {
      _load();
    }
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final api = ref.read(feedApiProvider);
      final data = await api.getPost(widget.postId);
      final comments = await api.listComments(widget.postId);
      final likes = await api.listLikes(widget.postId);
      if (mounted) {
        setState(() {
          _item = data;
          _comments = comments;
          _likes = likes;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _loadMeta() async {
    try {
      final api = ref.read(feedApiProvider);
      final comments = await api.listComments(widget.postId);
      final likes = await api.listLikes(widget.postId);
      if (mounted) {
        setState(() {
          _comments = comments;
          _likes = likes;
          if (_item != null) {
            _item!['comment_count'] = _comments.length;
            _item!['like_count'] = _likes.length;
          }
        });
      }
    } catch (_) {}
  }

  Future<void> _toggleLike() async {
    final item = _item;
    if (item == null) return;
    final api = ref.read(feedApiProvider);
    final liked = item['liked'] == true;
    try {
      if (liked) {
        await api.unlike(widget.postId);
      } else {
        await api.like(widget.postId);
      }
      final count = item['like_count'] ?? item['likeCount'] ?? 0;
      final newCount = liked ? (count - 1) : (count + 1);
      setState(() {
        item['liked'] = !liked;
        item['like_count'] = newCount;
      });
      await _loadMeta();
    } catch (_) {}
  }

  Future<void> _sendComment() async {
    if (_sending) return;
    final text = _commentCtrl.text.trim();
    if (text.isEmpty) return;
    setState(() => _sending = true);
    try {
      await ref.read(feedApiProvider).comment(widget.postId, text);
      _commentCtrl.clear();
      await _loadMeta();
    } catch (_) {}
    if (mounted) {
      setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final primaryColor = colorScheme.primary;

    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: Text(strings.t('feed'))),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final item = _item;
    if (item == null) {
      return Scaffold(
        appBar: AppBar(title: Text(strings.t('feed'))),
        body: Center(child: Text(strings.t('error_unknown'))),
      );
    }

    final rawName = item['user_name'] ??
        item['userName'] ??
        item['sender_nickname'] ??
        item['senderNickname'] ??
        item['nickname'] ??
        item['name'];
    final userName = (rawName?.toString() ?? '').trim();
    final displayName = userName.isNotEmpty
        ? userName
        : '${strings.t('user')} ${item['user_id'] ?? item['userId'] ?? ''}';
    final avatarId = int.tryParse(
      '${item['avatar_media_id'] ?? item['avatarMediaId'] ?? item['sender_avatar_id'] ?? item['senderAvatarId'] ?? item['avatar_id'] ?? item['avatarId'] ?? ''}',
    );
    final avatarUrl = avatarId == null || avatarId <= 0
        ? null
        : '${Env.baseUrl}/media/file/$avatarId/crop';
    final createdAt = item['created_at']?.toString();
    final mediaIds = (item['media_ids'] ?? item['mediaIds']) as List<dynamic>? ?? const [];
    final ids = mediaIds.map((e) => int.tryParse('$e')).where((e) => e != null).cast<int>().toList();

    return Scaffold(
      appBar: AppBar(title: Text(strings.t('feed'))),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: avatarUrl == null
                      ? Center(child: Text(displayName.isNotEmpty ? displayName[0].toUpperCase() : '?'))
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(2),
                          child: Image.network(avatarUrl, fit: BoxFit.cover),
                        ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87),
                    ),
                    if (createdAt != null)
                      Text(
                        createdAt,
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              item['content']?.toString() ?? '',
              style: const TextStyle(fontSize: 15, color: Colors.black87),
            ),
            const SizedBox(height: 12),
            _buildDetailMediaGrid(context, ids),
            const SizedBox(height: 16),
            Row(
              children: [
                InkWell(
                  onTap: _toggleLike,
                  child: Row(
                    children: [
                      Icon(
                        item['liked'] == true ? Icons.thumb_up_alt_rounded : Icons.thumb_up_off_alt_rounded,
                        color: item['liked'] == true ? primaryColor : Colors.grey[600],
                        size: 20,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${strings.t('likes')}: ${item['like_count'] ?? item['likeCount'] ?? 0}',
                        style: TextStyle(fontSize: 13, color: item['liked'] == true ? primaryColor : Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Row(
                  children: [
                    const Icon(Icons.comment_rounded, size: 20, color: Colors.grey),
                    const SizedBox(width: 6),
                    Text(
                      '${strings.t('comments')}: ${item['comment_count'] ?? item['commentCount'] ?? _comments.length}',
                      style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_likes.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(strings.t('likes'), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _likes.map((e) {
                      final m = e as Map<String, dynamic>;
                      final uid = m['user_id'] ?? m['userId'] ?? '';
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text('${strings.t('user')} $uid', style: TextStyle(color: primaryColor, fontSize: 12)),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(strings.t('comments'), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                if (_comments.isEmpty)
                  Text(strings.t('no_comments'), style: TextStyle(color: Colors.grey[600])),
                ..._comments.map((e) {
                  final m = e as Map<String, dynamic>;
                  final name = m['user_name'] ?? m['userName'] ?? m['user_id'] ?? m['userId'] ?? '';
                  final content = m['content']?.toString() ?? '';
                  final createdAt = m['created_at']?.toString() ?? '';
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            name.toString().isNotEmpty ? name.toString()[0].toUpperCase() : '?',
                            style: TextStyle(color: primaryColor, fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('$name', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 2),
                              Text(content, style: const TextStyle(fontSize: 13)),
                              if (createdAt.isNotEmpty)
                                Text(createdAt, style: TextStyle(fontSize: 11, color: Colors.grey[600])),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(2),
                        ),
                        child: TextField(
                          controller: _commentCtrl,
                          decoration: InputDecoration(
                            hintText: strings.t('comment'),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            hintStyle: TextStyle(color: Colors.grey[500]),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: _sending ? null : _sendComment,
                      icon: Icon(Icons.send_rounded, color: primaryColor),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailMediaGrid(BuildContext context, List<int> ids) {
    if (ids.isEmpty) return const SizedBox.shrink();
    final strings = ref.read(stringsProvider);
    final total = ids.length;
    final maxCount = 18;
    final showCount = total > maxCount ? maxCount : total;
    final displayIds = ids.take(showCount).toList();
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 4,
        crossAxisSpacing: 4,
      ),
      itemCount: displayIds.length,
      itemBuilder: (context, index) {
        final id = displayIds[index];
        final thumbUrl = '${Env.baseUrl}/media/file/$id/thumb';
        final originalUrl = '${Env.baseUrl}/media/file/$id/orig';
        final showMore = total > maxCount && index == showCount - 1;
        return GestureDetector(
          onTap: () => showDialog(
            context: context,
            builder: (_) => Dialog(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Image.network(originalUrl),
              ),
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(
                  thumbUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: Colors.grey[200],
                    child: const Icon(Icons.image, color: Colors.grey),
                  ),
                ),
                if (showMore)
                  Container(
                    color: Colors.black.withOpacity(0.45),
                    alignment: Alignment.center,
                    child: Text(
                      strings.t('more'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class FeedCreatePage extends ConsumerStatefulWidget {
  const FeedCreatePage({super.key});

  @override
  ConsumerState<FeedCreatePage> createState() => _FeedCreatePageState();
}

class _FeedCreatePageState extends ConsumerState<FeedCreatePage> {
  final _picker = ImagePicker();
  final _contentCtrl = TextEditingController();
  final List<XFile> _images = [];
  bool _posting = false;

  @override
  void dispose() {
    _contentCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_posting) return;
    final content = _contentCtrl.text.trim();
    if (content.isEmpty && _images.isEmpty) {
      _showSnack(ref.read(stringsProvider).t('say_something'));
      return;
    }
    setState(() => _posting = true);
    final mediaIds = <int>[];
    var pending = List<XFile>.from(_images);
    while (pending.isNotEmpty) {
      final result = await _uploadWithProgress(pending);
      mediaIds.addAll(result.mediaIds);
      pending = result.failed;
      if (pending.isNotEmpty) {
        final retry = await _showRetryDialog(pending.length);
        if (!retry) break;
      }
    }
    if (content.isNotEmpty || mediaIds.isNotEmpty) {
      if (mediaIds.isEmpty) {
        await ref.read(feedControllerProvider.notifier).createPost(content);
      } else {
        await ref.read(feedControllerProvider.notifier).createPostWithMedia(content, mediaIds);
      }
    }
    if (mounted) {
      setState(() => _posting = false);
      if (context.canPop()) {
        context.pop(true);
      } else {
        context.go('/feed');
      }
    }
  }

  Future<List<XFile>> _pickImages() async {
    final strings = ref.read(stringsProvider);
    try {
      final picked = await _picker.pickMultiImage();
      if (picked.length > 18) {
        _showSnack(strings.f('max_images', {'count': '18'}));
        return picked.take(18).toList();
      }
      return picked;
    } on PlatformException catch (e) {
      _showSnack(e.message ?? strings.t('photo_access_denied'));
      return [];
    } catch (_) {
      _showSnack(strings.t('pick_images_failed'));
      return [];
    }
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<_UploadResult> _uploadWithProgress(List<XFile> images) async {
    final total = images.length;
    final progress = ValueNotifier<double>(0);
    final strings = ref.read(stringsProvider);
    final status = ValueNotifier<String>('${strings.t('uploading')} 0/$total');

    if (context.mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          return Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    strings.t('uploading'),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 16),
                  ValueListenableBuilder<double>(
                    valueListenable: progress,
                    builder: (context, value, _) {
                      return Column(
                        children: [
                          LinearProgressIndicator(value: value),
                          const SizedBox(height: 12),
                          ValueListenableBuilder<String>(
                            valueListenable: status,
                            builder: (context, text, __) => Text(text),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      );
    }

    final api = ref.read(mediaApiProvider);
    final mediaIds = <int>[];
    final failed = <XFile>[];
    var done = 0;
    for (final img in images) {
      status.value = '${strings.t('uploading')} ${done + 1}/$total';
      try {
        final res = await api.uploadImage(
          img.path,
          onSendProgress: (sent, totalBytes) {
            if (totalBytes <= 0) return;
            final fileProgress = sent / totalBytes;
            progress.value = ((done + fileProgress) / total).clamp(0, 1);
          },
        );
        final id = int.tryParse('${res['media_id'] ?? res['mediaId']}');
        if (id != null) mediaIds.add(id);
      } catch (_) {
        failed.add(img);
      }
      done += 1;
      progress.value = (done / total).clamp(0, 1);
      status.value = '${strings.t('uploading')} $done/$total';
    }

    if (context.mounted) {
      Navigator.pop(context);
    }
    return _UploadResult(mediaIds: mediaIds, failed: failed);
  }

  Future<bool> _showRetryDialog(int count) async {
    final strings = ref.read(stringsProvider);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.warning_outlined, size: 48, color: Colors.orange[400]),
              const SizedBox(height: 16),
              Text(
                strings.t('upload_failed'),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Text(
                strings.f('images_failed_retry', {'count': '$count'}),
                style: TextStyle(color: Colors.grey[600]),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: Text(strings.t('skip')),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: Text(strings.t('retry')),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    return ok == true;
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final primaryColor = colorScheme.primary;
    final primaryContainer = colorScheme.primaryContainer;

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.t('new_post')),
        actions: [
          TextButton(
            onPressed: _posting ? null : _submit,
            child: Text(strings.t('post')),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              decoration: BoxDecoration(
                color: primaryContainer,
                borderRadius: BorderRadius.circular(2),
              ),
              child: TextField(
                controller: _contentCtrl,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: strings.t('say_something'),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.all(12),
                  hintStyle: TextStyle(color: Colors.grey[500]),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: () async {
                final picked = await _pickImages();
                if (picked.isNotEmpty) {
                  setState(() {
                    _images
                      ..clear()
                      ..addAll(picked);
                  });
                }
              },
              icon: Icon(Icons.image_outlined, color: primaryColor),
              label: Text(strings.t('pick_images'), style: TextStyle(color: primaryColor)),
            ),
            if (_images.isNotEmpty)
              SizedBox(
                height: 84,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _images.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: Image.file(
                        File(_images[index].path),
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 80,
                          height: 80,
                          color: Colors.grey[200],
                          child: const Icon(Icons.image, color: Colors.grey),
                        ),
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _posting ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              child: Text(strings.t('post')),
            ),
          ],
        ),
      ),
    );
  }
}

class _UploadResult {
  final List<int> mediaIds;
  final List<XFile> failed;
  _UploadResult({required this.mediaIds, required this.failed});
}
