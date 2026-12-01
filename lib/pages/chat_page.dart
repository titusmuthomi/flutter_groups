import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:tito_groups/helper/helper_function.dart';
import 'package:tito_groups/models/group.dart';
import 'package:tito_groups/pages/group_info.dart';
import 'package:tito_groups/service/database_service.dart';
import 'package:tito_groups/widgets/message_tile.dart';
import 'package:tito_groups/widgets/widgets.dart';

class ChatPage extends StatefulWidget {
  final String groupId;
  final String groupName;

  const ChatPage({super.key, required this.groupId, required this.groupName});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _db = DatabaseService();
  final _controller = TextEditingController();
  final String _uid = FirebaseAuth.instance.currentUser?.uid ?? '';
  String _userName = '';
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    HelperFunctions.getUserName().then((v) {
      if (mounted) setState(() => _userName = v ?? '');
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      await _db.sendMessage(widget.groupId, _uid, _userName, text);
      _controller.clear();
    } catch (e) {
      if (mounted) showSnackBar(context, 'Could not send message');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Group?>(
      stream: _db.watchGroup(widget.groupId),
      builder: (context, snap) {
        final group = snap.data;
        // The group was deleted, or the user is no longer a member.
        if (snap.connectionState != ConnectionState.waiting &&
            (snap.hasData || snap.connectionState == ConnectionState.active) &&
            (group == null || !group.hasMember(_uid))) {
          return Scaffold(
            appBar: AppBar(title: Text(widget.groupName)),
            body: const Center(child: Text('You are not a member of this group.')),
          );
        }
        return Scaffold(
          appBar: AppBar(
            title: Text(group?.name ?? widget.groupName),
            actions: [
              IconButton(
                icon: const Icon(Icons.info_outline),
                tooltip: 'Group info',
                onPressed: () => nextScreen(
                    context, GroupInfo(groupId: widget.groupId)),
              ),
            ],
          ),
          body: Column(
            children: [
              Expanded(child: _messages()),
              _inputBar(),
            ],
          ),
        );
      },
    );
  }

  Widget _messages() {
    return StreamBuilder<List<ChatMessage>>(
      stream: _db.messages(widget.groupId),
      builder: (context, snap) {
        if (snap.hasError) {
          return const Center(child: Text('Could not load messages'));
        }
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final msgs = snap.data!;
        if (msgs.isEmpty) {
          return const Center(child: Text('No messages yet. Say hello!'));
        }
        return ListView.builder(
          reverse: true,
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: msgs.length,
          itemBuilder: (_, i) =>
              MessageTile(message: msgs[i], mine: msgs[i].isMine(_uid)),
        );
      },
    );
  }

  Widget _inputBar() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 8, 8),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                textCapitalization: TextCapitalization.sentences,
                minLines: 1,
                maxLines: 4,
                decoration: textInputDecoration.copyWith(
                    hintText: 'Send a message...',
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8)),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.send),
              color: Theme.of(context).primaryColor,
              onPressed: _sending ? null : _send,
            ),
          ],
        ),
      ),
    );
  }
}
