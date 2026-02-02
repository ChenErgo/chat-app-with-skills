import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers.dart';
import 'package:go_router/go_router.dart';

class GroupDetailPage extends ConsumerStatefulWidget {
  final int groupId;
  const GroupDetailPage({super.key, required this.groupId});

  @override
  ConsumerState<GroupDetailPage> createState() => _GroupDetailPageState();
}

class _GroupDetailPageState extends ConsumerState<GroupDetailPage> {
  Map<String, dynamic>? _group;
  bool _loading = true;
  int? _currentUserId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final api = ref.read(groupApiProvider);
    final g = await api.getGroup(widget.groupId);
    final me = await ref.read(userApiProvider).me();
    setState(() {
      _group = g;
      _currentUserId = int.tryParse('${me['user_id'] ?? me['userId']}');
      _loading = false;
    });
  }

  Future<void> _editGroup() async {
    if (_group == null) return;
    final strings = ref.read(stringsProvider);
    final nameCtrl = TextEditingController(text: _group?['name']?.toString() ?? '');
    final noticeCtrl = TextEditingController(text: _group?['notice']?.toString() ?? '');
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.t('edit_group')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: InputDecoration(labelText: strings.t('name'))),
            TextField(controller: noticeCtrl, decoration: InputDecoration(labelText: strings.t('notice'))),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(strings.t('cancel'))),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(strings.t('save'))),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(groupApiProvider).updateGroup(
            widget.groupId,
            name: nameCtrl.text.trim(),
            notice: noticeCtrl.text.trim(),
          );
      await _load();
    }
  }

  Future<void> _addMember() async {
    final strings = ref.read(stringsProvider);
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.t('add_member')),
        content: TextField(
          controller: ctrl,
          decoration: InputDecoration(hintText: strings.t('user_id_hint')),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(strings.t('cancel'))),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(strings.t('add'))),
        ],
      ),
    );
    if (ok == true) {
      final id = int.tryParse(ctrl.text.trim());
      if (id == null) return;
      await ref.read(groupApiProvider).addMembers(widget.groupId, [id]);
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    return Scaffold(
      appBar: AppBar(title: Text('${strings.t('group')} ${widget.groupId}')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _group == null
              ? Center(child: Text(strings.t('group_not_found')))
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${strings.t('name')}: ${_group?['name'] ?? ''}'),
                      const SizedBox(height: 8),
                      Text('${strings.t('owner')}: ${_group?['owner_id'] ?? ''}'),
                      const SizedBox(height: 8),
                      Text('${strings.t('notice')}: ${_group?['notice'] ?? ''}'),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          ElevatedButton(
                            onPressed: () => context.push('/groups/${widget.groupId}/members'),
                            child: Text(strings.t('view_members')),
                          ),
                          const SizedBox(width: 12),
                          if (_currentUserId != null && _group?['owner_id'] == _currentUserId)
                            ElevatedButton(
                              onPressed: _editGroup,
                              child: Text(strings.t('edit')),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (_currentUserId != null && _group?['owner_id'] == _currentUserId)
                        ElevatedButton(
                          onPressed: _addMember,
                          child: Text(strings.t('add_member')),
                        ),
                    ],
                  ),
                ),
    );
  }
}
