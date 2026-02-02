import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/providers.dart';

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  bool _loading = true;
  List<dynamic> _conversations = [];
  List<dynamic> _friends = [];
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final conv = await ref.read(conversationApiProvider).listConversations();
    final friends = await ref.read(friendApiProvider).list();
    setState(() {
      _conversations = conv;
      _friends = friends;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final query = _query.trim();
    final convFiltered = _conversations.where((e) {
      if (query.isEmpty) return true;
      final m = e as Map<String, dynamic>;
      final last = (m['last_message_text'] ?? m['lastMessageText'] ?? '').toString();
      final groupId = (m['group_id'] ?? m['groupId'] ?? '').toString();
      return last.contains(query) || groupId.contains(query);
    }).toList();
    final groups = convFiltered.where((e) => (e['type'] as int? ?? 1) == 2).toList();
    final chats = convFiltered.where((e) => (e['type'] as int? ?? 1) == 1).toList();
    final friendsFiltered = _friends.where((e) {
      if (query.isEmpty) return true;
      final m = e as Map<String, dynamic>;
      final uid = (m['user_id'] ?? '').toString();
      return uid.contains(query);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: Text(strings.t('search'))),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: strings.t('search_hint'),
                        prefixIcon: const Icon(Icons.search),
                        border: const OutlineInputBorder(),
                      ),
                      onChanged: (v) => setState(() => _query = v),
                    ),
                  ),
                  _sectionTitle(strings.t('conversations')),
                  ...chats.map((item) {
                    final id = item['id'];
                    return ListTile(
                      title: Text('${strings.t('chat')} $id'),
                      subtitle: Text((item['last_message_text'] ?? item['lastMessageText'] ?? '').toString()),
                      onTap: () => context.push('/chat/$id'),
                    );
                  }),
                  if (chats.isEmpty) _emptyItem(strings.t('no_conversations')),
                  _sectionTitle(strings.t('groups')),
                  ...groups.map((item) {
                    final convId = item['id'];
                    final groupId = item['group_id'] ?? item['groupId'];
                    return ListTile(
                      title: Text('${strings.t('group')} $groupId'),
                      subtitle: Text('${strings.t('conversation')} $convId'),
                      onTap: () => context.push('/chat/$convId?group=$groupId'),
                    );
                  }),
                  if (groups.isEmpty) _emptyItem(strings.t('no_groups')),
                  _sectionTitle(strings.t('friends')),
                  ...friendsFiltered.map((item) {
                    final userId = item['user_id'];
                    return ListTile(
                      title: Text('${strings.t('user')} $userId'),
                      onTap: () async {
                        final convId = await ref
                            .read(conversationApiProvider)
                            .createConversation(type: 1, memberIds: [int.parse('$userId')]);
                        if (context.mounted) {
                          context.push('/chat/$convId');
                        }
                      },
                    );
                  }),
                  if (friendsFiltered.isEmpty) _emptyItem(strings.t('no_friends')),
                ],
              ),
            ),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }

  Widget _emptyItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Text(text, style: const TextStyle(color: Colors.grey)),
    );
  }
}
