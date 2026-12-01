import 'package:flutter/material.dart';
import 'package:tito_groups/pages/auth/login_page.dart';
import 'package:tito_groups/service/auth_service.dart';
import 'package:tito_groups/widgets/widgets.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Groupie'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Log out',
            onPressed: () async {
              await AuthService().signOut();
              if (context.mounted) {
                nextScreenReplace(context, const LoginPage());
              }
            },
          ),
        ],
      ),
      body: const Center(child: Text('HomePage')),
    );
  }
}
