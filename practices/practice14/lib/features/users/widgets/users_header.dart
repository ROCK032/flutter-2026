import 'package:flutter/material.dart';

class UsersHeader extends StatelessWidget implements PreferredSizeWidget {
  const UsersHeader({
    super.key,
    required this.onCreate,
    required this.onSettings,
  });

  final VoidCallback? onCreate;
  final VoidCallback onSettings;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) => AppBar(
    title: const Text('Users'),
    actions: [
      IconButton(
        tooltip: 'New user',
        icon: const Icon(Icons.person_add),
        onPressed: onCreate,
      ),
      IconButton(
        tooltip: 'Settings',
        icon: const Icon(Icons.settings),
        onPressed: onSettings,
      ),
    ],
  );
}
