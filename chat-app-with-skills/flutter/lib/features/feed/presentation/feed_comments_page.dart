import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers.dart';

class FeedCommentsPage extends ConsumerStatefulWidget {
  final int postId;
  const FeedCommentsPage({super.key, required this.postId});

  @override
  ConsumerState<FeedCommentsPage> createState() => _FeedCommentsPageState();
}

class _FeedCommentsPageState extends ConsumerState<FeedCommentsPage> {
  List<dynamic> _comments = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final api = ref.read(feedApiProvider);
    final list = await api.listComments(widget.postId);
    setState(() {
      _comments = list;
      _loading = false;
    });
  }

  Future<void> _addComment() async {
    final strings = ref.read(stringsProvider);
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(strings.t('comment')),
          content: TextField(controller: ctrl, decoration: InputDecoration(hintText: strings.t('say_something'))),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: Text(strings.t('cancel'))),
            TextButton(onPressed: () => Navigator.pop(context, true), child: Text(strings.t('send'))),
          ],
        );
      },
    );
    if (ok == true && ctrl.text.trim().isNotEmpty) {
      await ref.read(feedApiProvider).comment(widget.postId, ctrl.text.trim());
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    return Scaffold(
      appBar: AppBar(title: Text('${strings.t('comments')} ${widget.postId}')),
      floatingActionButton: FloatingActionButton(
        onPressed: _addComment,
        child: const Icon(Icons.add_comment),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView.separated(
                itemCount: _comments.isEmpty ? 1 : _comments.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  if (_comments.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.all(24),
                      child: Center(child: Text(strings.t('no_comments'))),
                    );
                  }
                  final c = _comments[index] as Map<String, dynamic>;
                  return ListTile(
                    title: Text(c['content']?.toString() ?? ''),
                    subtitle: Text('${strings.t('user')}: ${c['user_name'] ?? c['userName'] ?? c['user_id'] ?? c['userId'] ?? ''}'),
                  );
                },
              ),
            ),
    );
  }
}
