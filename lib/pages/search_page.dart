import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:tito_groups/helper/helper_function.dart';
import 'package:tito_groups/models/group.dart';
import 'package:tito_groups/pages/chat_page.dart';
import 'package:tito_groups/service/database_service.dart';
import 'package:tito_groups/widgets/group_tile.dart';
import 'package:tito_groups/widgets/widgets.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _db = DatabaseService();
  final _controller = TextEditingController();
  final String _uid = FirebaseAuth.instance.currentUser?.uid ?? '';
  String _userName = '';
  List<Group> _results = [];
  bool _loading = false;
  bool _searched = false;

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

  Future<void> _search() async {
    if (_controller.text.trim().isEmpty) return;
    setState(() => _loading = true);
    try {
      final r = await _db.searchGroups(_controller.text);
      if (!mounted) return;
      setState(() {
        _results = r;
        _searched = true;
      });
    } catch (e) {
      if (mounted) showSnackBar(context, 'Search failed');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _join(Group g) async {
    try {
      await _db.joinGroup(g.id, _uid, _userName);
      if (!mounted) return;
      showSnackBar(context, 'Joined "${g.name}"');
      nextScreenReplace(context, ChatPage(groupId: g.id, groupName: g.name));
    } catch (e) {
      if (mounted) showSnackBar(context, 'Could not join group');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search groups')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _search(),
              decoration: textInputDecoration.copyWith(
                hintText: 'Search groups...',
                suffixIcon: IconButton(
                    icon: const Icon(Icons.search), onPressed: _search),
              ),
            ),
          ),
          if (_loading) const LinearProgressIndicator(),
          Expanded(child: _body()),
        ],
      ),
    );
  }

  Widget _body() {
    if (!_searched) {
      return const Center(child: Text('Type a group name to search'));
    }
    if (_results.isEmpty) {
      return const Center(child: Text('No groups found'));
    }
    return ListView.builder(
      itemCount: _results.length,
      itemBuilder: (_, i) {
        final g = _results[i];
        final joined = g.hasMember(_uid);
        return GroupTile(
          group: g,
          showRecent: false,
          onTap: () => joined
              ? nextScreen(context, ChatPage(groupId: g.id, groupName: g.name))
              : _join(g),
          trailing: joined
              ? const Chip(label: Text('Joined'))
              : ElevatedButton(
                  onPressed: () => _join(g), child: const Text('Join')),
        );
      },
    );
  }
}
