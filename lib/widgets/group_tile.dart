import 'package:flutter/material.dart';
import 'package:tito_groups/models/group.dart';
import 'package:tito_groups/shared/constants.dart';

class GroupTile extends StatelessWidget {
  final Group group;
  final VoidCallback onTap;
  final Widget? trailing;
  final bool showRecent;

  const GroupTile({
    super.key,
    required this.group,
    required this.onTap,
    this.trailing,
    this.showRecent = true,
  });

  @override
  Widget build(BuildContext context) {
    String subtitle;
    if (showRecent && group.recentMessage.isNotEmpty) {
      subtitle = '${group.recentMessageSender}: ${group.recentMessage}';
    } else if (showRecent) {
      subtitle = 'No messages yet';
    } else {
      subtitle = 'Admin: ${group.adminName} · ${group.memberCount} members';
    }
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: Themed.primaryColor,
        child: Text(group.initial, style: const TextStyle(color: Colors.white)),
      ),
      title: Text(group.name, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: trailing ??
          (showRecent
              ? Text(formatTime(group.recentMessageTime),
                  style: const TextStyle(fontSize: 12, color: Colors.grey))
              : null),
    );
  }
}
