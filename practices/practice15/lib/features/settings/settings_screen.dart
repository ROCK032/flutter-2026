import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import '../../core/env.dart';
import '../auth/auth_model.dart';
import '../users/users_model.dart';
import '../users/widgets/user_city_filter.dart';
import 'settings_model.dart';
import '../profile/profile_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _signingOut = false;
  bool _changingHost = false;
  Future<void> _signOut() async {
    if (_signingOut) return;

    final auth = context.read<AuthModel>();
    setState(() => _signingOut = true);

    try {
      await auth.logout();
    } catch (_) {
      if (!mounted) return;

      setState(() => _signingOut = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sign-out failed. Please try again.')),
      );
      return;
    }

    if (!mounted) return;
    Navigator.of(context)
        .popUntil((route) => route.isFirst); // закрывает экраны поверх первого
  }

  Future<void> _editHost(SettingsModel settings) async {
    final formKey = GlobalKey<FormState>();
    var host = settings.hostOverride ?? '';
    final selected = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Developer: API host'),
        content: Form(
          key: formKey,
          child: TextFormField(
            initialValue: host,
            autofocus: true,
            autocorrect: false,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(
              labelText: 'HTTPS host',
              hintText: Env.host,
              helperText: 'Leave blank to use the build host.',
            ),
            onChanged: (value) => host = value.trim(),
            validator: (value) {
              final input = (value ?? '').trim();
              if (input.isEmpty) return null;
              final uri = Uri.tryParse('https://$input');
              if (uri == null ||
                  uri.host.isEmpty ||
                  uri.authority != input.toLowerCase() ||
                  uri.userInfo.isNotEmpty ||
                  uri.path.isNotEmpty ||
                  uri.hasQuery ||
                  uri.hasFragment ||
                  uri.port <= 0 ||
                  uri.port > 65535) {
                return 'Enter a host, with an optional port.';
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState?.validate() == true) {
                Navigator.pop(dialogContext, host.toLowerCase());
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (!mounted || selected == null) return;

    setState(() => _changingHost = true);
    final users = context.read<UsersModel>();
    try {
      await settings.setHostOverride(selected.isEmpty ? null : selected);
      if (!mounted) return;
      await users.load();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not apply the API host.')),
      );
    } finally {
      if (mounted) setState(() => _changingHost = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final users = context.watch<UsersModel>();
    final selectedCity = settings.city;

    final cities = <String>{
      ?selectedCity,
      for (final user in users.items)
        if (user.address.city.isNotEmpty) user.address.city,
    }.toList()..sort();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Profile'),
            onTap: () async {
              await Navigator.of(context).push<void>(
                MaterialPageRoute<void>(builder: (_) => const ProfileScreen()),
              );
            },
          ),
          SwitchListTile(
            title: const Text('Dark mode'),
            value: settings.dark,
            onChanged: (value) async {
              await settings.setDark(value);
            },
          ),
          UserCityFilter(
            cities: cities,
            selectedCity: selectedCity,
            onChanged: settings.setCity,
          ),
          if (kDebugMode)
            ListTile(
              leading: const Icon(Icons.dns_outlined),
              title: const Text('Developer: API host'),
              subtitle: Text(settings.hostOverride ?? Env.host),
              onTap: _changingHost ? null : () => _editHost(settings),
            ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            onTap: () => Navigator.of(context).push<void>(
              MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: Text(_signingOut ? 'Signing out…' : 'Sign out'),
            onTap: _signingOut ? null : _signOut,
          ),
        ],
      ),
    );
  }
}

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  late final Future<PackageInfo> _info = PackageInfo.fromPlatform();

  @override
  Widget build(BuildContext context) {
    final override = context.watch<SettingsModel>().hostOverride;
    const mode = kReleaseMode
        ? 'release'
        : (kProfileMode ? 'profile' : 'debug');
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          FutureBuilder<PackageInfo>(
            future: _info,
            builder: (context, snapshot) {
              final info = snapshot.data;
              if (info != null) {
                return ListTile(
                  title: Text('Version ${info.version} (${info.buildNumber})'),
                );
              }
              return ListTile(
                title: Text(
                  snapshot.hasError
                      ? 'Version unavailable'
                      : 'Loading version…',
                ),
              );
            },
          ),
          const ListTile(title: Text('Build mode'), subtitle: Text(mode)),
          const ListTile(title: Text('Environment'), subtitle: Text(Env.name)),
          const ListTile(
            title: Text('Build API host'),
            subtitle: Text(Env.host),
          ),
          if (override != null && override != Env.host)
            ListTile(
              title: const Text('Developer override'),
              subtitle: Text(override),
            ),
          ListTile(
            title: const Text('Open-source licenses'),
            onTap: () =>
                showLicensePage(context: context, applicationName: 'Users'),
          ),
        ],
      ),
    );
  }
}
