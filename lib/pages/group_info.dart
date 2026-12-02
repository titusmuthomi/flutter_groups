import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:tito_groups/models/group.dart';
import 'package:tito_groups/pages/home_page.dart';
import 'package:tito_groups/service/database_service.dart';
import 'package:tito_groups/shared/constants.dart';
import 'package:tito_groups/widgets/widgets.dart';

class GroupInfo extends StatelessWidget {
  final String groupId;

  GroupInfo({super.key, required this.groupId});

  final _db = DatabaseService();
  final String _uid = FirebaseAuth.instance.currentUser?.uid ?? '';

  Future<void> _confirmLeave(BuildContext context, Group group) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Leave group'),
        content: Text('Are you sure you want to leave "${group.name}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Leave')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await _db.leaveGroup(group.id, _uid);
      if (context.mounted) {
        Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const HomePage()),
            (route) => false);
      }
    } catch (e) {
      if (context.mounted) showSnackBar(context, 'Could not leave group');
    }
  }

  Future<bool> _ask(BuildContext context, String title, String body) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Confirm')),
        ],
      ),
    );
    return ok == true;
  }

  Future<void> _confirmRemove(
      BuildContext context, Group group, String uid) async {
    final name = group.memberNames[uid] ?? 'this member';
    if (!await _ask(context, 'Remove member', 'Remove $name from the group?')) {
      return;
    }
    try {
      await _db.removeMember(group.id, uid);
    } catch (e) {
      if (context.mounted) showSnackBar(context, 'Could not remove member');
    }
  }

  Future<void> _confirmDelete(BuildContext context, Group group) async {
    if (!await _ask(context, 'Delete group',
        'Delete "${group.name}" and all its messages for everyone?')) {
      return;
    }
    try {
      await _db.deleteGroup(group.id);
      if (context.mounted) {
        Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const HomePage()),
            (route) => false);
      }
    } catch (e) {
      if (context.mounted) showSnackBar(context, 'Could not delete group');
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Group?>(
      stream: _db.watchGroup(groupId),
      builder: (context, snap) {
        final group = snap.data;
        return Scaffold(
          appBar: AppBar(title: const Text('Group info')),
          body: group == null
              ? Center(
                  child: snap.connectionState == ConnectionState.waiting
                      ? const CircularProgressIndicator()
                      : const Text('This group no longer exists.'))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Themed.primaryColor,
                          child: Text(group.initial,
                              style: const TextStyle(color: Colors.white)),
                        ),
                        title: Text(group.name),
                        subtitle: Text('Admin: ${group.adminName}'),
                      ),
                    ),
                    sizedBox10,
                    Text('${group.memberCount} members',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    for (final e in group.memberNames.entries)
                      ListTile(
                        leading: const Icon(Icons.person),
                        title: Text(e.value.isEmpty ? 'Unknown' : e.value),
                        subtitle: e.key == group.adminId
                            ? const Text('Admin')
                            : null,
                        trailing: e.key == _uid
                            ? const Text('You')
                            : (group.isAdmin(_uid)
                                ? IconButton(
                                    icon: const Icon(Icons.person_remove),
                                    tooltip: 'Remove member',
                                    onPressed: () =>
                                        _confirmRemove(context, group, e.key),
                                  )
                                : null),
                      ),
                    sizedBox20,
                    if (group.hasMember(_uid))
                      OutlinedButton.icon(
                        icon: const Icon(Icons.exit_to_app),
                        label: const Text('Leave group'),
                        onPressed: () => _confirmLeave(context, group),
                      ),
                    if (group.isAdmin(_uid))
                      TextButton.icon(
                        icon: const Icon(Icons.delete_forever),
                        label: const Text('Delete group'),
                        onPressed: () => _confirmDelete(context, group),
                      ),
                  ],
                ),
        );
      },
    );
  }
}
