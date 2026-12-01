import 'package:flutter/material.dart';
import 'package:tito_groups/helper/helper_function.dart';
import 'package:tito_groups/pages/auth/login_page.dart';
import 'package:tito_groups/service/auth_service.dart';
import 'package:tito_groups/shared/constants.dart';
import 'package:tito_groups/widgets/widgets.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String _name = '';
  String _email = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final n = await HelperFunctions.getUserName();
    final e = await HelperFunctions.getUserEmail();
    if (!mounted) return;
    setState(() {
      _name = n ?? '';
      _email = e ?? '';
    });
  }

  Future<void> _logout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log out'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Log out')),
        ],
      ),
    );
    if (ok != true) return;
    await AuthService().signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginPage()), (r) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            CircleAvatar(
              radius: 48,
              backgroundColor: Themed.primaryColor,
              child: Text(_name.isEmpty ? '?' : _name[0].toUpperCase(),
                  style: const TextStyle(fontSize: 40, color: Colors.white)),
            ),
            sizedBox20,
            ListTile(
                leading: const Icon(Icons.person),
                title: const Text('Full name'),
                subtitle: Text(_name)),
            ListTile(
                leading: const Icon(Icons.email),
                title: const Text('Email'),
                subtitle: Text(_email)),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.logout),
                label: const Text('Log out'),
                onPressed: _logout,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
