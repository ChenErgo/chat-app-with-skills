import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers.dart';

class GroupMembersPage extends ConsumerStatefulWidget {
  final int groupId;
  const GroupMembersPage({super.key, required this.groupId});

  @override
  ConsumerState<GroupMembersPage> createState() => _GroupMembersPageState();
}

class _GroupMembersPageState extends ConsumerState<GroupMembersPage> {
  List<dynamic> _members = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final api = ref.read(groupApiProvider);
    final list = await api.listMembers(widget.groupId);
    setState(() {
      _members = list;
      _loading = false;
    });
  }

  Future<void> _addMember() async {
    final strings = ref.read(stringsProvider);
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(strings.t('add_member')),
          content: TextField(
            controller: ctrl,
            decoration: InputDecoration(hintText: strings.t('user_id_hint')),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: Text(strings.t('cancel'))),
            TextButton(onPressed: () => Navigator.pop(context, true), child: Text(strings.t('add'))),
          ],
        );
      },
    );
    if (ok == true) {
      final id = int.tryParse(ctrl.text.trim());
      if (id == null) return;
      await ref.read(groupApiProvider).addMembers(widget.groupId, [id]);
      await _load();
    }
  }

  Future<void> _removeMember(int userId) async {
    final strings = ref.read(stringsProvider);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.t('remove_member')),
        content: Text(strings.f('remove_member_confirm', {'user': '$userId'})),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(strings.t('cancel'))),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(strings.t('remove'))),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(groupApiProvider).removeMember(widget.groupId, userId);
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    return Scaffold(
      appBar: AppBar(title: Text('${strings.t('group')} ${widget.groupId} ${strings.t('members')}')),
      floatingActionButton: FloatingActionButton(
        onPressed: _addMember,
        child: const Icon(Icons.person_add),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView.separated(
                itemCount: _members.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final item = _members[index] as Map<String, dynamic>;
                  final userId = item['user_id'] as int? ?? 0;
                  return ListTile(
                    title: Text('${strings.t('user')} $userId'),
                    subtitle: Text('${strings.t('role')}: ${item['role'] ?? 0}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.remove_circle_outline),
                      onPressed: (userId == 0 || (item['role'] ?? 0) == 1) ? null : () => _removeMember(userId),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
