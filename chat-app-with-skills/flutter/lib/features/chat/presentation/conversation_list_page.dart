import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'conversation_controller.dart';
import '../../../core/providers.dart';
import '../../../core/widgets/ws_status_banner.dart';

class ConversationListPage extends ConsumerStatefulWidget {
  const ConversationListPage({super.key});

  @override
  ConsumerState<ConversationListPage> createState() => _ConversationListPageState();
}

class _ConversationListPageState extends ConsumerState<ConversationListPage> {
  String _query = '';
  
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(conversationControllerProvider.notifier).load());
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final state = ref.watch(conversationControllerProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final primaryColor = colorScheme.primary;
    final primaryContainer = colorScheme.primaryContainer;
    final items = state.items.where((e) {
      if (_query.isEmpty) return true;
      final m = e as Map<String, dynamic>;
      final title = (m['group_id'] ?? m['groupId'] ?? '').toString();
      final lastText = (m['last_message_text'] ?? m['lastMessageText'] ?? '').toString();
      return title.contains(_query) || lastText.contains(_query);
    }).toList();
    
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          strings.t('conversations'),
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => context.push('/search'),
            icon: const Icon(Icons.search_outlined),
            tooltip: strings.t('search'),
          ),
        ],
      ),
      body: state.loading
          ? const Center(child: CircularProgressIndicator())
          : state.error != null
              ? Center(child: Text(state.error!))
              : RefreshIndicator(
                  onRefresh: () => ref.read(conversationControllerProvider.notifier).load(),
                  child: Column(
                    children: [
                      const WsStatusBanner(),
                      Container(
                        color: Colors.white,
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                        child: Container(
                          decoration: BoxDecoration(
                            color: primaryContainer,
                            borderRadius: BorderRadius.circular(2),
                          ),
                          child: TextField(
                            decoration: InputDecoration(
                              hintText: strings.t('search_conversations'),
                              prefixIcon: Icon(Icons.search, color: Theme.of(context).primaryColor),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                              hintStyle: TextStyle(color: Colors.grey[500]),
                            ),
                            onChanged: (val) => setState(() => _query = val.trim()),
                          ),
                        ),
                      ),
                      Expanded(
                        child: items.isEmpty
                            ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.chat_bubble_outline,
                                      size: 64,
                                      color: Colors.grey[300],
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      strings.t('no_conversations'),
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.grey[500],
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : ListView.separated(
                                padding: const EdgeInsets.symmetric(vertical: 4),
                                itemCount: items.length,
                                separatorBuilder: (_, __) => Divider(height: 1, color: Theme.of(context).dividerColor),
                                itemBuilder: (context, index) {
                                  final item = items[index] as Map<String, dynamic>;
                                  final id = item['id'].toString();
                                  final type = item['type'] as int? ?? 1;
                                  final groupId = item['group_id'] as int? ?? item['groupId'] as int?;
                                  final unread = item['unread'] as int? ?? 0;
                                  final lastText = item['last_message_text'] ?? item['lastMessageText'] ?? '';
                                  return InkWell(
                                    onTap: () {
                                      if (type == 2 && groupId != null) {
                                        context.push('/chat/$id?group=$groupId');
                                      } else {
                                        context.push('/chat/$id');
                                      }
                                    },
                                    child: Container(
                                      color: Colors.white,
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                      child: Row(
                                        children: [
                                          Stack(
                                            children: [
                                              Container(
                                                width: 48,
                                                height: 48,
                                                decoration: BoxDecoration(
                                                  color: type == 2 ? primaryColor.withOpacity(0.1) : Colors.grey[100],
                                                  borderRadius: BorderRadius.circular(2),
                                                ),
                                                child: Icon(
                                                  type == 2 ? Icons.groups : Icons.person,
                                                  color: primaryColor,
                                                  size: 24,
                                                ),
                                              ),
                                              if (unread > 0)
                                                Positioned(
                                                  right: -4,
                                                  top: -4,
                                                  child: Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                    decoration: BoxDecoration(
                                                      color: Colors.red,
                                                      borderRadius: BorderRadius.circular(8),
                                                    ),
                                                    child: Text(
                                                      unread > 99 ? '99+' : '$unread',
                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 10,
                                                        fontWeight: FontWeight.w600,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                            ],
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  type == 2 && groupId != null
                                                      ? '${strings.t('group')} $groupId'
                                                      : '${strings.t('chat')} $id',
                                                  style: const TextStyle(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w500,
                                                    color: Colors.black87,
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  lastText.toString(),
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    color: Colors.grey[600],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          if (type == 2 && groupId != null)
                                            IconButton(
                                              icon: const Icon(Icons.info_outline),
                                              onPressed: () => context.push('/groups/$groupId'),
                                              color: Colors.grey[600],
                                            ),
                                          const SizedBox(width: 8),
                                          Icon(
                                            Icons.chevron_right,
                                            color: Colors.grey[400],
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
    );
  }
}
