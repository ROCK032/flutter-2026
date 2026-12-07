import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/env.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  late final Future<PackageInfo> _info = PackageInfo.fromPlatform();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('About')),
    body: ListView(
      children: [
        FutureBuilder<PackageInfo>(
          future: _info,
          builder: (context, snapshot) {
            final info = snapshot.data;
            return ListTile(
              title: const Text('Version'),
              subtitle: Text(
                info == null
                    ? 'Unavailable'
                    : '${info.version} (${info.buildNumber})',
              ),
            );
          },
        ),
        const ListTile(
          title: Text('Build mode'),
          subtitle: Text(
            kReleaseMode
                ? 'Release'
                : kProfileMode
                ? 'Profile'
                : 'Debug',
          ),
        ),
        const ListTile(title: Text('Environment'), subtitle: Text(Env.name)),
        const ListTile(
          title: Text('Catalogue host'),
          subtitle: Text(Env.catalogueHost),
        ),
        ListTile(
          title: const Text('Shelf host'),
          subtitle: Text(
            Env.useFakes
                ? 'Offline demo'
                : Uri.tryParse(Env.shelfUrl)?.host.nonEmpty ?? 'Setup required',
          ),
        ),
        ListTile(
          title: const Text('Open-source licenses'),
          onTap: () => showLicensePage(
            context: context,
            applicationName: 'Reading Tracker',
          ),
        ),
      ],
    ),
  );
}

extension on String {
  String? get nonEmpty => isEmpty ? null : this;
}
