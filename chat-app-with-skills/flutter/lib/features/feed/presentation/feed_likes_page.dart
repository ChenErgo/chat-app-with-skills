import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers.dart';

class FeedLikesPage extends ConsumerStatefulWidget {
  final int postId;
  const FeedLikesPage({super.key, required this.postId});

  @override
  ConsumerState<FeedLikesPage> createState() => _FeedLikesPageState();
}

class _FeedLikesPageState extends ConsumerState<FeedLikesPage> {
  List<dynamic> _likes = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final api = ref.read(feedApiProvider);
    final list = await api.listLikes(widget.postId);
    setState(() {
      _likes = list;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    return Scaffold(
      appBar: AppBar(title: Text('${strings.t('likes')} ${widget.postId}')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView.separated(
                itemCount: _likes.isEmpty ? 1 : _likes.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  if (_likes.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.all(24),
                      child: Center(child: Text(strings.t('no_likes'))),
                    );
                  }
                  final c = _likes[index] as Map<String, dynamic>;
                  return ListTile(
                    title: Text('${strings.t('user')}: ${c['user_id']}'),
                    subtitle: Text(c['created_at']?.toString() ?? ''),
                  );
                },
              ),
            ),
    );
  }
}
