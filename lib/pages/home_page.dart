import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:tito_groups/helper/helper_function.dart';
import 'package:tito_groups/models/group.dart';
import 'package:tito_groups/pages/auth/login_page.dart';
import 'package:tito_groups/pages/chat_page.dart';
import 'package:tito_groups/pages/profile_page.dart';
import 'package:tito_groups/pages/search_page.dart';
import 'package:tito_groups/service/database_service.dart';
import 'package:tito_groups/shared/validators.dart';
import 'package:tito_groups/widgets/group_tile.dart';
import 'package:tito_groups/widgets/widgets.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _db = DatabaseService();
  String _userName = '';

  @override
  void initState() {
    super.initState();
    HelperFunctions.getUserName().then((v) {
      if (mounted) setState(() => _userName = v ?? '');
    });
  }

  Future<void> _createGroup(String uid) async {
    final formKey = GlobalKey<FormState>();
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create a group'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            decoration: textInputDecoration.copyWith(hintText: 'Group name'),
            validator: Validators.groupName,
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(ctx, controller.text.trim());
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name == null) return;
    try {
      await _db.createGroup(name, uid, _userName);
      if (mounted) showSnackBar(context, 'Group created');
    } catch (e) {
      if (mounted) showSnackBar(context, 'Could not create group');
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const LoginPage();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Groups'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Search',
            onPressed: () => nextScreen(context, const SearchPage()),
          ),
          IconButton(
            icon: const Icon(Icons.person),
            tooltip: 'Profile',
            onPressed: () => nextScreen(context, const ProfilePage()),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Create group',
        onPressed: () => _createGroup(user.uid),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<Group>>(
        stream: _db.userGroups(user.uid),
        builder: (context, snap) {
          if (snap.hasError) {
            return const Center(child: Text('Could not load groups'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final groups = snap.data!;
          if (groups.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'You have not joined any groups yet.\nTap + to create one, or use search to join one.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          return ListView.separated(
            itemCount: groups.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final g = groups[i];
              return GroupTile(
                group: g,
                unread: g.isUnreadFor(user.uid),
                onTap: () => nextScreen(
                    context, ChatPage(groupId: g.id, groupName: g.name)),
              );
            },
          );
        },
      ),
    );
  }
}
