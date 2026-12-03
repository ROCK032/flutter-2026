import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../core/storage/secure_store.dart';
import 'user.dart';
import 'widgets/user_contact_details.dart';

class UserDetailScreen extends StatelessWidget {
  const UserDetailScreen({super.key, required this.user});

  // Список передаёт выбранный объект User целиком, и карточка читает его поля.
  final User user;

  @override
  Widget build(BuildContext context) {
    final address = user.address;
    return Scaffold(
      appBar: AppBar(title: Text(user.name)),
      body: ListView(
        children: [
          ListTile(title: const Text('ID'), subtitle: Text('${user.id}')),
          ListTile(
            title: const Text('Username'),
            subtitle: Text(user.username),
          ),
          UserContactDetails(user: user),
          ListTile(
            title: const Text('Address'),
            subtitle: Text(
              '${address.street}, ${address.suite}\n'
              '${address.city}, ${address.zipcode}',
            ),
            isThreeLine: true,
          ),
          ListTile(
            title: const Text('Coordinates'),
            subtitle: Text('${address.geo.lat}, ${address.geo.lng}'),
          ),
          ListTile(
            title: const Text('Company'),
            subtitle: Text('${user.company.name}\n${user.company.catchPhrase}'),
            isThreeLine: true,
          ),
          ListTile(
            title: const Text('Business'),
            subtitle: Text(user.companyBs),
          ),
          if (kDebugMode)
            ListTile(
              leading: const Icon(Icons.copy),
              title: const Text('Copy token to clipboard'),
              onTap: () async {
                final token = await const SecureStore().readToken();
                if (token == null || !context.mounted) return;

                await Clipboard.setData(ClipboardData(text: token));
                if (!context.mounted) return;

                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('Token copied')));
              },
            ),
        ],
      ),
    );
  }
}
