import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../user.dart';

class UserContactDetails extends StatelessWidget {
  const UserContactDetails({super.key, required this.user});

  final User user;

  Future<void> _openLink(BuildContext context, Uri uri) async {
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on PlatformException {
      // The platform can report a failed launch as an exception.
    }

    if (opened || !context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('No app can open this')));
  }

  Uri? get _websiteUri {
    final website = user.website?.trim() ?? '';
    if (website.isEmpty) return null;

    final uri = Uri.tryParse(
      website.contains('://') ? website : 'https://$website',
    );
    if (uri == null ||
        uri.host.isEmpty ||
        (!uri.isScheme('https') && !uri.isScheme('http'))) {
      return null;
    }

    return uri.replace(scheme: 'https');
  }

  @override
  Widget build(BuildContext context) {
    final websiteUri = _websiteUri;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          title: const Text('Email'),
          subtitle: Text(user.email),
          onTap: () async {
            await _openLink(context, Uri(scheme: 'mailto', path: user.email));
          },
        ),
        ListTile(
          title: const Text('Phone'),
          subtitle: Text(user.phone),
          onTap: () async {
            await _openLink(
              context,
              Uri(scheme: 'tel', path: user.phoneDigits),
            );
          },
        ),
        ListTile(
          title: const Text('Website'),
          subtitle: Text(user.website ?? 'No website'),
          onTap: websiteUri == null
              ? null
              : () async {
                  await _openLink(context, websiteUri);
                },
        ),
      ],
    );
  }
}
